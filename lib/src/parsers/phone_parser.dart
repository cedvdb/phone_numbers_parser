import 'package:meta/meta.dart';
import 'package:phone_numbers_parser/src/validation/validator.dart';

import '../../phone_numbers_parser.dart';
import '../metadata/metadata_finder.dart';
import '../metadata/models/phone_metadata.dart';
import '../regex/constants.dart';
import '_country_code_parser.dart';
import '_international_prefix_parser.dart';
import '_national_number_parser.dart';
import '_text_parser.dart';

/// {@template phoneNumber}
/// Parses a phone number given caller or destination information.
///
/// The logic is:
///
///  1. Remove the international prefix / exit code
///    a. if caller is provided remove the international prefix / exit code
///    b. if caller is not provided a best guess is done with a possible destination
///       country
///  2. Find destination country
///    a. if no destination country was provided, we check if the caller national prefix
///       is there in which case it's the destination is the same as the caller country.
///    b. else a best guess is estimated by looking at the first digits
///       to see if they match a country.
///       Since multiple countries share the same country code,
///       pattern matching might be used when there are multiple matches.
///  3. Extract the country code with the country information
///  4. Transform a local NSN to an international version
///
/// {@endtemplate}
abstract class PhoneParser {
  @internal
  static PhoneNumber parse(
    String phoneNumber, {
    IsoCode? callerCountry,
    IsoCode? destinationCountry,
  }) {
    phoneNumber = TextParser.normalizePhoneNumber(phoneNumber);
    // a phone number can never be longer than the maximum country calling code
    // length plus the maximum national significant number length.
    final maxLength =
        Constants.maxLengthCountryCallingCode + Constants.maxLengthNsn;
    final digitCount = phoneNumber.replaceAll('+', '').length;
    if (digitCount > maxLength) {
      throw PhoneNumberException(
        code: Code.inputIsTooLong,
        description:
            'phone number has $digitCount digits, maximum is $maxLength',
      );
    }
    final callerMetadata = callerCountry != null
        ? MetadataFinder.findMetadataForIsoCode(callerCountry)
        : null;

    var destinationMetadata = destinationCountry != null
        ? MetadataFinder.findMetadataForIsoCode(destinationCountry)
        : null;

    final (exitCode, withoutExitCode) =
        InternationalPrefixParser.extractExitCode(
      phoneNumber,
      destinationCountryMetadata: destinationMetadata,
      callerCountryMetadata: callerMetadata,
    );

    // an exit code is followed by a country code. When it is the country code
    // of another country than the destination provided, the number is for that
    // country: the destination must not overwrite the code the number contains.
    if (destinationMetadata != null &&
        exitCode.isNotEmpty &&
        !withoutExitCode.startsWith(destinationMetadata.countryCode)) {
      destinationMetadata =
          _findMetadataForCountryCode(withoutExitCode) ?? destinationMetadata;
    }

    // if no destination metadata was provided we have to find it,
    destinationMetadata ??= _findDestinationMetadata(
      exitCode: exitCode,
      phoneWithoutExitCode: withoutExitCode,
      callerMetadata: callerMetadata,
    );
    var national = withoutExitCode;
    // if there was an exit code then it is an international number followed by
    // a country code.
    // otherwise if the phone number starts with a country code, we check
    // if the phone number is valid as is and use that, other wise if it is valid
    // without the country code we remove the country code.
    final countryCode = destinationMetadata.countryCode;
    if (exitCode.isNotEmpty && national.length >= countryCode.length) {
      national = national.substring(countryCode.length);
    } else if (national.startsWith(countryCode)) {
      final withoutCountryCode = national.substring(countryCode.length);
      final (_, newNational) = NationalNumberParser.extractNationalPrefix(
        withoutCountryCode,
        destinationMetadata,
      );
      final isValid =
          Validator.validateWithPattern(destinationMetadata.isoCode, national);
      final isValidWithoutCountryCode = Validator.validateWithPattern(
        destinationMetadata.isoCode,
        newNational,
      );
      if (!isValid && isValidWithoutCountryCode) {
        national = newNational;
      }
    }

    final containsCountryCode = national.length != withoutExitCode.length;
    // The national prefix for parsing is removed, and the transform rule
    // applied, whether or not the number contained a country code, as in
    // libphonenumber: +54 343 15 555 1212 is +54 9 343 555 1212 in AR.
    // The transformation already removes the national prefix, removing it
    // before would strip it twice (8 800 555-35-35 in RU).
    var nsn =
        NationalNumberParser.transformLocalNsnToInternationalUsingPatterns(
      national,
      destinationMetadata,
    );
    // After a country code, the transform is only kept when it gives a valid
    // number without adding digits. A transform that adds digits completes a
    // short local number with its area code (295 1234 is 441 295 1234 in BM):
    // after a country code it would rewrite a number still being typed.
    // Otherwise only the national prefix is removed, as before.
    if (containsCountryCode &&
        (nsn.length > national.length ||
            !Validator.validateWithPattern(destinationMetadata.isoCode, nsn))) {
      nsn = NationalNumberParser.extractNationalPrefix(
        national,
        destinationMetadata,
      ).$2;
    }

    // at this point we have the phone number that has been processed, but
    // if it is invalid, we remove the processing of the nsn part
    // this allows for a better behavior in some widget input usages where the
    // text is changed on validity.
    final parsed = PhoneNumber(isoCode: destinationMetadata.isoCode, nsn: nsn);
    if (parsed.isValid()) return parsed;
    return PhoneNumber(isoCode: destinationMetadata.isoCode, nsn: national);
  }

  // find destination of a normalized phone number, which supposedly
  // starts with a country code.
  static PhoneMetadata _findDestinationMetadata({
    required String exitCode,
    required String phoneWithoutExitCode,
    required PhoneMetadata? callerMetadata,
  }) {
    // if there was not an exit code then we can use the caller metadata
    // since we did not exit
    if (exitCode.isEmpty && callerMetadata != null) {
      return callerMetadata;
    }
    // if no caller was provided we need to make a best guess given the country code
    final (countryCode, nsn) =
        CountryCodeParser.extractCountryCode(phoneWithoutExitCode);
    // extractCountryCode only returns once it has found metadata matching both
    // the country code and the national number, so this lookup is guaranteed to
    // find metadata as well.
    final metadata =
        MetadataFinder.findMetadataForCountryCode(countryCode, nsn);
    assert(metadata != null, 'no metadata found for country code $countryCode');
    return metadata!;
  }

  // finds the metadata of the country code a phone number starts with, or null
  // when it does not start with a known country code (for example while the
  // country code is still being typed).
  static PhoneMetadata? _findMetadataForCountryCode(
    String phoneWithoutExitCode,
  ) {
    try {
      final (countryCode, nsn) =
          CountryCodeParser.extractCountryCode(phoneWithoutExitCode);
      return MetadataFinder.findMetadataForCountryCode(countryCode, nsn);
    } on PhoneNumberException catch (e) {
      if (e.code == Code.notFound || e.code == Code.invalid) return null;
      rethrow;
    }
  }
}
