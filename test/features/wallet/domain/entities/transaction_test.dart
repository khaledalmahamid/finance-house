import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates transaction total from amount and fee', () {
    final transaction = Transaction(
      id: 'FH-1',
      beneficiaryName: 'Sarah Ahmed',
      beneficiaryPhoneNumber: '+971 50 123 4567',
      amountFils: 5000,
      feeFils: 300,
      totalFils: 5300,
      createdAt: DateTime.utc(2026, 1, 1),
      status: TransactionStatus.successful,
    );

    expect(transaction.totalAmountFils, 5300);
  });
}
