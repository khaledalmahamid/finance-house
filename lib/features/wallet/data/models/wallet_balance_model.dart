import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';

/// Maps wallet balance data between JSON and the domain entity.
class WalletBalanceModel extends WalletBalance {
  const WalletBalanceModel({
    required super.balanceFils,
    required super.currency,
    required super.isVerified,
    required super.monthlyUsageFils,
    required super.monthlyLimitFils,
    super.isFromCache = false,
  });

  factory WalletBalanceModel.fromJson(Map<String, dynamic> json) {
    return WalletBalanceModel(
      balanceFils: json['balance_fils'] as int,
      currency: json['currency'] as String,
      isVerified: json['is_verified'] as bool,
      monthlyUsageFils: json['monthly_usage_fils'] as int,
      monthlyLimitFils: json['monthly_limit_fils'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance_fils': balanceFils,
      'currency': currency,
      'is_verified': isVerified,
      'monthly_usage_fils': monthlyUsageFils,
      'monthly_limit_fils': monthlyLimitFils,
    };
  }

  WalletBalance toEntity({bool? isFromCache}) {
    return WalletBalance(
      balanceFils: balanceFils,
      currency: currency,
      isVerified: isVerified,
      monthlyUsageFils: monthlyUsageFils,
      monthlyLimitFils: monthlyLimitFils,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
