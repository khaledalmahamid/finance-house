import 'dart:convert';

import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/core/storage/storage_keys.dart';
import 'package:finance_house/features/top_up/data/models/top_up_option_model.dart';
import 'package:finance_house/features/top_up/data/models/transaction_result_model.dart';

/// Defines local top-up snapshot access.
abstract class TopUpLocalDataSource {
  Future<List<TopUpOptionModel>> getCachedTopUpOptions();
  Future<void> cacheTopUpOptions(List<TopUpOptionModel> options);
  Future<void> cacheTransactionResult(TransactionResultModel result);
}

/// Stores and retrieves top-up snapshots locally.
class TopUpLocalDataSourceImpl implements TopUpLocalDataSource {
  final LocalStorage storage;

  const TopUpLocalDataSourceImpl(this.storage);

  @override
  Future<List<TopUpOptionModel>> getCachedTopUpOptions() async {
    final raw = storage.getString(StorageKeys.topUpOptions);
    if (raw == null || raw.isEmpty) {
      throw const CacheException('Cached top-up options were not found.');
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List || decoded.any((item) => item is! Map)) {
        throw const FormatException();
      }
      return decoded
          .map(
            (item) => TopUpOptionModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      throw const CacheException('Cached top-up options are invalid.');
    }
  }

  @override
  Future<void> cacheTopUpOptions(List<TopUpOptionModel> options) async {
    if (!await storage.setString(
      StorageKeys.topUpOptions,
      jsonEncode(options.map((option) => option.toJson()).toList()),
    )) {
      throw const CacheException('Could not cache top-up options.');
    }
  }

  @override
  Future<void> cacheTransactionResult(TransactionResultModel result) async {
    if (!await storage.setString(
      StorageKeys.topUpResult,
      jsonEncode(result.toJson()),
    )) {
      throw const CacheException('Could not cache top-up result.');
    }
  }
}
