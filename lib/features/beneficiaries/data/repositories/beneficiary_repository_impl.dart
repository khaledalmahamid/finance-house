import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_repository.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_local_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_remote_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';

/// Coordinates remote and cached beneficiary data.
class BeneficiaryRepositoryImpl extends BaseRepository
    implements BeneficiaryRepository {
  final BeneficiariesRemoteDataSource remoteDataSource;
  final BeneficiariesLocalDataSource localDataSource;

  const BeneficiaryRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() {
    return execute(
      () async {
        final models = await remoteDataSource.getBeneficiaries();
        await cacheSafely(() => localDataSource.cacheBeneficiaries(models));
        return models.map((model) => _toEntity(model)).toList();
      },
      onCache: () async {
        final models = await localDataSource.getCachedBeneficiaries();
        return models
            .map((model) => _toEntity(model, isFromCache: true))
            .toList();
      },
    );
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(Beneficiary beneficiary) {
    return execute(() async {
      final model = await remoteDataSource.addBeneficiary(
        BeneficiaryModel(
          id: beneficiary.id,
          name: beneficiary.name,
          phoneNumber: beneficiary.phoneNumber,
          monthlyUsageFils: beneficiary.monthlyUsageFils,
          monthlyLimitFils: beneficiary.monthlyLimitFils,
        ),
      );
      await cacheSafely(() async {
        List<BeneficiaryModel> cached;
        try {
          cached = await localDataSource.getCachedBeneficiaries();
        } catch (_) {
          cached = const [];
        }
        await localDataSource.cacheBeneficiaries([
          ...cached.where((item) => item.id != model.id),
          model,
        ]);
      });
      return _toEntity(model);
    });
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) {
    return execute(() async {
      await remoteDataSource.removeBeneficiary(beneficiaryId);
      await cacheSafely(
        () => localDataSource.removeCachedBeneficiary(beneficiaryId),
      );
    });
  }

  Beneficiary _toEntity(BeneficiaryModel model, {bool isFromCache = false}) {
    return model.toEntity(isFromCache: isFromCache);
  }
}
