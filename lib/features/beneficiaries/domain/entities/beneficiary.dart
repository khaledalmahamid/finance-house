import 'package:equatable/equatable.dart';

/// Represents an active mobile beneficiary.
class Beneficiary extends Equatable {
  final String id;
  final String name;
  final String phoneNumber;
  final int monthlyUsageFils;
  final int monthlyLimitFils;
  final bool isFromCache;

  const Beneficiary({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.monthlyUsageFils = 0,
    this.monthlyLimitFils = 100000,
    this.isFromCache = false,
  });

  int get remainingAllowanceFils => monthlyLimitFils - monthlyUsageFils;

  double get monthlyUsageProgress {
    if (monthlyLimitFils == 0) {
      return 0;
    }
    return monthlyUsageFils / monthlyLimitFils;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    phoneNumber,
    monthlyUsageFils,
    monthlyLimitFils,
    isFromCache,
  ];
}
