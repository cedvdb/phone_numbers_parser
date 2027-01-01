## 9.2.9
- Upgrade metadata

## 9.2.8
- Normalize full-width digits (`０９０`) to ascii when parsing, as
  libphonenumber does. A number typed with an east asian keyboard not in
  half-width mode now parses: `０９０－１２３４－５６７８` with caller Japan is
  `+819012345678` instead of an empty nsn. The full-width hyphen `－` is
  still not accepted by the text search.

## 9.2.7
- Apply national prefix transformation rules after a country calling code.
  Argentinian mobile numbers written with the local `15` now parse correctly.
  For example, `+54 11 15 2345 6789` becomes `+54 9 11 2345 6789`.

## 9.2.6
- Apply the national prefix formatting rule in the national format of a
  country without a national prefix, as libphonenumber does. Chile and Gabon
  have no national prefix but still have a rule: `+56 2 2123 4567` is now
  formatted `(2) 2123 4567` instead of `2 2123 4567`, and `+241 7 44 12 34`
  is now formatted `07 44 12 34` instead of `7 44 12 34`.

## 9.2.5
- Keep the country calling code that follows an exit code when a
  `destinationCountry` is provided, instead of stripping digits and
  replacing them with the destination's country code (`+44 655 5705 76`
  with `destinationCountry: IsoCode.FR` now resolves to GB instead of FR).

## 9.2.4
- Upgrade metadata

## 9.2.3
- Match `leadingDigits` as a pattern when the destination country is
  resolved from a shared calling code, instead of comparing it as a literal
  prefix. A number that is invalid in every territory of its code now falls
  back to the right one: `+44 1624...` resolves to the Isle of Man instead of
  the United Kingdom.

## 9.2.2
- `IsoCode.fromJson` throws a `PhoneNumberException` with
  `Code.invalidIsoCode` for an unknown ISO code instead of a raw `String`,
  which cannot be caught as an `Exception` and carries no code.

## 9.2.1
- Do not pad a number with fake digits when a format already matches it as
  it is. The padding changed how the groups split for numbers shorter than
  the country's mobile length: `08-12 34 56` (SE) was `08-123 45 6`,
  `02-212-3456` (KR) was `02-2123-456` and `0800 12 3456` (BR) was
  `0800 123 456`.

## 9.2.0
- Add `PhoneNumber.format()` with `PhoneNumberFormat`: `e164`
  (`+33611223344`), `international` (`+33 6 11 22 33 44`), `national`
  (`06 11 22 33 44`) and `nsn` (`6 11 22 33 44`). The dial code is only part
  of the international and e164 forms. `NsnFormat.international` used to be
  the grouped nsn, that is now `PhoneNumberFormat.nsn`.
- The default format is `PhoneNumberFormat.international`
  (`+33 6 11 22 33 44`), which stands on its own. Use `national` when
  the country is displayed next to the number, and `e164` to store or
  compare numbers.
- Deprecate `PhoneNumber.formatNsn`, `PhoneNumberFormatter.formatNsn` and
  `PhoneNumber.getFormattedNsn` in favour of `format`. They keep their
  current output, `formatNsn(format: NsnFormat.international)` included.
- The `isoCode` parameter of `format` only selects the metadata used for the
  grouping, the dial code stays the number's own country code.

## 9.1.0
- The national format now includes the national prefix, as libphonenumber does:
  `030 1234567` (DE), `020 7946 0958` (GB), `06 11 22 33 44` (FR),
  `012 34 56 78` (BE), `8 (800) 555-35-35` (RU) and `0261 15-532-5656` (AR).
  The international format still omits it.
- The national prefix rule is spliced in place of the first group used by the
  number format, because some countries do not use the first group of the
  pattern in their national format (Argentina).
- Prefer the format that matches the number as it is over the format of a
  number padded to a complete length, so short numbers such as the Dutch
  `14020` keep their own grouping instead of gaining a national prefix.
- Add `NsnFormat.nationalWithoutPrefix`, the national grouping without the
  national prefix (`477 88 99 22`), for text fields that display the
  country dial code next to the number.

