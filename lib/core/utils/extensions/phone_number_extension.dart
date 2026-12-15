/// Formats and normalizes UAE mobile phone numbers.
extension PhoneNumberExtension on String {
  bool get isValidUaePhone => toNormalizedUaePhone() != null;

  String toUaePhone() {
    final normalized = toNormalizedUaePhone();
    if (normalized == null) return this;
    final localNumber = normalized.substring(4);
    return '+971 ${localNumber.substring(0, 2)} '
        '${localNumber.substring(2, 5)} ${localNumber.substring(5)}';
  }

  String? toNormalizedUaePhone() {
    const mobilePrefixes = {'50', '51', '52', '54', '55', '56', '58'};
    var digits = replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.startsWith('00971')) {
      digits = '+${digits.substring(2)}';
    }
    if (digits.startsWith('+971')) {
      digits = digits.substring(4);
    } else if (digits.startsWith('971')) {
      digits = digits.substring(3);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (digits.length != 9 ||
        !mobilePrefixes.contains(digits.substring(0, 2))) {
      return null;
    }
    return '+971$digits';
  }
}
