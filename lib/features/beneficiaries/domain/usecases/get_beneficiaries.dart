import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';

/// Retrieves the active beneficiaries.
class GetBeneficiaries extends BaseUseCase<List<Beneficiary>, NoParams> {
  final BeneficiaryRepository repository;

  const GetBeneficiaries(this.repository);

  @override
  Future<Either<Failure, List<Beneficiary>>> call(NoParams params) {
    return repository.getBeneficiaries();
  }
}
