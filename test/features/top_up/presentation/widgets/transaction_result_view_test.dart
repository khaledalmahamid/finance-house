import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/presentation/widgets/transaction_result_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

TransactionResult _result(TopUpResultStatus status) {
  return TransactionResult(
    transactionId: 'FH-260101-9000',
    status: status,
    message: switch (status) {
      TopUpResultStatus.successful => 'Top-up completed successfully.',
      TopUpResultStatus.failed => 'The top-up was declined by the server.',
      TopUpResultStatus.pending => 'The transaction is still being verified.',
    },
    beneficiaryName: 'A very long beneficiary name',
    beneficiaryPhoneNumber: '+971501234567',
    amountFils: 5000,
    feeFils: 300,
    totalFils: 5300,
    createdAt: DateTime.utc(2026, 1, 1),
  );
}

Widget _buildResult(TopUpResultStatus status) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: TransactionResultView(result: _result(status), onDone: () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('renders successful result details and total paid', (
    tester,
  ) async {
    await tester.pumpWidget(_buildResult(TopUpResultStatus.successful));

    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(find.text('Top-up complete'.toUpperCase()), findsOneWidget);
    expect(find.text('1 Jan · 12:00 AM'), findsOneWidget);
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.text('AED 53.00'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Successful'), findsOneWidget);
  });

  testWidgets('renders failed result without a confirmed deduction', (
    tester,
  ) async {
    await tester.pumpWidget(_buildResult(TopUpResultStatus.failed));

    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    expect(find.text('Top-up failed'.toUpperCase()), findsOneWidget);
    expect(find.text('No funds were deducted.'), findsOneWidget);
    expect(find.text('AED 0.00'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('renders pending result as amber without paid details', (
    tester,
  ) async {
    await tester.pumpWidget(_buildResult(TopUpResultStatus.pending));

    final icon = tester.widget<Icon>(find.byIcon(Icons.schedule_outlined));
    expect(icon.color, AppColors.warning);
    expect(find.text('Verifying transaction'.toUpperCase()), findsOneWidget);
    expect(find.text('We’re checking the result.'), findsOneWidget);
    expect(find.text('Total paid'), findsNothing);
    expect(find.text('AED 53.00'), findsNothing);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });
}
