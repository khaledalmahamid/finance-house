import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats integer fils as AED with two decimal places', () {
    expect(300000.toCurrency(), 'AED 3,000.00');
    expect(300.toCurrency(), 'AED 3.00');
    expect(50.toCurrency(), 'AED 0.50');
  });

  test('formats a negative value without floating point conversion', () {
    expect((-2950).toCurrency(), 'AED -29.50');
  });

  test('formats whole amount options without minor units', () {
    expect(
      10000.toCurrency(includeCurrency: false, includeMinorUnits: false),
      '100',
    );
  });
}
