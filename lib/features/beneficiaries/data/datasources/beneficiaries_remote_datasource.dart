import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/core/base/base_remote_data_source.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/network/api_endpoints.dart';

/// Defines remote beneficiary operations.
abstract class BeneficiariesRemoteDataSource {
  Future<List<BeneficiaryModel>> getBeneficiaries();

  Future<BeneficiaryModel> addBeneficiary(BeneficiaryModel beneficiary);

  Future<void> removeBeneficiary(String beneficiaryId);
}

/// Executes beneficiary operations through the API.
class BeneficiariesRemoteDataSourceImpl extends BaseRemoteDataSource
    implements BeneficiariesRemoteDataSource {
  const BeneficiariesRemoteDataSourceImpl(super.apiClient);

  @override
  Future<List<BeneficiaryModel>> getBeneficiaries() {
    return execute(() async {
      final response = await apiClient.get<List<dynamic>>(
        ApiEndpoints.beneficiaries,
      );
      final data = response.data;
      if (data == null || data.any((item) => item is! Map)) {
        throw const FormatException('Expected beneficiaries JSON list.');
      }
      return data
          .map(
            (item) => BeneficiaryModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    });
  }

  @override
  Future<BeneficiaryModel> addBeneficiary(BeneficiaryModel beneficiary) {
    return execute(() async {
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.beneficiaries,
        data: beneficiary.toJson(),
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Beneficiary response was empty.');
      }
      return BeneficiaryModel.fromJson(data);
    });
  }

  @override
  Future<void> removeBeneficiary(String beneficiaryId) {
    return execute(() async {
      final response = await apiClient.delete<void>(
        ApiEndpoints.beneficiary(beneficiaryId),
      );
      if (response.statusCode != null &&
          (response.statusCode! < 200 || response.statusCode! >= 300)) {
        throw ServerException('Server returned status ${response.statusCode}.');
      }
    });
  }
}
