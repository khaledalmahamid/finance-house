/// Centralizes the application API endpoint paths.
abstract final class ApiEndpoints {
  ApiEndpoints._();

  static const defaultPageSize = 20;

  static const mockHealth = '/mock/health';
  static const walletBalance = '/wallet/balance';
  static const walletMonthlyLimits = '/wallet/monthly-limits';
  static const walletTransactions = '/wallet/transactions';
  static const beneficiaries = '/beneficiaries';
  static const topUpOptions = '/top-up/options';
  static const topUp = '/top-up';

  static String beneficiary(String id) => '$beneficiaries/$id';
}
