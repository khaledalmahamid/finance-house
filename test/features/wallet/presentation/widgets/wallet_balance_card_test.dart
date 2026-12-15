import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildCard({required bool isVerified}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: WalletBalanceCard(
          balance: WalletBalance(
            balanceFils: 250000,
            currency: 'AED',
            isVerified: isVerified,
            monthlyUsageFils: 5000,
            monthlyLimitFils: 300000,
          ),
          isRefreshing: false,
          onRefresh: () {},
        ),
      ),
    );
  }

  testWidgets('shows the verified fixture status', (tester) async {
    await tester.pumpWidget(buildCard(isVerified: true));

    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Unverified'), findsNothing);
  });

  testWidgets('shows the unverified fixture status', (tester) async {
    await tester.pumpWidget(buildCard(isVerified: false));

    expect(find.text('Unverified'), findsOneWidget);
    expect(find.text('Verified'), findsNothing);
  });
}
