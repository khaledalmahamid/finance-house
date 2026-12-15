import 'package:dio/dio.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  test('parses wallet balance responses in the feature data source', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    adapter.onGet(
      '/wallet/balance',
      (server) => server.reply(200, {
        'balance_fils': 250000,
        'currency': 'AED',
        'is_verified': true,
        'monthly_usage_fils': 5000,
        'monthly_limit_fils': 300000,
      }),
    );
    final source = WalletRemoteDataSourceImpl(ApiClient(dio));

    final result = await source.getWalletBalance();

    expect(result.balanceFils, 250000);
    expect(result.currency, 'AED');
  });

  test('preserves empty transaction lists', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    adapter.onGet(
      '/wallet/transactions',
      (server) => server.reply(200, {
        'items': [],
        'current_page': 1,
        'has_more': false,
      }),
    );
    final source = WalletRemoteDataSourceImpl(ApiClient(dio));

    final result = await source.getTransactionHistory();

    expect(result.items, isEmpty);
  });

  test('parses transaction list models', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    adapter.onGet(
      '/wallet/transactions',
      (server) => server.replyCallback(200, (options) {
        expect(options.queryParameters['page'], 2);
        expect(options.queryParameters['limit'], 5);
        return {
          'items': [
            {
              'id': 'FH-1',
              'beneficiary_name': 'Sarah Ahmed',
              'beneficiary_phone_number': '+971 50 123 4567',
              'amount_fils': 5000,
              'fee_fils': 300,
              'total_fils': 5300,
              'created_at': '2024-09-18T10:24:00Z',
              'status': 'successful',
            },
          ],
          'current_page': 2,
          'has_more': true,
        };
      }),
    );
    final source = WalletRemoteDataSourceImpl(ApiClient(dio));

    final result = await source.getTransactionHistory(page: 2, limit: 5);

    expect(result.items.single, isA<TransactionModel>());
    expect(result.items.single.totalFils, 5300);
    expect(result.currentPage, 2);
    expect(result.hasMore, isTrue);
  });

  test('maps malformed feature responses to ServerException', () async {
    final dio = Dio();
    final adapter = DioAdapter(dio: dio);
    adapter.onGet(
      '/wallet/balance',
      (server) => server.reply(200, {'balance_fils': 'invalid'}),
    );
    final source = WalletRemoteDataSourceImpl(ApiClient(dio));

    expect(source.getWalletBalance, throwsA(isA<Exception>()));
  });
}
