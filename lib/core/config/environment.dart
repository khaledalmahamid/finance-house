/// Provides compile-time application environment settings.
abstract final class Environment {
  static const name = String.fromEnvironment('ENVIRONMENT');
  static const baseUrl = String.fromEnvironment('API_BASE_URL');
  static const enableMockApi = bool.fromEnvironment('ENABLE_MOCK_API');

  static bool get isDevelopment => name == 'development';

  static bool get isProduction => name == 'production';
}
