import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_repository.dart';
import 'package:finance_house/core/error/failures.dart';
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
  Future<Either<Failure, List<Transaction>>> getTransactionHistory() {
    return execute(
      () async {
        final models = await remoteDataSource.getTransactionHistory();
        await cacheSafely(
          () => localDataSource.cacheTransactionHistory(models),
        );
        return models.map((model) => model.toEntity()).toList();
      },
      onCache: () async {
        final models = await localDataSource.getCachedTransactionHistory();
        return models
            .map((model) => model.toEntity(isFromCache: true))
            .toList();
      },
    );
  }
}
