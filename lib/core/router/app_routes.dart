/// Canonical path segments and helpers for [createAppRouter] navigation.
abstract final class AppRoutes {
  AppRoutes._();

  static const landing = '/';
  static const beneficiaries = '/beneficiaries';
  static const addBeneficiary = '/beneficiaries/add';
  static const topUp = '/top_up';
  static const topUpResult = '/top_up/result';
  static const wallet = '/wallet';
  static const transactionHistory = '/wallet/transactions';
}
