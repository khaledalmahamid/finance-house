import 'package:intl/intl.dart';

/// Formats integer fils as readable currency values.
extension CurrencyExtension on int {
  String toCurrency({
    String currency = 'AED',
    bool includeCurrency = true,
    bool includeMinorUnits = true,
  }) {
    final absoluteFils = abs();
    final sign = this < 0 ? '-' : '';
    final amount = includeMinorUnits
        ? NumberFormat('#,##0.00', 'en_US').format(absoluteFils / 100)
        : NumberFormat('#,##0', 'en_US').format(absoluteFils ~/ 100);
    final signedAmount = '$sign$amount';
    return includeCurrency ? '$currency $signedAmount' : signedAmount;
  }
}
