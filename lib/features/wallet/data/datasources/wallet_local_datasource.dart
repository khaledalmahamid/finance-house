import 'dart:convert';

import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/features/wallet/data/models/monthly_limit_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:finance_house/features/wallet/data/models/wallet_balance_model.dart';

/// Defines local wallet snapshot access.
abstract class WalletLocalDataSource {
  Future<WalletBalanceModel> getCachedWalletBalance();

  Future<MonthlyLimitModel> getCachedMonthlyLimits();

  Future<List<TransactionModel>> getCachedTransactionHistory();

  Future<void> cacheWalletBalance(WalletBalanceModel balance);

  Future<void> cacheMonthlyLimits(MonthlyLimitModel limits);

  Future<void> cacheTransactionHistory(List<TransactionModel> transactions);
}

/// Stores and retrieves wallet snapshots locally.
class WalletLocalDataSourceImpl implements WalletLocalDataSource {
  static const _overallMonthlyLimitFils = 300000;
  static const _verifiedPerBeneficiaryLimitFils = 100000;
  static const _unverifiedPerBeneficiaryLimitFils = 50000;

  final LocalStorage _localStorage;

  const WalletLocalDataSourceImpl(this._localStorage);

  @override
  Future<WalletBalanceModel> getCachedWalletBalance() async {
    try {
      final balance = WalletBalanceModel.fromJson(
        _readJsonMap('wallet_balance'),
      );
      if (balance.monthlyLimitFils != _overallMonthlyLimitFils) {
        await _localStorage.remove('wallet_balance');
        throw const CacheException('Cached wallet limits are outdated.');
      }
      return balance;
    } catch (error) {
      throw _cacheException(error, 'wallet balance');
    }
  }

  @override
  Future<MonthlyLimitModel> getCachedMonthlyLimits() async {
    try {
      final limits = MonthlyLimitModel.fromJson(
        _readJsonMap('wallet_monthly_limits'),
      );
      final validPerBeneficiaryLimits = {
        _verifiedPerBeneficiaryLimitFils,
        _unverifiedPerBeneficiaryLimitFils,
      };
      if (limits.totalLimitFils != _overallMonthlyLimitFils ||
          !validPerBeneficiaryLimits.contains(limits.perBeneficiaryLimitFils)) {
        await _localStorage.remove('wallet_monthly_limits');
        throw const CacheException('Cached monthly limits are outdated.');
      }
      return limits;
    } catch (error) {
      throw _cacheException(error, 'monthly limits');
    }
  }

  @override
  Future<List<TransactionModel>> getCachedTransactionHistory() async {
    try {
      final decoded = _decode('wallet_transactions');
      if (decoded is! List) {
        throw const CacheException('Cached transaction history is invalid.');
      }
      return decoded.map((item) {
        if (item is! Map) {
          throw const CacheException('Cached transaction item is invalid.');
        }
        return TransactionModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } catch (error) {
      throw _cacheException(error, 'transaction history');
    }
  }

  @override
  Future<void> cacheWalletBalance(WalletBalanceModel balance) {
    return _writeJson('wallet_balance', balance.toJson());
  }

  @override
  Future<void> cacheMonthlyLimits(MonthlyLimitModel limits) {
    return _writeJson('wallet_monthly_limits', limits.toJson());
  }

  @override
  Future<void> cacheTransactionHistory(List<TransactionModel> transactions) {
    return _writeJson(
      'wallet_transactions',
      transactions.map((transaction) => transaction.toJson()).toList(),
    );
  }

  Map<String, dynamic> _readJsonMap(String key) {
    final decoded = _decode(key);
    if (decoded is! Map) {
      throw const CacheException('Cached object is invalid.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  dynamic _decode(String key) {
    final value = _localStorage.getString(key);
    if (value == null || value.isEmpty) {
      throw CacheException('Cached $key was not found.');
    }
    return jsonDecode(value);
  }

  Future<void> _writeJson(String key, Object value) async {
    final saved = await _localStorage.setString(key, jsonEncode(value));
    if (!saved) {
      throw CacheException('Could not cache $key.');
    }
  }

  CacheException _cacheException(Object error, String dataName) {
    if (error is CacheException) {
      return error;
    }
    return CacheException('Cached $dataName is invalid.');
  }
}