## 9.0.30
- Remove the national prefix only once when parsing a local number. A national
  significant number starting with the national prefix digit was rejected
  because the prefix was removed twice: once before the transformation and once
  inside it. `8 800 555-35-35` in Russia now parses to `+78005553535` instead
  of the invalid `+788005553535`; the same applies to `8 (812) ...` (RU),
  `8 801 ...` (BY) and `0 800 ...` (LT). Numbers that contain a country code
  are parsed as before.
- Note: inputs that the double removal used to "repair" (a leading `0` before a
  Colombian mobile, or a doubled national prefix such as `8 8 800 ...`) are now
  invalid, matching libphonenumber.

## 9.0.29
- Upgrade metadata

## 9.0.28

- Fix multi digit group references (`$10`, `$11`, ...) being corrupted when a
  national number is transformed (a `$10` reference used to be partially
  replaced by the `$1` reference).
- Throw a `PhoneNumberException` with `Code.inputIsTooLong` when a phone number
  contains more digits than the maximum supported length (country calling code
  plus national significant number).
- Throw a `PhoneNumberException` with `Code.invalid` instead of `Code.notFound`
  when a phone number contains no digit at all.
- Remove the unreachable fallback in the destination metadata lookup.
- Rename the generated `metadataLenghtsByIsoCode` map to
  `metadataLengthsByIsoCode` (the misspelled name is kept as a deprecated alias).
- Remove the unused `Constants.slashSeparatedDates`.
- Add a round trip test suite covering every metadata example number, and a test
  asserting no country calling code is the prefix of another one.

## 9.0.27
- Upgrade metadata

## 9.0.26
- Upgrade metadata

## 9.0.25
- Upgrade metadata

## 9.0.24
- Upgrade metadata

## 9.0.23
- Upgrade metadata

## 9.0.22
- Upgrade metadata

## 9.0.21
- Upgrade metadata

## 9.0.20
- Upgrade metadata

## 9.0.19
- Upgrade metadata

## 9.0.18
- Upgrade metadata

## 9.0.17
- Upgrade metadata

## 9.0.16
- Upgrade metadata

## 9.0.15
- Upgrade metadata

## 9.0.3
- Upgrade metadata 

## 9.0.2
- Fix format for argentinian phone number 

## 9.0.1
- Fix wrong format for some countries 

## 9.0.0
- Added a format parameter to choose between international and national format
- Format now uses the national format by default

## 8.3.0
- added support for remaining phoneNumberTypes (thanks @cottonman132 )

## 8.2.2
- update metadata

## 8.2.1
- add demo link in readme

## 8.2.0
- added VOIP support
- udpated metadata
- Removed `MinMaxUtils` that was unused internally. While exported publically it was undocumented. 

## 8.1.3
- deprectate `getFormattedNsn` in favor of `formatNsn`

## 8.1.2
- lower meta dependency version for flutter compat

## 8.1.1
- updated metadata

## 8.1.0
- updated metadata
- fix for local phone numbers not parsing accurately (issue 46)
- phone numbers starting with the country code of the destination country will now return the phone number
  without the country code if the phone number is valid without it.
- refactor some internal


## 8.0.0

- made it easier to contribute
- remove dependency on dart_countries and phone_number_metadata and instead work as a monorepo for easier contribution.
- upgrade metadata


## 7.0.2

- Changed behavior to not remove the country code from an incomplete phone number that did not start with an exit code.


## 7.0.1

- Fix issue where international phone numbers would be transformed as if those were local ones.

## 7.0.0
This major introduces a more accurate parsing logic taking into account caller and destination country.


- add `parse` method which takes as parameters `callerCountry` and `destinationCountry`
- [Breaking]: removed most factory methods on `PhoneNumber` in favor of `parse`, see readme
- [Breaking]: renamed `validate` and `validateWithLength` to `isValid` and `isValidateLength`
- updated metadata
- PhoneNumber.findPotentialPhoneNumbers now returns a list of phone number when scanning text.


## 6.0.1
- please use 6.0.0 or upgrade to 7.0.0, this is a faulty version.
- deprecated factories

## 6.0.0
- [Breaking]: removed fromMap, toMap which have been replaced by fromJson(Map), toJson respectively.

## 5.0.5
- improved readme

## 5.0.4
- improved readme
- upgraded deps

## 5.0.3
- updated metadata

