import 'package:finance_house/core/widgets/custom_paginated_list_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'renders items lazily and requests the next page near the bottom',
    (tester) async {
      var loadMoreCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: CustomPaginatedListWidget<int>(
            items: List<int>.generate(20, (index) => index),
            itemBuilder: (context, item, index) =>
                SizedBox(height: 48, child: Text('Item $item')),
            onLoadMore: () => loadMoreCalls++,
            hasMore: true,
            isLoadingMore: false,
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump();

      expect(loadMoreCalls, 1);
    },
  );

  testWidgets('shows pagination errors and invokes retry', (tester) async {
    var retryCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomPaginatedListWidget<int>(
          items: const [1],
          itemBuilder: (context, item, index) => Text('Item $item'),
          onLoadMore: () {},
          hasMore: true,
          isLoadingMore: false,
          paginationError: 'Page failed',
          onRetryPagination: () => retryCalls++,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Page failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retryCalls, 1);
  });
}
