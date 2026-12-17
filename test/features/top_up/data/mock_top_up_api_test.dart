import 'package:dio/dio.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/mock_api.dart';
import 'package:finance_house/features/top_up/data/models/transaction_result_model.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'returns supported options and applies a successful top-up atomically',
    () async {
      final dio = Dio();
      MockApi(dio);
      final client = ApiClient(dio);
      final options = await client.get<List<dynamic>>('/top-up/options');
      expect(options.data, hasLength(7));

      final resultResponse = await client.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': 5000,
          'option_id': 'top-up-5000',
        },
      );
      final result = TransactionResultModel.fromJson(resultResponse.data!);
      expect(result.isSuccessful, isTrue);
      expect(result.feeFils, 300);
      expect(result.totalAmountFils, 5300);

      final balance = await client.get<Map<String, dynamic>>('/wallet/balance');
      expect(balance.data?['balance_fils'], 244700);
      final limits = await client.get<Map<String, dynamic>>(
        '/wallet/monthly-limits',
      );
      expect(limits.data?['used_fils'], 10000);

      final beneficiaries = await client.get<List<dynamic>>('/beneficiaries');
      final sarah = BeneficiaryModel.fromJson(
        Map<String, dynamic>.from(beneficiaries.data!.first as Map),
      );
      expect(sarah.monthlyUsageFils, 10000);

      final transactions = await client.get<Map<String, dynamic>>(
        '/wallet/transactions',
        queryParameters: {'page': 1, 'limit': 20},
      );
      final latest = TransactionModel.fromJson(
        Map<String, dynamic>.from(
          (transactions.data!['items'] as List).first as Map,
        ),
      );
      expect(latest.amountFils, 5000);
      expect(latest.feeFils, 300);
      expect(latest.totalAmountFils, 5300);
      expect(latest.status.name, 'successful');
    },
  );

  test('does not change financial state for an invalid beneficiary', () async {
    final dio = Dio();
    MockApi(dio);
    final client = ApiClient(dio);
    final before = await client.get<Map<String, dynamic>>('/wallet/balance');
    final result = await client.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'removed-beneficiary',
        'amount_fils': 10000,
        'option_id': 'top-up-10000',
      },
    );
    expect(result.data?['status'], 'failed');
    final after = await client.get<Map<String, dynamic>>('/wallet/balance');
    expect(after.data?['balance_fils'], before.data?['balance_fils']);
  });

  test('accepts a custom amount without an option id', () async {
    final dio = Dio();
    MockApi(dio);
    final client = ApiClient(dio);

    final result = await client.post<Map<String, dynamic>>(
      '/top-up',
      data: {'beneficiary_id': 'beneficiary-sarah', 'amount_fils': 1200},
    );

    expect(result.data?['status'], 'successful');
    expect(result.data?['amount_fils'], 1200);
    expect(result.data?['total_fils'], 1500);
    final balance = await client.get<Map<String, dynamic>>('/wallet/balance');
    expect(balance.data?['balance_fils'], 248500);
  });

  test('rejects an option id whose amount does not match', () async {
    final dio = Dio();
    MockApi(dio);
    final client = ApiClient(dio);

    final result = await client.post<Map<String, dynamic>>(
      '/top-up',
      data: {
        'beneficiary_id': 'beneficiary-sarah',
        'amount_fils': 1200,
        'option_id': 'top-up-5000',
      },
    );

    expect(result.data?['status'], 'failed');
    final balance = await client.get<Map<String, dynamic>>('/wallet/balance');
    expect(balance.data?['balance_fils'], 250000);
  });

  test('rejects custom amounts outside the whole AED 5 to 100 range', () async {
    final dio = Dio();
    MockApi(dio);
    final client = ApiClient(dio);

    for (final amountFils in [400, 10100, 1250]) {
      final result = await client.post<Map<String, dynamic>>(
        '/top-up',
        data: {
          'beneficiary_id': 'beneficiary-sarah',
          'amount_fils': amountFils,
        },
      );
      expect(result.data?['status'], 'failed');
    }
  });
}
