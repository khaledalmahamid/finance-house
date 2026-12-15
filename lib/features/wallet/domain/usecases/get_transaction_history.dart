import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/core/network/api_endpoints.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';

/// Retrieves wallet transaction history.
class GetTransactionHistoryParams {
  final int page;
  final int limit;

  const GetTransactionHistoryParams({
    required this.page,
    this.limit = ApiEndpoints.defaultPageSize,
  });
}

/// Retrieves one page of wallet transaction history.
class GetTransactionHistory
    extends
        BaseUseCase<PaginatedResult<Transaction>, GetTransactionHistoryParams> {
  final WalletRepository repository;

  const GetTransactionHistory(this.repository);

  @override
  Future<Either<Failure, PaginatedResult<Transaction>>> call(
    GetTransactionHistoryParams params,
  ) {
    return repository.getTransactionHistory(
      page: params.page,
      limit: params.limit,
    );
  }
}
