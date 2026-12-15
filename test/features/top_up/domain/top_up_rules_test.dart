import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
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
      option: const TopUpOption(
        id: 'top-up-5000',
        label: 'AED 50',
        amountFils: 5000,
      ),
      walletBalanceFils: 100000,
      beneficiary: verifiedBeneficiary,
      overallUsedFils: 0,
    );

    expect(quote?.feeFils, TopUpRules.feeFils);
    expect(quote?.totalFils, 5300);
    expect(quote?.remainingWalletBalanceFils, 94700);
    expect(quote?.isValid, isTrue);
  });
}
