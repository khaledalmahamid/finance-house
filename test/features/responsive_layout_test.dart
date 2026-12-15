import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/presentation/widgets/transaction_result_view.dart';
import 'package:finance_house/features/landing/presentation/widgets/custom_bottom_nav_bar_widget.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_quick_actions_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('quick actions adapt across mobile and tablet widths', (
    tester,
  ) async {
    const sizes = [
      Size(320, 844),
      Size(375, 844),
      Size(390, 844),
      Size(430, 844),
      Size(600, 844),
      Size(768, 844),
      Size(1024, 844),
      Size(844, 390),
      Size(1024, 600),
    ];
    for (final size in sizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: WalletQuickActionsWidget(
              onTopUp: () {},
              onAddBeneficiary: () {},
              onHistory: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quick actions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('transaction result keeps long values within narrow layouts', (
    tester,
  ) async {
    final result = TransactionResult(
      transactionId: 'FH-240918-8041-VERY-LONG-REFERENCE',
      status: TopUpResultStatus.successful,
      message: 'Top-up completed successfully.',
      beneficiaryName: 'Sarah Ahmed Al Mansouri',
      beneficiaryPhoneNumber: '+971501234567',
      amountFils: 5000,
      feeFils: 300,
      totalFils: 5300,
      createdAt: DateTime(2024, 9, 18, 10, 24),
    );

    for (final width in [320.0, 375.0, 430.0, 600.0, 1024.0]) {
      await tester.binding.setSurfaceSize(Size(width, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TransactionResultView(result: result, onDone: () {}),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total paid'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('bottom navigation stays attached to the scaffold bottom', (
    tester,
  ) async {
    const size = Size(390, 844);
    await tester.binding.setSurfaceSize(size);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: CustomBottomNavBarWidget(
            selectedTab: LandingTab.home,
            onDestinationSelected: _noop,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(NavigationBar)).bottom, size.height);
    expect(tester.takeException(), isNull);

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}

void _noop(LandingTab _) {}
