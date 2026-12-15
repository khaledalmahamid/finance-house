import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/add_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/remove_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements BeneficiaryRepository {
  Either<Failure, List<Beneficiary>> getResult = const Right([]);
  Either<Failure, Beneficiary> addResult = const Left(
    ValidationFailure('not configured'),
  );
  Either<Failure, void> removeResult = const Right(null);
  int addCalls = 0;
  int removeCalls = 0;
  Completer<Either<Failure, Beneficiary>>? addCompleter;

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() async {
    return getResult;
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(
    Beneficiary beneficiary,
  ) async {
    addCalls++;
    if (addCompleter != null) {
      return addCompleter!.future;
    }
    return addResult;
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) async {
    removeCalls++;
    return removeResult;
  }
}

BeneficiariesBloc _createBloc(_Repository repository) {
  return BeneficiariesBloc(
    getBeneficiaries: GetBeneficiaries(repository),
    addBeneficiary: AddBeneficiary(repository),
    removeBeneficiary: RemoveBeneficiary(repository),
  );
}

const sarah = Beneficiary(id: '1', name: 'Sarah', phoneNumber: '+971501234567');

void main() {
  test('loads beneficiaries and exposes cached data', () async {
    final repository = _Repository()
      ..getResult = const Right([
        Beneficiary(
          id: '1',
          name: 'Sarah',
          phoneNumber: '+971501234567',
          isFromCache: true,
        ),
      ]);
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadBeneficiariesEvent());
    final state = await bloc.stream.firstWhere(
      (state) => state.loadStatus == BeneficiariesLoadStatus.success,
    );

    expect(state.beneficiaries, hasLength(1));
    expect(state.dataFromCache, isTrue);
  });

  test('preserves beneficiaries when refresh fails', () async {
    final repository = _Repository()..getResult = const Right([sarah]);
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadBeneficiariesEvent());
    await bloc.stream.firstWhere(
      (state) => state.loadStatus == BeneficiariesLoadStatus.success,
    );
    repository.getResult = const Left(ServerFailure('server failed'));

    bloc.add(const RefreshBeneficiariesEvent());
    final state = await bloc.stream.firstWhere(
      (state) => state.loadStatus == BeneficiariesLoadStatus.failure,
    );

    expect(state.beneficiaries, const [sarah]);
    expect(state.loadFailure, isA<ServerFailure>());
  });

  test('updates the list after successful add and remove', () async {
    final added = const Beneficiary(
      id: '2',
      name: 'Mum',
      phoneNumber: '+971551234567',
    );
    final repository = _Repository()
      ..getResult = const Right([])
      ..addResult = Right(added);
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadBeneficiariesEvent());
    await bloc.stream.firstWhere(
      (value) => value.loadStatus == BeneficiariesLoadStatus.success,
    );
    bloc.add(AddBeneficiaryEvent(added));
    var state = await bloc.stream.firstWhere(
      (state) => state.mutationStatus == BeneficiariesMutationStatus.success,
    );
    expect(state.beneficiaries, [added]);
    expect(state.mutationSuccessMessage, contains('added'));

    bloc.add(const RemoveBeneficiaryEvent('2'));
    state = await bloc.stream.firstWhere(
      (state) =>
          state.mutationStatus == BeneficiariesMutationStatus.success &&
          state.beneficiaries.isEmpty,
    );
    expect(state.mutationSuccessMessage, contains('removed'));
  });

  test('places a newly added beneficiary first for the Home preview', () async {
    const existing = Beneficiary(
      id: '1',
      name: 'Existing',
      phoneNumber: '+971501234567',
    );
    const added = Beneficiary(
      id: '2',
      name: 'New person',
      phoneNumber: '+971551234567',
    );
    final repository = _Repository()
      ..getResult = const Right([existing])
      ..addResult = const Right(added);
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadBeneficiariesEvent());
    await bloc.stream.firstWhere(
      (value) => value.loadStatus == BeneficiariesLoadStatus.success,
    );
    bloc.add(AddBeneficiaryEvent(added));
    final state = await bloc.stream.firstWhere(
      (value) => value.mutationStatus == BeneficiariesMutationStatus.success,
    );

    expect(state.beneficiaries, const [added, existing]);
  });

  test('preserves the list after mutation failure', () async {
    final repository = _Repository()
      ..getResult = const Right([])
      ..addResult = const Left(ServerFailure('add failed'));
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddBeneficiaryEvent(sarah));
    final state = await bloc.stream.firstWhere(
      (state) => state.mutationStatus == BeneficiariesMutationStatus.failure,
    );

    expect(state.beneficiaries, isEmpty);
    expect(state.mutationFailure, isA<ServerFailure>());
  });

  test('ignores duplicate mutation submissions while one is pending', () async {
    final repository = _Repository()..getResult = const Right([]);
    final completer = Completer<Either<Failure, Beneficiary>>();
    repository.addCompleter = completer;
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const AddBeneficiaryEvent(sarah));
    await bloc.stream.firstWhere(
      (state) => state.mutationStatus == BeneficiariesMutationStatus.loading,
    );
    bloc.add(const AddBeneficiaryEvent(sarah));
    await Future<void>.delayed(Duration.zero);

    expect(repository.addCalls, 1);
    completer.complete(const Right(sarah));
    await bloc.stream.firstWhere(
      (state) => state.mutationStatus == BeneficiariesMutationStatus.success,
    );
  });
}
