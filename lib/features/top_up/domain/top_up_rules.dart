import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_quote.dart';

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

  static TopUpQuote? quoteFor({
    required TopUpOption? option,
    required int? walletBalanceFils,
    required Beneficiary beneficiary,
    required int? overallUsedFils,
  }) {
    if (option == null ||
        walletBalanceFils == null ||
        overallUsedFils == null) {
      return null;
    }
    return TopUpQuote(
      amountFils: option.amountFils,
      feeFils: feeFils,
      totalFils: totalFils(option.amountFils),
      remainingWalletBalanceFils: remainingWalletFils(
        walletBalanceFils: walletBalanceFils,
        amountFils: option.amountFils,
      ),
      isValid: canUseAmount(
        amountFils: option.amountFils,
        walletBalanceFils: walletBalanceFils,
        beneficiary: beneficiary,
        overallUsedFils: overallUsedFils,
      ),
    );
  }
}
