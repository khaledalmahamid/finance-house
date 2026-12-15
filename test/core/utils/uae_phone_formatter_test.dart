import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes supported UAE mobile formats', () {
    expect('050 123 4567'.toNormalizedUaePhone(), '+971501234567');
    expect('+971 50 123 4567'.toNormalizedUaePhone(), '+971501234567');
    expect('00971 50 123 4567'.toNormalizedUaePhone(), '+971501234567');
    expect('+971501234567'.toUaePhone(), '+971 50 123 4567');
  });

  test('rejects invalid UAE mobile numbers', () {
    expect('050 123 456'.isValidUaePhone, isFalse);
    expect('+971 53 123 4567'.isValidUaePhone, isFalse);
  });
}
