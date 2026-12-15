import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_repository.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_local_datasource.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_remote_datasource.dart';
import 'package:finance_house/features/top_up/data/models/top_up_request_model.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/domain/repositories/top_up_repository.dart';

/// Coordinates remote top-up operations.
class TopUpRepositoryImpl extends BaseRepository implements TopUpRepository {
  final TopUpRemoteDataSource remoteDataSource;
  final TopUpLocalDataSource localDataSource;

  const TopUpRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<TopUpOption>>> getTopUpOptions() {
    return execute(
      () async {
        final models = await remoteDataSource.getTopUpOptions();
        await cacheSafely(() => localDataSource.cacheTopUpOptions(models));
        return models
            .map(
              (model) => TopUpOption(
                id: model.id,
                label: model.label,
                amountFils: model.amountFils,
              ),
            )
            .toList();
      },
      onCache: () async {
        final models = await localDataSource.getCachedTopUpOptions();
        return models
            .map(
              (model) => TopUpOption(
                id: model.id,
                label: model.label,
                amountFils: model.amountFils,
              ),
            )
            .toList();
      },
    );
  }

  @override
  Future<Either<Failure, TransactionResult>> performTopUp({
    required String beneficiaryId,
    required int amountFils,
    required String optionId,
  }) {
    return execute(() async {
      final model = await remoteDataSource.performTopUp(
        TopUpRequestModel(
          beneficiaryId: beneficiaryId,
          amountFils: amountFils,
          optionId: optionId,
        ),
      );
      await cacheSafely(() => localDataSource.cacheTransactionResult(model));
      return TransactionResult(
        transactionId: model.transactionId,
        status: model.status,
        message: model.message,
        beneficiaryName: model.beneficiaryName,
        beneficiaryPhoneNumber: model.beneficiaryPhoneNumber,
        amountFils: model.amountFils,
        feeFils: model.feeFils,
        totalFils: model.totalFils,
        createdAt: model.createdAt,
      );
    });
  }
}
