import 'package:equatable/equatable.dart';

/// Represents the wallet monthly allowance.
class MonthlyLimit extends Equatable {
  final int totalLimitFils;
  final int usedFils;
  final int perBeneficiaryLimitFils;
  final String currency;
  final bool isFromCache;

  const MonthlyLimit({
    required this.totalLimitFils,
    required this.usedFils,
    required this.perBeneficiaryLimitFils,
    required this.currency,
    this.isFromCache = false,
  });

  int get remainingFils => totalLimitFils - usedFils;

  double get usageProgress {
    if (totalLimitFils == 0) {
      return 0;
    }
    return usedFils / totalLimitFils;
  }

  DateTime get resetDate {
    return resetDateFor(DateTime.now());
  }

  static DateTime resetDateFor(DateTime dateTime) {
    final uaeDate = dateTime.toUtc().add(const Duration(hours: 4));
    return DateTime.utc(uaeDate.year, uaeDate.month + 1, 0);
  }

  @override
  List<Object?> get props => [
    totalLimitFils,
    usedFils,
    perBeneficiaryLimitFils,
    currency,
    isFromCache,
  ];
}
