import 'package:equatable/equatable.dart';

/// Represents the current wallet balance and user status.
class WalletBalance extends Equatable {
  final int balanceFils;
  final String currency;
  final bool isVerified;
  final int monthlyUsageFils;
  final int monthlyLimitFils;
  final bool isFromCache;

  const WalletBalance({
    required this.balanceFils,
    required this.currency,
    required this.isVerified,
    required this.monthlyUsageFils,
    required this.monthlyLimitFils,
    this.isFromCache = false,
  });

  @override
  List<Object?> get props => [
    balanceFils,
    currency,
    isVerified,
    monthlyUsageFils,
    monthlyLimitFils,
    isFromCache,
  ];
}
