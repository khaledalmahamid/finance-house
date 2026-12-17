import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/top_up_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const verifiedBeneficiary = Beneficiary(
    id: 'verified',
    name: 'Sarah',
    phoneNumber: '+971501234567',
    monthlyUsageFils: 90000,
    monthlyLimitFils: 100000,
  );
  const unverifiedBeneficiary = Beneficiary(
    id: 'unverified',
    name: 'Omar',
    phoneNumber: '+971551234567',
    monthlyUsageFils: 40000,
    monthlyLimitFils: 50000,
  );

  test('allows the exact per-beneficiary limit boundary', () {
    expect(
      TopUpRules.canUseAmount(
        amountFils: 10000,
        walletBalanceFils: 10000 + TopUpRules.feeFils,
        beneficiary: verifiedBeneficiary,
        overallUsedFils: 0,
      ),
      isTrue,
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 10000,
        walletBalanceFils: 10000 + TopUpRules.feeFils,
        beneficiary: unverifiedBeneficiary,
        overallUsedFils: 0,
      ),
      isTrue,
    );
  });

  test('rejects an amount that exceeds either beneficiary limit', () {
    expect(
      TopUpRules.canUseAmount(
        amountFils: 10001,
        walletBalanceFils: 10001 + TopUpRules.feeFils,
        beneficiary: verifiedBeneficiary,
        overallUsedFils: 0,
      ),
      isFalse,
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 10001,
        walletBalanceFils: 10001 + TopUpRules.feeFils,
        beneficiary: unverifiedBeneficiary,
        overallUsedFils: 0,
      ),
      isFalse,
    );
  });

  test('requires the fee in the wallet balance boundary', () {
    const beneficiary = Beneficiary(
      id: '1',
      name: 'Sarah',
      phoneNumber: '+971501234567',
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 5000,
        walletBalanceFils: 5299,
        beneficiary: beneficiary,
        overallUsedFils: 0,
      ),
      isFalse,
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 5000,
        walletBalanceFils: 5300,
        beneficiary: beneficiary,
        overallUsedFils: 0,
      ),
      isTrue,
    );
  });

  test('enforces the overall monthly limit boundary', () {
    const beneficiary = Beneficiary(
      id: '1',
      name: 'Sarah',
      phoneNumber: '+971501234567',
      monthlyLimitFils: 100000,
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 5000,
        walletBalanceFils: 100000,
        beneficiary: beneficiary,
        overallUsedFils: 295000,
      ),
      isTrue,
    );
    expect(
      TopUpRules.canUseAmount(
        amountFils: 5001,
        walletBalanceFils: 100000,
        beneficiary: beneficiary,
        overallUsedFils: 295000,
      ),
      isFalse,
    );
  });

  test('builds a quote without duplicating financial calculations in UI', () {
    final quote = TopUpRules.quoteFor(
      amountFils: 5000,
      walletBalanceFils: 100000,
      beneficiary: verifiedBeneficiary,
      overallUsedFils: 0,
    );

    expect(quote?.feeFils, TopUpRules.feeFils);
    expect(quote?.totalFils, 5300);
    expect(quote?.remainingWalletBalanceFils, 94700);
    expect(quote?.isValid, isTrue);
  });

  test('parses custom AED amounts into fils without floating-point math', () {
    expect(TopUpRules.parseAmountToFils('5'), 500);
    expect(TopUpRules.parseAmountToFils('100'), 10000);
    expect(TopUpRules.parseAmountToFils('12'), 1200);
  });

  test('rejects invalid custom amounts', () {
    expect(TopUpRules.parseAmountToFils('0'), isNull);
    expect(TopUpRules.parseAmountToFils('4'), isNull);
    expect(TopUpRules.parseAmountToFils('101'), isNull);
    expect(TopUpRules.parseAmountToFils('-1'), isNull);
    expect(TopUpRules.parseAmountToFils('12.5'), isNull);
    expect(TopUpRules.parseAmountToFils('12 AED'), isNull);
  });
}
