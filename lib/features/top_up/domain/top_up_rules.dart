import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';

/// Defines top-up fees and financial validation rules.
abstract final class TopUpRules {
  TopUpRules._();

  static const feeFils = 300;
  static const overallMonthlyLimitFils = 300000;

  static bool canUseAmount({
    required int amountFils,
    required int walletBalanceFils,
    required Beneficiary beneficiary,
    required int overallUsedFils,
  }) {
    return walletBalanceFils >= amountFils + feeFils &&
        beneficiary.monthlyUsageFils + amountFils <=
            beneficiary.monthlyLimitFils &&
        overallUsedFils + amountFils <= overallMonthlyLimitFils;
  }

  static int totalFils(int amountFils) => amountFils + feeFils;

  static int remainingWalletFils({
    required int walletBalanceFils,
    required int amountFils,
  }) {
    return walletBalanceFils - totalFils(amountFils);
  }
}
