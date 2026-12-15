import 'package:dio/dio.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/mock_api.dart';
import 'package:finance_house/features/wallet/data/models/monthly_limit_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:finance_house/features/wallet/data/models/wallet_balance_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApiClient receives the mock health response', () async {
    final dio = Dio();
    MockApi(dio);
    final apiClient = ApiClient(dio);

    final response = await apiClient.get<Map<String, dynamic>>('/mock/health');

    expect(response.statusCode, 200);
    expect(response.data?['status'], 'ok');
    expect(response.data?['message'], 'Mock response');
  });

  test('ApiClient receives the wallet balance response', () async {
    final dio = Dio();
    MockApi(dio);
    final apiClient = ApiClient(dio);

    final response = await apiClient.get<Map<String, dynamic>>(
      '/wallet/balance',
    );
    final balance = WalletBalanceModel.fromJson(response.data!);

    expect(response.statusCode, 200);
    expect(balance.balanceFils, 250000);
    expect(balance.currency, 'AED');
    expect(balance.isVerified, isTrue);
    expect(balance.monthlyUsageFils, 5000);
    expect(balance.monthlyLimitFils, 300000);
  });

  test('ApiClient receives the wallet monthly limits response', () async {
    final dio = Dio();
    MockApi(dio);
    final apiClient = ApiClient(dio);

    final response = await apiClient.get<Map<String, dynamic>>(
      '/wallet/monthly-limits',
    );
    final limits = MonthlyLimitModel.fromJson(response.data!);

    expect(response.statusCode, 200);
    expect(limits.totalLimitFils, 300000);
    expect(limits.usedFils, 5000);
    expect(limits.perBeneficiaryLimitFils, 100000);
    expect(limits.currency, 'AED');
    expect(response.data?['unverified_per_beneficiary_limit_fils'], 50000);
  });

  test(
    'ApiClient receives successful and failed wallet transactions',
    () async {
      final dio = Dio();
      MockApi(dio);
      final apiClient = ApiClient(dio);

      final response = await apiClient.get<Map<String, dynamic>>(
        '/wallet/transactions',
        queryParameters: {'page': 1, 'limit': 20},
      );
      final transactions = (response.data!['items'] as List)
          .map(
            (item) => TransactionModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();

      expect(response.statusCode, 200);
      expect(transactions, hasLength(2));
      expect(transactions[0].status.name, 'successful');
      expect(transactions[0].totalFils, 5300);
      expect(transactions[1].status.name, 'failed');
      expect(transactions[1].totalFils, 2300);
    },
  );

  test('paginates transactions in stable newest-first order', () async {
    final fixture = List<Map<String, dynamic>>.generate(5, (index) {
      final createdAt = DateTime.utc(2024, 9, 18 - index);
      return {
        'id': 'transaction-$index',
        'beneficiary_name': 'Sarah Ahmed',
        'beneficiary_phone_number': '+971501234567',
        'amount_fils': 5000,
        'fee_fils': 300,
        'total_fils': 5300,
        'created_at': createdAt.toIso8601String(),
        'status': 'successful',
      };
    });
    final dio = Dio();
    MockApi(dio, initialTransactions: fixture);
    final apiClient = ApiClient(dio);

    final firstPage = await apiClient.get<Map<String, dynamic>>(
      '/wallet/transactions',
      queryParameters: {'page': 1, 'limit': 2},
    );
    final secondPage = await apiClient.get<Map<String, dynamic>>(
      '/wallet/transactions',
      queryParameters: {'page': 2, 'limit': 2},
    );

    expect(firstPage.data?['current_page'], 1);
    expect(firstPage.data?['has_more'], isTrue);
    expect((firstPage.data?['items'] as List).first['id'], 'transaction-0');
    expect((firstPage.data?['items'] as List), hasLength(2));
    expect(secondPage.data?['current_page'], 2);
    expect(secondPage.data?['has_more'], isTrue);
    expect((secondPage.data?['items'] as List).first['id'], 'transaction-2');
  });

  test('unverified fixture exposes the AED 500 beneficiary limit', () async {
    final dio = Dio();
    MockApi(dio, userType: MockUserType.unverified);
    final apiClient = ApiClient(dio);

    final balance = await apiClient.get<Map<String, dynamic>>(
      '/wallet/balance',
    );
    final limits = await apiClient.get<Map<String, dynamic>>(
      '/wallet/monthly-limits',
    );
    final beneficiaries = await apiClient.get<List<dynamic>>('/beneficiaries');

    expect(balance.data?['is_verified'], isFalse);
    expect(limits.data?['per_beneficiary_limit_fils'], 50000);
    expect((beneficiaries.data!.first as Map)['monthly_limit_fils'], 50000);
  });

  test('monthly usage resets at the UAE calendar-month boundary', () async {
    for (final userType in MockUserType.values) {
      var now = DateTime.utc(2026, 1, 31, 19, 59);
      final dio = Dio();
      MockApi(dio, userType: userType, clock: () => now);
      final apiClient = ApiClient(dio);

      await apiClient.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': 5000,
          'option_id': 'top-up-5000',
        },
      );
      var limits = await apiClient.get<Map<String, dynamic>>(
        '/wallet/monthly-limits',
      );
      expect(limits.data?['used_fils'], 10000);

      now = DateTime.utc(2026, 1, 31, 20, 0);
      limits = await apiClient.get<Map<String, dynamic>>(
        '/wallet/monthly-limits',
      );
      expect(limits.data?['used_fils'], 0);
      expect(
        limits.data?['per_beneficiary_limit_fils'],
        userType == MockUserType.verified ? 100000 : 50000,
      );

      final beneficiaries = await apiClient.get<List<dynamic>>(
        '/beneficiaries',
      );
      expect((beneficiaries.data!.first as Map)['monthly_usage_fils'], 0);

      final history = await apiClient.get<Map<String, dynamic>>(
        '/wallet/transactions',
        queryParameters: {'page': 1, 'limit': 20},
      );
      expect(history.data?['items'], hasLength(3));
    }
  });

  test('confirmed failure does not change financial state', () async {
    final dio = Dio();
    MockApi(dio, topUpOutcome: MockTopUpOutcome.failed);
    final apiClient = ApiClient(dio);

    final result = await apiClient.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'beneficiary-sarah',
        'amount_fils': 5000,
        'option_id': 'top-up-5000',
      },
    );
    final balance = await apiClient.get<Map<String, dynamic>>(
      '/wallet/balance',
    );
    final limits = await apiClient.get<Map<String, dynamic>>(
      '/wallet/monthly-limits',
    );

    expect(result.data?['status'], 'failed');
    expect(balance.data?['balance_fils'], 250000);
    expect(limits.data?['used_fils'], 5000);
  });

  test('pending outcome is visible without changing financial state', () async {
    final dio = Dio();
    MockApi(dio, topUpOutcome: MockTopUpOutcome.pending);
    final apiClient = ApiClient(dio);

    final result = await apiClient.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'beneficiary-sarah',
        'amount_fils': 5000,
        'option_id': 'top-up-5000',
      },
    );
    final balance = await apiClient.get<Map<String, dynamic>>(
      '/wallet/balance',
    );
    final history = await apiClient.get<Map<String, dynamic>>(
      '/wallet/transactions',
      queryParameters: {'page': 1, 'limit': 20},
    );

    expect(result.data?['status'], 'pending');
    expect(balance.data?['balance_fils'], 250000);
    expect((history.data!['items'] as List).first['status'], 'pending');
  });

  test(
    'enforces the exact unverified AED 500 limit through the mock API',
    () async {
      final dio = Dio();
      MockApi(dio, userType: MockUserType.unverified);
      final apiClient = ApiClient(dio);

      for (var index = 0; index < 4; index++) {
        final response = await apiClient.post<Map<String, dynamic>>(
          '/top-up',
          data: {
            'beneficiary_id': 'beneficiary-sarah',
            'amount_fils': 10000,
            'option_id': 'top-up-10000',
          },
        );
        expect(response.data?['status'], 'successful');
      }

      final exactBoundary = await apiClient.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': 5000,
          'option_id': 'top-up-5000',
        },
      );
      final beyondBoundary = await apiClient.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': 5000,
          'option_id': 'top-up-5000',
        },
      );
      final beneficiaries = await apiClient.get<List<dynamic>>(
        '/beneficiaries',
      );

      expect(exactBoundary.data?['status'], 'successful');
      expect(beyondBoundary.data?['status'], 'failed');
      expect((beneficiaries.data!.first as Map)['monthly_usage_fils'], 50000);
    },
  );

  test('enforces the exact verified AED 1,000 limit cumulatively', () async {
    final dio = Dio();
    MockApi(dio);
    final apiClient = ApiClient(dio);

    for (var index = 0; index < 9; index++) {
      final response = await apiClient.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': 10000,
          'option_id': 'top-up-10000',
        },
      );
      expect(response.data?['status'], 'successful');
    }

    final exactBoundary = await apiClient.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'beneficiary-sarah',
        'amount_fils': 5000,
        'option_id': 'top-up-5000',
      },
    );
    final beyondBoundary = await apiClient.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'beneficiary-sarah',
        'amount_fils': 5000,
        'option_id': 'top-up-5000',
      },
    );
    final beneficiaries = await apiClient.get<List<dynamic>>('/beneficiaries');
    final limits = await apiClient.get<Map<String, dynamic>>(
      '/wallet/monthly-limits',
    );

    expect(exactBoundary.data?['status'], 'successful');
    expect(beyondBoundary.data?['status'], 'failed');
    expect((beneficiaries.data!.first as Map)['monthly_usage_fils'], 100000);
    expect(limits.data?['used_fils'], 100000);
    expect(limits.data?['total_limit_fils'], 300000);
  });
}
