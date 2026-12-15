/// Provides safe name helpers for display strings.
extension StringExtension on String {
  String get firstName {
    final value = trim();
    if (value.isEmpty) return '';
    return value.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = trim().split(RegExp(r'\s+'))
      ..removeWhere((part) => part.isEmpty);
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }
}
