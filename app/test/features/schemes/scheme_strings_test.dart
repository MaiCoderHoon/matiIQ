import 'package:bhoomiiq/features/schemes/scheme_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatNumber', () {
    const cases = <(double, String)>[
      (0, '0'),
      (2, '2'),
      (2.5, '2.5'),
      (10, '10'),
      (100, '100'),
      (20.5, '20.5'),
      (2.123456, '2.12'),
      (2.999, '3'),
      (0.004, '0'),
    ];
    for (final (value, expected) in cases) {
      test('$value is $expected', () {
        expect(formatNumber(value), expected);
      });
    }
  });
}
