import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_repository.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';

/// Coordinates remote and cached wallet data.
class WalletRepositoryImpl extends BaseRepository implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final WalletLocalDataSource localDataSource;

  const WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, WalletBalance>> getWalletBalance() {
    return execute(
      () async {
        final model = await remoteDataSource.getWalletBalance();
        await cacheSafely(() => localDataSource.cacheWalletBalance(model));
        return model.toEntity();
      },
      onCache: () async {
        final model = await localDataSource.getCachedWalletBalance();
        return model.toEntity(isFromCache: true);
      },
    );
  }

  @override
  Future<Either<Failure, MonthlyLimit>> getMonthlyLimits() {
    return execute(
      () async {
        final model = await remoteDataSource.getMonthlyLimits();
        await cacheSafely(() => localDataSource.cacheMonthlyLimits(model));
        return model.toEntity();
      },
      onCache: () async {
        final model = await localDataSource.getCachedMonthlyLimits();
        return model.toEntity(isFromCache: true);
      },
    );
  }

  @override
  Future<Either<Failure, PaginatedResult<Transaction>>> getTransactionHistory({
    required int page,
    required int limit,
  }) {
    return execute(
      () async {
        final remotePage = await remoteDataSource.getTransactionHistory(
          page: page,
          limit: limit,
        );
        await cacheSafely(
          () => localDataSource.cacheTransactionHistoryPage(remotePage),
        );
        return PaginatedResult<Transaction>(
          items: remotePage.items.map((model) => model.toEntity()).toList(),
          currentPage: remotePage.currentPage,
          hasMore: remotePage.hasMore,
        );
      },
      onCache: () async {
        final cachedPage = await localDataSource
            .getCachedTransactionHistoryPage(page: page, limit: limit);
        return PaginatedResult<Transaction>(
          items: cachedPage.items
              .map((model) => model.toEntity(isFromCache: true))
              .toList(),
          currentPage: cachedPage.currentPage,
          hasMore: cachedPage.hasMore,
        );
      },
    );
  }
}
