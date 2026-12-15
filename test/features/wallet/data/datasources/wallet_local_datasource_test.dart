import 'dart:convert';

import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/core/storage/storage_keys.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_local_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('rejects and removes stale monthly limit cache', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.walletMonthlyLimits: jsonEncode({
        'total_limit_fils': 3000000,
        'used_fils': 5000,
        'per_beneficiary_limit_fils': 100000,
        'currency': 'AED',
      }),
    });
    final preferences = await SharedPreferences.getInstance();
    final source = WalletLocalDataSourceImpl(LocalStorage(preferences));

    await expectLater(
      source.getCachedMonthlyLimits(),
      throwsA(isA<Exception>()),
    );
    expect(preferences.getString(StorageKeys.walletMonthlyLimits), isNull);
  });

  test('rejects and removes stale wallet balance limit cache', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.walletBalance: jsonEncode({
        'balance_fils': 250000,
        'currency': 'AED',
        'is_verified': true,
        'monthly_usage_fils': 5000,
        'monthly_limit_fils': 3000000,
      }),
    });
    final preferences = await SharedPreferences.getInstance();
    final source = WalletLocalDataSourceImpl(LocalStorage(preferences));

    await expectLater(
      source.getCachedWalletBalance(),
      throwsA(isA<Exception>()),
    );
    expect(preferences.getString(StorageKeys.walletBalance), isNull);
  });

  test('preserves the beneficiary monthly limit in local cache', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final source = BeneficiariesLocalDataSourceImpl(LocalStorage(preferences));
    const beneficiary = BeneficiaryModel(
      id: 'unverified-beneficiary',
      name: 'Sarah',
      phoneNumber: '+971501234567',
      monthlyLimitFils: 50000,
    );

    await source.cacheBeneficiaries(const [beneficiary]);
    final cached = await source.getCachedBeneficiaries();

    expect(cached.single.monthlyLimitFils, 50000);
  });
}
