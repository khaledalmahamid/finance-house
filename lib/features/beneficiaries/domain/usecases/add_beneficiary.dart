import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/utils/app_validator.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/features/beneficiaries/domain/beneficiary_rules.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';

/// Adds a beneficiary through the repository.
class AddBeneficiary extends BaseUseCase<Beneficiary, Beneficiary> {
  final BeneficiaryRepository repository;

  const AddBeneficiary(this.repository);

  @override
  Future<Either<Failure, Beneficiary>> call(Beneficiary params) async {
    final name = params.name.trim();
    final nicknameError =
        AppValidator.required(params.name, message: 'Nickname is required.') ??
        AppValidator.maxLength(
          params.name.trim(),
          20,
          message: 'Nickname must be 20 characters or fewer.',
        );
    if (nicknameError != null) {
      return Left<Failure, Beneficiary>(ValidationFailure(nicknameError));
    }
    final normalizedPhone = params.phoneNumber.toNormalizedUaePhone();
    final phoneError = AppValidator.uaeMobile(params.phoneNumber);
    if (phoneError != null || normalizedPhone == null) {
      return Left<Failure, Beneficiary>(
        ValidationFailure(phoneError ?? 'Enter a valid UAE mobile number.'),
      );
    }

    final newBeneficiary = Beneficiary(
      id: params.id,
      name: name,
      phoneNumber: normalizedPhone,
      monthlyUsageFils: params.monthlyUsageFils,
    );
    final existingResult = await repository.getBeneficiaries();
    return existingResult.fold(
      (_) => repository.addBeneficiary(newBeneficiary),
      (existing) {
        if (existing.any((item) => item.isFromCache)) {
          return repository.addBeneficiary(newBeneficiary);
        }
        if (existing.length >= BeneficiaryRules.maximumActiveBeneficiaries) {
          return const Left<Failure, Beneficiary>(
            ValidationFailure('You can add up to five beneficiaries.'),
          );
        }
        if (existing.any(
          (item) => item.phoneNumber.toNormalizedUaePhone() == normalizedPhone,
        )) {
          return const Left<Failure, Beneficiary>(
            ValidationFailure('This mobile number is already active.'),
          );
        }
        return repository.addBeneficiary(newBeneficiary);
      },
    );
  }
}
