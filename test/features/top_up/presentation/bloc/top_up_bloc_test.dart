import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:finance_house/features/top_up/domain/usecases/get_top_up_options.dart';
import 'package:finance_house/features/top_up/domain/usecases/perform_top_up.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements TopUpRepository {
  Either<Failure, List<TopUpOption>> optionsResult = const Right([]);
  Either<Failure, TransactionResult> topUpResult = const Left(
    ValidationFailure('not configured'),
  );
  int topUpCalls = 0;
  Completer<Either<Failure, TransactionResult>>? topUpCompleter;

  @override
  Future<Either<Failure, List<TopUpOption>>> getTopUpOptions() async {
    return optionsResult;
  }

  @override
  Future<Either<Failure, TransactionResult>> performTopUp({
    required String beneficiaryId,
    required int amountFils,
    required String optionId,
  }) async {
    topUpCalls++;
    return topUpCompleter?.future ?? topUpResult;
  }
}

TopUpBloc _createBloc(_Repository repository) => TopUpBloc(
  getTopUpOptions: GetTopUpOptions(repository),
  performTopUp: PerformTopUp(repository),
);

const beneficiary = Beneficiary(
  id: 'beneficiary-1',
  name: 'Sarah',
  phoneNumber: '+971501234567',
);
const option = TopUpOption(
  id: 'top-up-5000',
  label: 'AED 50',
  amountFils: 5000,
);

void main() {
  test('loads options and preserves selected beneficiary and amount', () async {
    final repository = _Repository()..optionsResult = const Right([option]);
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadTopUpOptionsEvent());
    final loaded = await bloc.stream.firstWhere(
      (state) => state.optionsStatus == TopUpLoadStatus.success,
    );
    expect(loaded.options, const [option]);

    bloc.add(const SelectBeneficiaryEvent(beneficiary));
    bloc.add(const SelectTopUpAmountEvent(option));
    final selected = await bloc.stream.firstWhere(
      (state) => state.selectedOption == option,
    );
    expect(selected.selectedBeneficiary, beneficiary);
  });

  test('prevents duplicate submissions and exposes success', () async {
    final repository = _Repository();
    repository.topUpCompleter = Completer<Either<Failure, TransactionResult>>();
    repository.topUpResult = Right(
      TransactionResult(
        transactionId: 'FH-1',
        status: TopUpResultStatus.successful,
        message: 'Done',
        beneficiaryName: 'Sarah',
        beneficiaryPhoneNumber: '+971501234567',
        amountFils: 5000,
        feeFils: 300,
        totalFils: 5300,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const SelectBeneficiaryEvent(beneficiary));
    bloc.add(const SelectTopUpAmountEvent(option));
    await bloc.stream.firstWhere((state) => state.selectedOption == option);
    bloc.add(const SubmitTopUpEvent());
    await bloc.stream.firstWhere(
      (state) => state.submissionStatus == TopUpSubmissionStatus.processing,
    );
    bloc.add(const SubmitTopUpEvent());
    await Future<void>.delayed(Duration.zero);
    expect(repository.topUpCalls, 1);

    repository.topUpCompleter!.complete(repository.topUpResult);
    final completed = await bloc.stream.firstWhere(
      (state) => state.submissionStatus == TopUpSubmissionStatus.success,
    );
    expect(completed.result?.totalAmountFils, 5300);
  });
}
