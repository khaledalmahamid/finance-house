import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/add_beneficiary.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements BeneficiaryRepository {
  List<Beneficiary> beneficiaries;
  Beneficiary? added;
  Failure? getFailure;

  _Repository([this.beneficiaries = const []]);

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() async {
    if (getFailure != null) return Left(getFailure!);
    return Right(beneficiaries);
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(
    Beneficiary beneficiary,
  ) async {
    added = beneficiary;
    return Right(beneficiary);
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) async {
    return const Right(null);
  }
}

void main() {
  test('requires a nickname and valid UAE phone number', () async {
    final repository = _Repository();
    final useCase = AddBeneficiary(repository);

    final missingName = await useCase(
      const Beneficiary(id: '', name: ' ', phoneNumber: '0501234567'),
    );
    final invalidPhone = await useCase(
      const Beneficiary(id: '', name: 'Sarah', phoneNumber: '0531234567'),
    );

    expect(missingName, isA<Left<Failure, Beneficiary>>());
    expect(invalidPhone, isA<Left<Failure, Beneficiary>>());
  });

  test(
    'enforces nickname length, maximum count, and duplicate phones',
    () async {
      final tooLong = _Repository();
      final tooLongResult = await AddBeneficiary(tooLong)(
        const Beneficiary(
          id: '',
          name: '123456789012345678901',
          phoneNumber: '0501234567',
        ),
      );
      expect(tooLongResult, isA<Left<Failure, Beneficiary>>());

      final duplicate = _Repository([
        const Beneficiary(id: '1', name: 'Sarah', phoneNumber: '+971501234567'),
      ]);
      final duplicateResult = await AddBeneficiary(duplicate)(
        const Beneficiary(id: '', name: 'Mum', phoneNumber: '0501234567'),
      );
      expect(duplicateResult, isA<Left<Failure, Beneficiary>>());

      final full = _Repository(
        List.generate(
          5,
          (index) => Beneficiary(
            id: '$index',
            name: 'Person $index',
            phoneNumber: '+97150${index}234567',
          ),
        ),
      );
      final fullResult = await AddBeneficiary(full)(
        const Beneficiary(id: '', name: 'New', phoneNumber: '0551234567'),
      );
      expect(fullResult, isA<Left<Failure, Beneficiary>>());
    },
  );

  test('normalizes the phone before calling the repository', () async {
    final repository = _Repository();

    final result = await AddBeneficiary(repository)(
      const Beneficiary(id: '', name: 'Sarah', phoneNumber: '050 123 4567'),
    );

    expect(result, isA<Right<Failure, Beneficiary>>());
    expect(repository.added?.phoneNumber, '+971501234567');
  });

  test(
    'still attempts remote add when retrieval only has cached data',
    () async {
      final cachedRepository = _Repository([
        const Beneficiary(
          id: '1',
          name: 'Cached person',
          phoneNumber: '+971501234567',
          isFromCache: true,
        ),
      ]);
      final useCase = AddBeneficiary(cachedRepository);

      final result = await useCase(
        const Beneficiary(
          id: '',
          name: 'New person',
          phoneNumber: '0501234567',
        ),
      );

      expect(result, isA<Right<Failure, Beneficiary>>());
      expect(cachedRepository.added?.name, 'New person');
    },
  );

  test('still attempts remote add when retrieval fails', () async {
    final repository = _Repository()..getFailure = const NetworkFailure();

    final result = await AddBeneficiary(repository)(
      const Beneficiary(id: '', name: 'New person', phoneNumber: '0501234567'),
    );

    expect(result, isA<Right<Failure, Beneficiary>>());
    expect(repository.added?.phoneNumber, '+971501234567');
  });
}
