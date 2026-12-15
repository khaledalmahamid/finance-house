import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/core/widgets/custom_bottom_notification_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows a compact error notification without stacking', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );

    CustomBottomNotificationWidget.show(
      tester.element(find.byType(Scaffold)),
      message: 'No internet connection. Please reconnect and try again.',
    );
    await tester.pump();
    expect(
      find.text('No internet connection. Please reconnect and try again.'),
      findsOneWidget,
    );

    CustomBottomNotificationWidget.show(
      tester.element(find.byType(Scaffold)),
      message: 'A newer notification replaced the old one.',
    );
    await tester.pump();
    expect(
      find.text('No internet connection. Please reconnect and try again.'),
      findsNothing,
    );
    expect(
      find.text('A newer notification replaced the old one.'),
      findsOneWidget,
    );
  });
}
