import 'dart:convert';

import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/core/storage/storage_keys.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';

/// Defines local beneficiary snapshot access.
abstract class BeneficiariesLocalDataSource {
  Future<List<BeneficiaryModel>> getCachedBeneficiaries();

  Future<void> cacheBeneficiaries(List<BeneficiaryModel> beneficiaries);

  Future<void> removeCachedBeneficiary(String beneficiaryId);
}

/// Stores and retrieves beneficiary snapshots locally.
class BeneficiariesLocalDataSourceImpl implements BeneficiariesLocalDataSource {
  final LocalStorage _localStorage;

  const BeneficiariesLocalDataSourceImpl(this._localStorage);

  @override
  Future<List<BeneficiaryModel>> getCachedBeneficiaries() async {
    try {
      final value = _localStorage.getString(StorageKeys.beneficiaries);
      if (value == null || value.isEmpty) {
        throw const CacheException('Cached beneficiaries were not found.');
      }
      final decoded = jsonDecode(value);
      if (decoded is! List || decoded.any((item) => item is! Map)) {
        throw const CacheException('Cached beneficiaries are invalid.');
      }
      return decoded
          .map(
            (item) => BeneficiaryModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (error) {
      if (error is CacheException) {
        rethrow;
      }
      throw const CacheException('Cached beneficiaries are invalid.');
    }
  }

  @override
  Future<void> cacheBeneficiaries(List<BeneficiaryModel> beneficiaries) async {
    final saved = await _localStorage.setString(
      StorageKeys.beneficiaries,
      jsonEncode(
        beneficiaries.map((beneficiary) => beneficiary.toJson()).toList(),
      ),
    );
    if (!saved) {
      throw const CacheException('Could not cache beneficiaries.');
    }
  }

  @override
  Future<void> removeCachedBeneficiary(String beneficiaryId) async {
    try {
      final beneficiaries = await getCachedBeneficiaries();
      await cacheBeneficiaries(
        beneficiaries
            .where((beneficiary) => beneficiary.id != beneficiaryId)
            .toList(),
      );
    } on CacheException catch (error) {
      if (error.message.contains('were not found')) {
        return;
      }
      rethrow;
    }
  }
}
