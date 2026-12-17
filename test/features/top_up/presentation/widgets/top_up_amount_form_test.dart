import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_amount_form.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_option_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _options = [
  TopUpOption(id: '5', label: 'AED 5', amountFils: 500),
  TopUpOption(id: '10', label: 'AED 10', amountFils: 1000),
  TopUpOption(id: '20', label: 'AED 20', amountFils: 2000),
  TopUpOption(id: '30', label: 'AED 30', amountFils: 3000),
  TopUpOption(id: '50', label: 'AED 50', amountFils: 5000),
  TopUpOption(id: '75', label: 'AED 75', amountFils: 7500),
  TopUpOption(id: '100', label: 'AED 100', amountFils: 10000),
];

void main() {
  testWidgets('adapts amount columns to the available mobile width', (
    tester,
  ) async {
    TopUpOption? selected;
    final amountController = TextEditingController();
    addTearDown(amountController.dispose);

    for (final width in [320.0, 375.0, 390.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: width < 360 ? 16 : 24),
              child: StatefulBuilder(
                builder: (context, setState) => TopUpAmountForm(
                  options: _options,
                  selectedOption: selected,
                  isEnabled: (_) => true,
                  onSelected: (option) => setState(() => selected = option),
                  amountController: amountController,
                  onCustomAmountChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('5'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      final firstCard = tester.getTopLeft(find.byType(TopUpOptionCard).first);
      final fourthCard = tester.getTopLeft(find.byType(TopUpOptionCard).at(3));
      if (width == 320) {
        expect(fourthCard.dy, greaterThan(firstCard.dy));
      } else {
        expect(fourthCard.dy, firstCard.dy);
      }
      await tester.tap(find.text('50'));
      await tester.pump();
      expect(find.text('50'), findsOneWidget);
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('reports a custom amount without selecting a predefined option', (
    tester,
  ) async {
    final amountController = TextEditingController();
    addTearDown(amountController.dispose);
    String? enteredAmount;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TopUpAmountForm(
            options: _options,
            selectedOption: null,
            isEnabled: (_) => true,
            onSelected: (_) {},
            amountController: amountController,
            onCustomAmountChanged: (value) => enteredAmount = value,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '12');
    await tester.pump();

    expect(enteredAmount, '12');
    expect(amountController.text, '12');
    expect(find.text('Or enter a custom amount'), findsOneWidget);
  });
}
