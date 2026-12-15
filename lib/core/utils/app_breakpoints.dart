/// Centralizes responsive layout thresholds.
abstract final class AppBreakpoints {
  static const compactPhone = 360.0;
  static const phone = 600.0;
  static const tablet = 840.0;
  static const contentMaxWidth = 600.0;
  static const amountGridFourColumnWidth = 320.0;
  static const balanceHeaderCompactWidth = 300.0;

  static double horizontalPadding(double screenWidth) {
    if (screenWidth < compactPhone) {
      return 16;
    }
    if (screenWidth >= tablet) {
      return 32;
    }
    return 24;
  }

  static int amountGridColumns(double availableWidth) {
    return availableWidth < amountGridFourColumnWidth ? 3 : 4;
  }
}
