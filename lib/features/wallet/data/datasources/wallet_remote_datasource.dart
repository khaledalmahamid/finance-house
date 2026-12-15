import 'package:finance_house/core/base/base_remote_data_source.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/core/network/api_endpoints.dart';
import 'package:finance_house/features/wallet/data/models/monthly_limit_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:finance_house/features/wallet/data/models/wallet_balance_model.dart';

/// Defines remote wallet operations.
abstract class WalletRemoteDataSource {
  Future<WalletBalanceModel> getWalletBalance();

  Future<MonthlyLimitModel> getMonthlyLimits();

  Future<PaginatedResult<TransactionModel>> getTransactionHistory({
    int page = 1,
    int limit = ApiEndpoints.defaultPageSize,
  });
}

/// Executes wallet operations through the API.
class WalletRemoteDataSourceImpl extends BaseRemoteDataSource
    implements WalletRemoteDataSource {
  const WalletRemoteDataSourceImpl(super.apiClient);

  @override
  Future<WalletBalanceModel> getWalletBalance() {
    return execute(() async {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.walletBalance,
      );
      final statusCode = response.statusCode;
      final Object? data = response.data;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw ServerException(
          'Server returned status ${statusCode ?? 'unknown'}.',
        );
      }
      if (data == null) {
        throw const ServerException('Wallet balance response was empty.');
      }
      if (data is! Map) {
        throw const FormatException('Expected a wallet balance JSON object.');
      }
      return WalletBalanceModel.fromJson(Map<String, dynamic>.from(data));
    });
  }

  @override
  Future<MonthlyLimitModel> getMonthlyLimits() {
    return execute(() async {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.walletMonthlyLimits,
      );
      final statusCode = response.statusCode;
      final Object? data = response.data;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw ServerException(
          'Server returned status ${statusCode ?? 'unknown'}.',
        );
      }
      if (data == null) {
        throw const ServerException('Monthly limits response was empty.');
      }
      if (data is! Map) {
        throw const FormatException('Expected monthly limits JSON object.');
      }
      return MonthlyLimitModel.fromJson(Map<String, dynamic>.from(data));
    });
  }

  @override
  Future<PaginatedResult<TransactionModel>> getTransactionHistory({
    int page = 1,
    int limit = ApiEndpoints.defaultPageSize,
  }) {
    return execute(() async {
      final response = await apiClient.get<Map<String, dynamic>>(
        ApiEndpoints.walletTransactions,
        queryParameters: {'page': page, 'limit': limit},
      );
      final statusCode = response.statusCode;
      final Object? data = response.data;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw ServerException(
          'Server returned status ${statusCode ?? 'unknown'}.',
        );
      }
      if (data == null) {
        throw const ServerException('Transaction history response was empty.');
      }
      if (data is! Map) {
        throw const FormatException('Expected a paginated transaction object.');
      }
      final responseData = Map<String, dynamic>.from(data);
      final items = responseData['items'];
      final currentPage = responseData['current_page'];
      final hasMore = responseData['has_more'];
      if (items is! List || currentPage is! int || hasMore is! bool) {
        throw const FormatException('Invalid transaction pagination data.');
      }
      final transactions = items.map((item) {
        if (item is! Map) {
          throw const FormatException('Expected JSON objects in transactions.');
        }
        return TransactionModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();
      return PaginatedResult<TransactionModel>(
        items: transactions,
        currentPage: currentPage,
        hasMore: hasMore,
      );
    });
  }
}
