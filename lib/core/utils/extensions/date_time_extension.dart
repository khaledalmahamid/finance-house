import 'package:intl/intl.dart';

/// Formats dates and times for application display.
extension DateTimeExtension on DateTime {
  String toFormattedDate({String pattern = 'd MMM'}) {
    return DateFormat(pattern, 'en_US').format(this);
  }

  String toFormattedDateTime() {
    return toFormattedDate(pattern: 'd MMM · hh:mm a');
  }
}
