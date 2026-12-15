import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';

/// Defines the domain operations for beneficiaries.
abstract class BeneficiaryRepository {
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries();

  Future<Either<Failure, Beneficiary>> addBeneficiary(Beneficiary beneficiary);

  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId);
}
