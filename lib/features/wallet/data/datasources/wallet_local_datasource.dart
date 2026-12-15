import 'dart:convert';

import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/core/storage/storage_keys.dart';
import 'package:finance_house/features/wallet/data/models/monthly_limit_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:finance_house/features/wallet/data/models/wallet_balance_model.dart';

/// Defines local wallet snapshot access.
abstract class WalletLocalDataSource {
  Future<WalletBalanceModel> getCachedWalletBalance();

  Future<MonthlyLimitModel> getCachedMonthlyLimits();

  Future<List<TransactionModel>> getCachedTransactionHistory();

  Future<PaginatedResult<TransactionModel>> getCachedTransactionHistoryPage({
    required int page,
    required int limit,
  });

  Future<void> cacheWalletBalance(WalletBalanceModel balance);

  Future<void> cacheMonthlyLimits(MonthlyLimitModel limits);

  Future<void> cacheTransactionHistory(List<TransactionModel> transactions);

  Future<void> cacheTransactionHistoryPage(
    PaginatedResult<TransactionModel> page,
  );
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
        _readJsonMap(StorageKeys.walletBalance),
      );
      if (balance.monthlyLimitFils != _overallMonthlyLimitFils) {
        await _localStorage.remove(StorageKeys.walletBalance);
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
        _readJsonMap(StorageKeys.walletMonthlyLimits),
      );
      final validPerBeneficiaryLimits = {
        _verifiedPerBeneficiaryLimitFils,
        _unverifiedPerBeneficiaryLimitFils,
      };
      if (limits.totalLimitFils != _overallMonthlyLimitFils ||
          !validPerBeneficiaryLimits.contains(limits.perBeneficiaryLimitFils)) {
        await _localStorage.remove(StorageKeys.walletMonthlyLimits);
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
      final decoded = _decode(StorageKeys.walletTransactions);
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
  Future<PaginatedResult<TransactionModel>> getCachedTransactionHistoryPage({
    required int page,
    required int limit,
  }) async {
    final transactions = _sortTransactions(await getCachedTransactionHistory());
    final start = (page - 1) * limit;
    final end = start >= transactions.length
        ? start
        : (start + limit < transactions.length
              ? start + limit
              : transactions.length);
    return PaginatedResult<TransactionModel>(
      items: start >= transactions.length
          ? const []
          : transactions.sublist(start, end),
      currentPage: page,
      hasMore: end < transactions.length,
    );
  }

  @override
  Future<void> cacheWalletBalance(WalletBalanceModel balance) {
    return _writeJson(StorageKeys.walletBalance, balance.toJson());
  }

  @override
  Future<void> cacheMonthlyLimits(MonthlyLimitModel limits) {
    return _writeJson(StorageKeys.walletMonthlyLimits, limits.toJson());
  }

  @override
  Future<void> cacheTransactionHistory(List<TransactionModel> transactions) {
    return _writeJson(
      StorageKeys.walletTransactions,
      transactions.map((transaction) => transaction.toJson()).toList(),
    );
  }

  @override
  Future<void> cacheTransactionHistoryPage(
    PaginatedResult<TransactionModel> page,
  ) async {
    List<TransactionModel> cached;
    try {
      cached = await getCachedTransactionHistory();
    } catch (_) {
      cached = const [];
    }

    final byId = <String, TransactionModel>{
      for (final transaction in cached) transaction.id: transaction,
    };
    for (final transaction in page.items) {
      byId[transaction.id] = transaction;
    }
    await cacheTransactionHistory(_sortTransactions(byId.values.toList()));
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

  List<TransactionModel> _sortTransactions(
    List<TransactionModel> transactions,
  ) {
    return transactions
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  }
}
