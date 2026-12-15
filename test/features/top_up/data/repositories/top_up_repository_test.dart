import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_local_datasource.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_remote_datasource.dart';
import 'package:finance_house/features/top_up/data/models/top_up_option_model.dart';
import 'package:finance_house/features/top_up/data/models/top_up_request_model.dart';
import 'package:finance_house/features/top_up/data/models/transaction_result_model.dart';
import 'package:finance_house/features/top_up/data/repositories/top_up_repository_impl.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:flutter_test/flutter_test.dart';

class _Remote implements TopUpRemoteDataSource {
  Exception? topUpError;
  bool topUpCalled = false;

  @override
  Future<List<TopUpOptionModel>> getTopUpOptions() async => const [];

  @override
  Future<TransactionResultModel> performTopUp(TopUpRequestModel request) async {
    topUpCalled = true;
    if (topUpError != null) throw topUpError!;
    return TransactionResultModel(
      transactionId: 'FH-1',
      status: TopUpResultStatus.pending,
      message: 'Pending',
      beneficiaryName: 'Sarah',
      beneficiaryPhoneNumber: '+971501234567',
      amountFils: request.amountFils,
      feeFils: 300,
      totalFils: request.amountFils + 300,
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }
}

class _Local implements TopUpLocalDataSource {
  bool resultCacheCalled = false;

  @override
  Future<List<TopUpOptionModel>> getCachedTopUpOptions() async => const [];

  @override
  Future<void> cacheTopUpOptions(List<TopUpOptionModel> options) async {}

  @override
  Future<void> cacheTransactionResult(TransactionResultModel result) async {
    resultCacheCalled = true;
  }
}

void main() {
  test('top-up mutations never fall back to cached responses', () async {
    final remote = _Remote()..topUpError = const NetworkException('offline');
    final local = _Local();
    final repository = TopUpRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );

    final result = await repository.performTopUp(
      beneficiaryId: 'beneficiary-1',
      amountFils: 5000,
      optionId: 'top-up-5000',
    );

    expect(result, isA<Left<Failure, TransactionResult>>());
    expect(remote.topUpCalled, isTrue);
    expect(local.resultCacheCalled, isFalse);
  });

  test('pending remote outcomes are preserved without retrying', () async {
    final remote = _Remote();
    final local = _Local();
    final repository = TopUpRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );

    final result = await repository.performTopUp(
      beneficiaryId: 'beneficiary-1',
      amountFils: 5000,
      optionId: 'top-up-5000',
    );

    result.fold(
      (_) => fail('Expected pending transaction result.'),
      (value) => expect(value.status, TopUpResultStatus.pending),
    );
    expect(remote.topUpCalled, isTrue);
    expect(local.resultCacheCalled, isTrue);
  });
}
