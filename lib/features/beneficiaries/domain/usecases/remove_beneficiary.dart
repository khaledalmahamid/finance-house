import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';

/// Removes a beneficiary through the repository.
class RemoveBeneficiary extends BaseUseCase<void, String> {
  final BeneficiaryRepository repository;

  const RemoveBeneficiary(this.repository);

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.removeBeneficiary(params);
  }
}
