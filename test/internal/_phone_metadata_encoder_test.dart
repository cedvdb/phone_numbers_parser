import 'package:phone_numbers_parser/src/metadata/models/phone_metadata_formats.dart';
import 'package:test/test.dart';

import '../../resources/utils/phone_metadata_encoder.dart';

void main() {
  group('PhoneMetadataEncoder', () {
    String encode({
      String pattern = '',
      List<String> leadingDigits = const [],
    }) =>
        encodeFormats(PhoneMetadataFormat(
          pattern: pattern,
          nationalPrefixFormattingRule: null,
          leadingDigits: leadingDigits,
          format: '',
          intlFormat: null,
        ));

    test('should write a pattern as a raw string', () {
      expect(encode(pattern: r'(\d{2})$'), contains(r'pattern: r"(\d{2})$",'));
    });

    test('should escape a string that a raw string cannot hold', () {
      expect(encode(pattern: 'a"b'), contains(r'pattern: "a\"b",'));
      expect(encode(pattern: 'a\nb'), contains(r'pattern: "a\nb",'));
      expect(encode(pattern: 'a\rb'), contains(r'pattern: "a\rb",'));
      expect(encode(pattern: r'"\d$1'), contains(r'pattern: "\"\\d\$1",'));
    });

    test('should escape the strings of a list', () {
      expect(
        encode(leadingDigits: [r'\d$1', 'a"b']),
        contains(r'leadingDigits: ["\\d\$1","a\"b"],'),
      );
    });
  });
}