## 5.0.0
- [Breaking] all iso code api now use IsoCode enum
- fix for parseRaw when only country code is present.

## 4.2.1
  - make phone number json serializable

## 4.2.0
  - Fix incorrect parsing in some cases
  - fix validate length as it was incorrectly validating with pattern

## 4.1.0
  - only modify national number to its international version when it is valid
  - resolve issue where phone number were incorrectly parsed if national number started with country code (it happens)

## 4.0.1

  - reexport deprecated public api for backward comp

## 4.0.0 Consolidating Public API

This release removes the LightPhoneParser because it was not working perfectly and the cost of maintaining
two parsers is too high.

Removing that parser allowed to revert to a more succint public API, where methods should be accessed
solely via the PhoneNumber class.

PhoneParser,  PhoneNumberFormatter and the likes are still exported for backward compatibility but it is advised 
to switch to PhoneNumber's methods instead

- [Breaking]: LightPhoneParser has been removed as it was imperfect and added complexity in maintaining two parsers.
- [Deprecated]: PhoneParser methods have been deprecated in favor of the methods on PhoneNumber class

## 3.0.2
- fix formatter error when empty input

## 3.0.1
- added [parseNational]

## 3.0.0
- added localized formatter to format a phone number in an human readable way
- added PhoneNumberRanges and utility operators on PhoneNumber (thanks @bsutton)
- renamed [dialCode] to [countryCode] as dialCode was semantically incorrect

## 2.0.1
- rename base class for parsers to BasePhoneParser, as parser was too broad.
- export BasePhoneParser

## 2.0.0
- Resolve issue #1 where it was possible to significantly increase memory foothprint by importing both parsers. Thanks @xvrh 
- Deplaced validate method from PhoneNumber to PhoneParser and LightPhoneParser to 
  make it more obvious that one is 
- Light parser can now parseWithDialCode and parseRaw, although less accurate than the full parser

## 1.0.5
- Minor doc change

## 1.0.4
- Added metadata property runtime type to toString to make it more obvious when two instances are not equals

## 1.0.3
- Made toString more readable

## 1.0.2
- Add toString to PhoneNumber

## 1.0.1
- validate method on PhoneNumber

## 1.0.0
- There are now two parsers:
   - PhoneParser: Heavy, more accurate and more computationally intensive (relies on pattern matching)
   - LightPhoneParser: Light, somewhat accurate and less computationally intensive (relies on length)
   If a light validation based on length suffice, LightPhoneParser can be used, assuming you don't import
   the other parser, that will decrease the library size footprint.

  With this change a few breaking changes had to be made
- [Breaking]: PhoneNumber creation is now made with parsers:

  before:
  ```dart
  final frPhone = PhoneNumber.fromRaw('+33 655 5705 76');
  final frPhone1 = PhoneNumber.fromIsoCode('FR', '655 5705 76');
  ```

  after:
  ```dart
  final frPhone = PhoneParser.fromRaw('+33 655 5705 76')
  final frPhone1 = LightPhoneParser.fromIsoCode('FR', '655 5705 76');
  ```

- [Breaking]: removed country class and country list, which are now in a separate library

## 0.2.0
* extracted country data files to another library dart_countries as it can be used in other scenarios
* [Breaking]: Country.getDisplayDialCode is now a getter Country.displayIsoCode.

## 0.1.4
* upgrade dependencies

## 0.1.3
* deprecate valid property on phone number
* make phone number type in validate method nullable to validate against general type

## 0.1.2
* rename example so it shows in pub.dev

## 0.1.1
* Add example

## 0.1.0

- fix substantial bug where validity would be true for longer numbers
- added validity check on phone number to further check validity for a given phone number type (mobile, fixedLine)
- added more tests

## 0.0.5

- Breaking: remove getters for leading digits as it sometimes contains patterns
- Put space in American Samoa's name

## 0.0.4 

- changed displayDialCode getter into method to allow for different syntax

## 0.0.3

- added toString to PhoneNumber
- added leading digits getter to country
- added displayDialCode on country which is a mix of country code and leading digits
- added copyWithIsoCode as instance method on phone number to make it
  easy to switch between countries in a phone number input
- added toString to exception

## 0.0.2

- added some doc, by Cedvdb

## 0.0.1

- Initial version, created by Cedvdb
