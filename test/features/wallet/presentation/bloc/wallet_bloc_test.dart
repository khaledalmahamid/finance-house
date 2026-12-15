import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_transaction_history.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements WalletRepository {
  final balanceRequests = <Completer<Either<Failure, WalletBalance>>>[];
  final historyRequests = <int>[];
  final Map<int, Either<Failure, PaginatedResult<Transaction>>>
  historyResponses;

  _Repository({this.historyResponses = const {}});

  @override
  Future<Either<Failure, WalletBalance>> getWalletBalance() {
    final request = Completer<Either<Failure, WalletBalance>>();
    balanceRequests.add(request);
    return request.future;
  }

  @override
  Future<Either<Failure, MonthlyLimit>> getMonthlyLimits() async {
    return const Right(
      MonthlyLimit(
        totalLimitFils: 300000,
        usedFils: 5000,
        perBeneficiaryLimitFils: 100000,
        currency: 'AED',
      ),
    );
  }

  @override
  Future<Either<Failure, PaginatedResult<Transaction>>> getTransactionHistory({
    required int page,
    required int limit,
  }) async {
    historyRequests.add(page);
    return historyResponses[page] ??
        const Right(
          PaginatedResult<Transaction>(
            items: [],
            currentPage: 1,
            hasMore: false,
          ),
        );
  }
}

WalletBloc _createBloc(_Repository repository) => WalletBloc(
  getWalletBalance: GetWalletBalance(repository),
  getMonthlyLimits: GetMonthlyLimits(repository),
  getTransactionHistory: GetTransactionHistory(repository),
);

WalletBalance _balance(int fils) => WalletBalance(
  balanceFils: fils,
  currency: 'AED',
  isVerified: true,
  monthlyUsageFils: 5000,
  monthlyLimitFils: 300000,
);

void main() {
  test(
    'ignores duplicate refreshes while a wallet request is running',
    () async {
      final repository = _Repository();
      final bloc = _createBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const LoadWalletEvent());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RefreshWalletEvent());
      await Future<void>.delayed(Duration.zero);
      expect(repository.balanceRequests, hasLength(1));

      repository.balanceRequests[0].complete(Right(_balance(200000)));
      final fresh = await bloc.stream.firstWhere(
        (state) =>
            state.walletStatus == WalletLoadStatus.success &&
            state.walletBalance?.balanceFils == 200000,
      );
      expect(fresh.walletBalance?.balanceFils, 200000);
    },
  );

  test(
    'loads pages, merges duplicate ids, and stops concurrent requests',
    () async {
      final first = _transaction('first', DateTime.utc(2024, 9, 18));
      final second = _transaction('second', DateTime.utc(2024, 9, 17));
      final repository = _Repository(
        historyResponses: {
          1: Right(
            PaginatedResult<Transaction>(
              items: [first],
              currentPage: 1,
              hasMore: true,
            ),
          ),
          2: Right(
            PaginatedResult<Transaction>(
              items: [second, first],
              currentPage: 2,
              hasMore: false,
            ),
          ),
        },
      );
      final bloc = _createBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const LoadTransactionHistoryEvent());
      await bloc.stream.firstWhere(
        (state) => state.transactionHistoryStatus == WalletLoadStatus.success,
      );
      bloc.add(const LoadMoreTransactionHistoryEvent());
      bloc.add(const LoadMoreTransactionHistoryEvent());
      final completed = await bloc.stream.firstWhere(
        (state) => state.transactionHistoryCurrentPage == 2,
      );

      expect(repository.historyRequests, [1, 2]);
      expect(completed.transactions.map((item) => item.id), [
        'first',
        'second',
      ]);
      expect(completed.transactionHistoryHasMore, isFalse);
      expect(completed.isLoadingMoreTransactions, isFalse);
    },
  );

  test('keeps existing transactions when loading another page fails', () async {
    final first = _transaction('first', DateTime.utc(2024, 9, 18));
    final repository = _Repository(
      historyResponses: {
        1: Right(
          PaginatedResult<Transaction>(
            items: [first],
            currentPage: 1,
            hasMore: true,
          ),
        ),
        2: Left(ServerFailure('Page unavailable')),
      },
    );
    final bloc = _createBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const LoadTransactionHistoryEvent());
    await bloc.stream.firstWhere(
      (state) => state.transactionHistoryStatus == WalletLoadStatus.success,
    );
    bloc.add(const LoadMoreTransactionHistoryEvent());
    final failed = await bloc.stream.firstWhere(
      (state) => state.transactionHistoryPaginationFailure != null,
    );

    expect(failed.transactions.single.id, first.id);
    expect(failed.transactionHistoryStatus, WalletLoadStatus.success);
    expect(failed.isLoadingMoreTransactions, isFalse);
  });
}

Transaction _transaction(String id, DateTime createdAt) => Transaction(
  id: id,
  beneficiaryName: 'Sarah Ahmed',
  beneficiaryPhoneNumber: '+971501234567',
  amountFils: 5000,
  feeFils: 300,
  totalFils: 5300,
  createdAt: createdAt,
  status: TransactionStatus.successful,
);
