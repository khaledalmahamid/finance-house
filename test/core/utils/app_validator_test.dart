import 'package:finance_house/core/utils/app_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validates required values and custom messages', () {
    expect(AppValidator.required(''), 'This field is required.');
    expect(
      AppValidator.required('', message: 'Nickname is required.'),
      'Nickname is required.',
    );
    expect(AppValidator.required('Sarah'), isNull);
  });

  test('validates email addresses', () {
    expect(AppValidator.email('khaled@example.com'), isNull);
    expect(AppValidator.email('invalid-email'), isNotNull);
    expect(AppValidator.email(''), isNull);
  });

  test('delegates UAE mobile validation to the phone extension', () {
    expect(AppValidator.uaeMobile('050 123 4567'), isNull);
    expect(AppValidator.uaeMobile('053 123 4567'), isNotNull);
    expect(AppValidator.uaeMobile(''), isNull);
  });

  test('validates minimum and maximum length', () {
    expect(AppValidator.minLength('abc', 3), isNull);
    expect(AppValidator.minLength('ab', 3), 'Must be at least 3 characters.');
    expect(AppValidator.maxLength('abc', 3), isNull);
    expect(
      AppValidator.maxLength('abcd', 3, message: 'Too long.'),
      'Too long.',
    );
  });

  test('validates numeric input', () {
    expect(AppValidator.numeric('123.45'), isNull);
    expect(AppValidator.numeric('12a'), 'Enter a numeric value.');
    expect(AppValidator.numeric(''), isNull);
  });
}
