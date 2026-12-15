import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/presentation/widgets/monthly_limit_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('formats the overall limit and remaining allowance in AED', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: MonthlyLimitCard(
            monthlyLimit: MonthlyLimit(
              totalLimitFils: 300000,
              usedFils: 5000,
              perBeneficiaryLimitFils: 100000,
              currency: 'AED',
            ),
          ),
        ),
      ),
    );

    expect(find.text('AED 50.00 '), findsOneWidget);
    expect(find.text('of 3,000.00'), findsOneWidget);
    expect(find.text('AED 2,950.00 remaining'), findsOneWidget);
  });
}
