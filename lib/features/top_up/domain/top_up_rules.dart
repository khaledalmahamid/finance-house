import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_quote.dart';

/// Defines top-up fees and financial validation rules.
abstract final class TopUpRules {
  TopUpRules._();

  static const feeFils = 300;
  static const minimumCustomAmountFils = 500;
  static const maximumCustomAmountFils = 10000;
  static const overallMonthlyLimitFils = 300000;

  static bool canUseAmount({
    required int? amountFils,
    required int walletBalanceFils,
    required Beneficiary beneficiary,
    required int overallUsedFils,
  }) {
    if (amountFils == null ||
        amountFils < minimumCustomAmountFils ||
        amountFils > maximumCustomAmountFils ||
        amountFils % 100 != 0) {
      return false;
    }
    final monthlyUsage =
        beneficiary.monthlyUsageFils + amountFils <=
            beneficiary.monthlyLimitFils &&
        overallUsedFils + amountFils <= overallMonthlyLimitFils;
    return walletBalanceFils >= amountFils + feeFils && monthlyUsage;
  }

  /// Parses a whole AED amount into fils without floating-point arithmetic.
  static int? parseAmountToFils(String input) {
    final value = input.trim();
    if (!RegExp(r'^\d+$').hasMatch(value)) return null;

    final amountAed = int.tryParse(value);
    if (amountAed == null) return null;
    final amountFils = amountAed * 100;
    return amountFils >= minimumCustomAmountFils &&
            amountFils <= maximumCustomAmountFils
        ? amountFils
        : null;
  }

  static int totalFils(int amountFils) => amountFils + feeFils;

  static int remainingWalletFils({
    required int walletBalanceFils,
    required int amountFils,
  }) {
    return walletBalanceFils - totalFils(amountFils);
  }

  static TopUpQuote? quoteFor({
    required int? amountFils,
    required int? walletBalanceFils,
    required Beneficiary beneficiary,
    required int? overallUsedFils,
  }) {
    if (amountFils == null ||
        walletBalanceFils == null ||
        overallUsedFils == null) {
      return null;
    }
    return TopUpQuote(
      amountFils: amountFils,
      feeFils: feeFils,
      totalFils: totalFils(amountFils),
      remainingWalletBalanceFils: remainingWalletFils(
        walletBalanceFils: walletBalanceFils,
        amountFils: amountFils,
      ),
      isValid: canUseAmount(
        amountFils: amountFils,
        walletBalanceFils: walletBalanceFils,
        beneficiary: beneficiary,
        overallUsedFils: overallUsedFils,
      ),
    );
  }
}
