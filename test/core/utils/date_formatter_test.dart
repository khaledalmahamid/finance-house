import 'package:finance_house/core/utils/extensions/date_time_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats dates with the shared display pattern', () {
    expect(DateTime.utc(2026, 12, 31).toFormattedDate(), '31 Dec');
  });
}
