import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates remaining allowance and usage progress in the entity', () {
    const limit = MonthlyLimit(
      totalLimitFils: 300000,
      usedFils: 5000,
      perBeneficiaryLimitFils: 100000,
      currency: 'AED',
    );

    expect(limit.remainingFils, 295000);
    expect(limit.usageProgress, closeTo(5000 / 300000, 0.000001));
  });

  test('calculates the reset date using a deterministic UAE calendar date', () {
    expect(
      MonthlyLimit.resetDateFor(DateTime.utc(2026, 1, 31, 19, 59)),
      DateTime.utc(2026, 1, 31),
    );
    expect(
      MonthlyLimit.resetDateFor(DateTime.utc(2026, 1, 31, 20)),
      DateTime.utc(2026, 2, 28),
    );
  });
}
