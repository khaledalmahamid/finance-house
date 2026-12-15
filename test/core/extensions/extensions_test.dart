import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/core/utils/extensions/top_up_result_status_extension.dart';
import 'package:finance_house/core/utils/extensions/transaction_status_extension.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('extracts safe first names and initials', () {
    expect('  Khaled Almahamid '.firstName, 'Khaled');
    expect('Khaled Almahamid'.initials, 'KA');
    expect('Khaled'.initials, 'K');
    expect('   '.firstName, isEmpty);
    expect('   '.initials, isEmpty);
  });

  test('maps transaction status presentation values', () {
    expect(TransactionStatus.successful.label, 'Successful');
    expect(TransactionStatus.failed.label, 'Failed · no deduction');
    expect(TransactionStatus.pending.icon, Icons.schedule);
    expect(TransactionStatus.successful.color, AppColors.success);
  });

  test('maps top-up result presentation values', () {
    expect(TopUpResultStatus.successful.title, 'Top-up complete');
    expect(
      TopUpResultStatus.successful.descriptionFor('Sarah Ahmed'),
      'Sarah is all topped up.',
    );
    expect(TopUpResultStatus.pending.label, 'Pending');
    expect(TopUpResultStatus.failed.backgroundColor, AppColors.dangerSoft);
  });
}
