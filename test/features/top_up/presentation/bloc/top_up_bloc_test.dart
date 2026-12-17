import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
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
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements TopUpRepository {
  Either<Failure, List<TopUpOption>> optionsResult = const Right([]);
  Either<Failure, TransactionResult> topUpResult = const Left(
    ValidationFailure('not configured'),
  );
  int topUpCalls = 0;
  int? lastAmountFils;
  String? lastOptionId;
  Completer<Either<Failure, TransactionResult>>? topUpCompleter;

  @override
  Future<Either<Failure, List<TopUpOption>>> getTopUpOptions() async {
    return optionsResult;
  }

  @override
  Future<Either<Failure, TransactionResult>> performTopUp({
    required String beneficiaryId,
    required int amountFils,
    String? optionId,
  }) async {
    topUpCalls++;
    lastAmountFils = amountFils;
    lastOptionId = optionId;
    return topUpCompleter?.future ?? topUpResult;
  }
}

class _WalletRepository implements WalletRepository {
  WalletBalance balance = const WalletBalance(
    balanceFils: 250000,
    currency: 'AED',
    isVerified: true,
    monthlyUsageFils: 5000,
    monthlyLimitFils: 300000,
  );
  MonthlyLimit limits = const MonthlyLimit(
    totalLimitFils: 300000,
    usedFils: 5000,
    perBeneficiaryLimitFils: 100000,
    currency: 'AED',
  );

  @override
  Future<Either<Failure, WalletBalance>> getWalletBalance() async {
    return Right(balance);
  }

  @override
  Future<Either<Failure, MonthlyLimit>> getMonthlyLimits() async {
    return Right(limits);
  }

  @override
  Future<Either<Failure, PaginatedResult<Transaction>>> getTransactionHistory({
    required int page,
    required int limit,
  }) async {
    return const Right(
      PaginatedResult(items: [], currentPage: 1, hasMore: false),
    );
  }
}

class _ConnectivityService extends ConnectivityService {
  final bool online;

  _ConnectivityService(this.online) : super(Connectivity());

  @override
  Future<bool> get isOnline async => online;
}

class _BeneficiaryRepository implements BeneficiaryRepository {
  List<Beneficiary> beneficiaries = const [beneficiary];

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() async {
    return Right(beneficiaries);
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(
    Beneficiary beneficiary,
  ) async {
    return Right(beneficiary);
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) async {
    return const Right(null);
  }
}

TopUpBloc _createBloc(
  _Repository repository, {
  bool online = true,
  _WalletRepository? walletRepository,
  _BeneficiaryRepository? beneficiaryRepository,
}) {
  final walletData = walletRepository ?? _WalletRepository();
  final beneficiaryData = beneficiaryRepository ?? _BeneficiaryRepository();
  return TopUpBloc(
    getTopUpOptions: GetTopUpOptions(repository),
    performTopUp: PerformTopUp(repository),
    connectivityService: _ConnectivityService(online),
    getWalletBalance: GetWalletBalance(walletData),
    getMonthlyLimits: GetMonthlyLimits(walletData),
    getBeneficiaries: GetBeneficiaries(beneficiaryData),
  );
}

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

  test(
    'custom amount clears the predefined option and submits without an id',
    () async {
      final repository = _Repository()
        ..topUpResult = Right(
          TransactionResult(
            transactionId: 'FH-custom',
            status: TopUpResultStatus.successful,
            message: 'Done',
            beneficiaryName: 'Sarah',
            beneficiaryPhoneNumber: '+971501234567',
            amountFils: 1200,
            feeFils: 300,
            totalFils: 1500,
            createdAt: DateTime.utc(2026, 1, 1),
          ),
        );
      final bloc = _createBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SelectBeneficiaryEvent(beneficiary));
      bloc.add(const SelectTopUpAmountEvent(option));
      await bloc.stream.firstWhere((state) => state.selectedOption == option);
      bloc.add(const EnterCustomAmountEvent('12'));
      final custom = await bloc.stream.firstWhere(
        (state) => state.amountFils == 1200,
      );
      expect(custom.selectedOption, isNull);
      expect(custom.canSubmit, isTrue);

      bloc.add(const SubmitTopUpEvent());
      await bloc.stream.firstWhere(
        (state) => state.submissionStatus == TopUpSubmissionStatus.success,
      );
      expect(repository.lastAmountFils, 1200);
      expect(repository.lastOptionId, isNull);
    },
  );

  test('prevents top-up submission while offline', () async {
    final repository = _Repository();
    final bloc = _createBloc(repository, online: false);
    addTearDown(bloc.close);

    bloc.add(const SelectBeneficiaryEvent(beneficiary));
    bloc.add(const SelectTopUpAmountEvent(option));
    await bloc.stream.firstWhere((state) => state.selectedOption == option);
    bloc.add(const SubmitTopUpEvent());

    final failed = await bloc.stream.firstWhere(
      (state) => state.submissionStatus == TopUpSubmissionStatus.failure,
    );
    expect(failed.failure, isA<NetworkFailure>());
    expect(repository.topUpCalls, 0);
  });

  test('rejects cached wallet data before financial mutation', () async {
    final repository = _Repository();
    final walletRepository = _WalletRepository()
      ..balance = const WalletBalance(
        balanceFils: 250000,
        currency: 'AED',
        isVerified: true,
        monthlyUsageFils: 5000,
        monthlyLimitFils: 300000,
        isFromCache: true,
      );
    final bloc = _createBloc(repository, walletRepository: walletRepository);
    addTearDown(bloc.close);

    bloc.add(const SelectBeneficiaryEvent(beneficiary));
    bloc.add(const SelectTopUpAmountEvent(option));
    await bloc.stream.firstWhere((state) => state.selectedOption == option);
    bloc.add(const SubmitTopUpEvent());

    final failed = await bloc.stream.firstWhere(
      (state) => state.submissionStatus == TopUpSubmissionStatus.failure,
    );
    expect(failed.failure, isA<NetworkFailure>());
    expect(repository.topUpCalls, 0);
  });

  test('rejects an amount outside the current financial limits', () async {
    final repository = _Repository();
    const nearLimitBeneficiary = Beneficiary(
      id: 'beneficiary-1',
      name: 'Sarah',
      phoneNumber: '+971501234567',
      monthlyUsageFils: 99000,
    );
    final beneficiaryRepository = _BeneficiaryRepository()
      ..beneficiaries = const [nearLimitBeneficiary];
    final guardedBloc = _createBloc(
      repository,
      beneficiaryRepository: beneficiaryRepository,
    );
    addTearDown(guardedBloc.close);

    guardedBloc.add(const SelectBeneficiaryEvent(nearLimitBeneficiary));
    guardedBloc.add(const SelectTopUpAmountEvent(option));
    await guardedBloc.stream.firstWhere(
      (state) => state.selectedOption == option,
    );
    guardedBloc.add(const SubmitTopUpEvent());

    final failed = await guardedBloc.stream.firstWhere(
      (state) => state.submissionStatus == TopUpSubmissionStatus.failure,
    );
    expect(failed.failure, isA<ValidationFailure>());
    expect(repository.topUpCalls, 0);
  });
}
