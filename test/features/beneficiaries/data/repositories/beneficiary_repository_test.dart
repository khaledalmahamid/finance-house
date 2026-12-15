import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_local_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_remote_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/beneficiaries/data/repositories/beneficiary_repository_impl.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:flutter_test/flutter_test.dart';

class _Remote implements BeneficiariesRemoteDataSource {
  List<BeneficiaryModel> beneficiaries;
  Exception? getError;
  Exception? addError;
  Exception? removeError;
  bool addCalled = false;
  bool removeCalled = false;

  _Remote(this.beneficiaries);

  @override
  Future<List<BeneficiaryModel>> getBeneficiaries() async {
    if (getError != null) throw getError!;
    return beneficiaries;
  }

  @override
  Future<BeneficiaryModel> addBeneficiary(BeneficiaryModel beneficiary) async {
    addCalled = true;
    if (addError != null) throw addError!;
    return beneficiary;
  }

  @override
  Future<void> removeBeneficiary(String beneficiaryId) async {
    removeCalled = true;
    if (removeError != null) throw removeError!;
  }
}

class _Local implements BeneficiariesLocalDataSource {
  final List<BeneficiaryModel> beneficiaries;

  _Local(this.beneficiaries);

  @override
  Future<List<BeneficiaryModel>> getCachedBeneficiaries() async {
    return beneficiaries;
  }

  @override
  Future<void> cacheBeneficiaries(List<BeneficiaryModel> beneficiaries) async {}

  @override
  Future<void> removeCachedBeneficiary(String beneficiaryId) async {}
}

void main() {
  test(
    'falls back to cached beneficiaries only for network failures',
    () async {
      final remote = _Remote(const [])..getError = const NetworkException();
      final repository = BeneficiaryRepositoryImpl(
        remoteDataSource: remote,
        localDataSource: _Local([
          const BeneficiaryModel(
            id: '1',
            name: 'Sarah',
            phoneNumber: '+971501234567',
          ),
        ]),
      );

      final result = await repository.getBeneficiaries();

      result.fold((_) => fail('Expected cached beneficiaries.'), (
        beneficiaries,
      ) {
        expect(beneficiaries, hasLength(1));
        expect(beneficiaries.single.phoneNumber, '+971501234567');
      });
    },
  );

  test('does not use cache fallback for add operations', () async {
    final remote = _Remote(const [])..addError = const NetworkException();
    final repository = BeneficiaryRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: _Local(const []),
    );

    final result = await repository.addBeneficiary(
      const Beneficiary(id: '', name: 'Sarah', phoneNumber: '+971501234567'),
    );

    expect(result, isA<Left<Failure, Beneficiary>>());
    expect(remote.addCalled, isTrue);
  });

  test('does not use cache fallback for remove operations', () async {
    final remote = _Remote(const [])..removeError = const NetworkException();
    final repository = BeneficiaryRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: _Local(const []),
    );

    final result = await repository.removeBeneficiary('beneficiary-1');

    expect(result, isA<Left<Failure, void>>());
    expect(remote.removeCalled, isTrue);
  });
}
