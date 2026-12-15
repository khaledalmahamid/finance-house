import 'package:finance_house/core/base/base_remote_data_source.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/network/api_endpoints.dart';
import 'package:finance_house/features/top_up/data/models/top_up_option_model.dart';
import 'package:finance_house/features/top_up/data/models/top_up_request_model.dart';
import 'package:finance_house/features/top_up/data/models/transaction_result_model.dart';

/// Defines remote top-up operations.
abstract class TopUpRemoteDataSource {
  Future<List<TopUpOptionModel>> getTopUpOptions();
  Future<TransactionResultModel> performTopUp(TopUpRequestModel request);
}

/// Executes top-up operations through the API.
class TopUpRemoteDataSourceImpl extends BaseRemoteDataSource
    implements TopUpRemoteDataSource {
  const TopUpRemoteDataSourceImpl(super.apiClient);

  @override
  Future<List<TopUpOptionModel>> getTopUpOptions() {
    return execute(() async {
      final response = await apiClient.get<List<dynamic>>(
        ApiEndpoints.topUpOptions,
      );
      if (response.data == null || response.data!.any((item) => item is! Map)) {
        throw const FormatException('Expected top-up options JSON list.');
      }
      return response.data!
          .map(
            (item) => TopUpOptionModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    });
  }

  @override
  Future<TransactionResultModel> performTopUp(TopUpRequestModel request) {
    return execute(() async {
      final response = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.topUp,
        data: request.toJson(),
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException('Top-up response was empty.');
      }
      return TransactionResultModel.fromJson(data);
    });
  }
}
