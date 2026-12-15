import 'package:bloc/bloc.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_transaction_history.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';

/// Coordinates wallet and transaction-history state.
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletBalance getWalletBalance;
  final GetMonthlyLimits getMonthlyLimits;
  final GetTransactionHistory getTransactionHistory;
  int _walletRequestId = 0;
  int _transactionRequestId = 0;

  WalletBloc({
    required this.getWalletBalance,
    required this.getMonthlyLimits,
    required this.getTransactionHistory,
  }) : super(const WalletInitial()) {
    on<LoadWalletEvent>((event, emit) => _loadWallet(emit));
    on<RefreshWalletEvent>((event, emit) => _loadWallet(emit));
    on<LoadTransactionHistoryEvent>(
      (event, emit) => _loadTransactionHistory(emit),
    );
    on<RefreshTransactionHistoryEvent>(
      (event, emit) => _loadTransactionHistory(emit),
    );
    on<LoadMoreTransactionHistoryEvent>(
      (event, emit) => _loadMoreTransactionHistory(emit),
    );
  }

  Future<void> _loadWallet(Emitter<WalletState> emit) async {
    if (state.walletStatus == WalletLoadStatus.loading) {
      return;
    }
    final requestId = ++_walletRequestId;
    emit(
      state.copyWith(
        walletStatus: WalletLoadStatus.loading,
        walletFailure: null,
      ),
    );

    final balanceResult = await getWalletBalance(const NoParams());
    final limitsResult = await getMonthlyLimits(const NoParams());
    WalletBalance? balance;
    MonthlyLimit? limits;
    Failure? failure;

    balanceResult.fold(
      (value) => failure ??= value,
      (value) => balance = value,
    );
    limitsResult.fold((value) => failure ??= value, (value) => limits = value);

    if (requestId != _walletRequestId) {
      return;
    }

    final updatedState = state.copyWith(
      walletBalance: balance,
      monthlyLimit: limits,
      walletDataFromCache:
          (balance?.isFromCache ?? state.walletDataFromCache) ||
          (limits?.isFromCache ?? false),
    );

    if (failure != null) {
      emit(
        updatedState.copyWith(
          walletStatus: WalletLoadStatus.failure,
          walletFailure: failure,
        ),
      );
      return;
    }

    emit(
      updatedState.copyWith(
        walletStatus: WalletLoadStatus.success,
        walletFailure: null,
      ),
    );
  }

  Future<void> _loadTransactionHistory(Emitter<WalletState> emit) async {
    if (state.transactionHistoryStatus == WalletLoadStatus.loading &&
        !state.isLoadingMoreTransactions) {
      return;
    }
    final requestId = ++_transactionRequestId;
    emit(
      state.copyWith(
        transactionHistoryStatus: WalletLoadStatus.loading,
        transactionHistoryFailure: null,
        transactionHistoryPaginationFailure: null,
        isLoadingMoreTransactions: false,
      ),
    );

    final result = await getTransactionHistory(
      const GetTransactionHistoryParams(page: 1),
    );
    if (requestId != _transactionRequestId) {
      return;
    }
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            transactionHistoryStatus: WalletLoadStatus.failure,
            transactionHistoryFailure: failure,
          ),
        );
      },
      (transactions) {
        emit(
          state.copyWith(
            transactionHistoryStatus: WalletLoadStatus.success,
            transactions: _mergeTransactions(const [], transactions.items),
            transactionHistoryCurrentPage: transactions.currentPage,
            transactionHistoryHasMore: transactions.hasMore,
            isLoadingMoreTransactions: false,
            transactionHistoryFromCache: transactions.items.any(
              (transaction) => transaction.isFromCache,
            ),
            transactionHistoryFailure: null,
            transactionHistoryPaginationFailure: null,
          ),
        );
      },
    );
  }

  Future<void> _loadMoreTransactionHistory(Emitter<WalletState> emit) async {
    if (!state.canLoadMoreTransactions) {
      return;
    }

    final requestId = ++_transactionRequestId;
    final nextPage = state.transactionHistoryCurrentPage + 1;
    emit(
      state.copyWith(
        isLoadingMoreTransactions: true,
        transactionHistoryPaginationFailure: null,
      ),
    );

    final result = await getTransactionHistory(
      GetTransactionHistoryParams(page: nextPage),
    );
    if (requestId != _transactionRequestId) {
      return;
    }

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoadingMoreTransactions: false,
          transactionHistoryPaginationFailure: failure,
        ),
      ),
      (page) {
        final transactions = _mergeTransactions(state.transactions, page.items);
        emit(
          state.copyWith(
            transactionHistoryStatus: WalletLoadStatus.success,
            transactions: transactions,
            transactionHistoryCurrentPage: page.currentPage,
            transactionHistoryHasMore: page.hasMore,
            isLoadingMoreTransactions: false,
            transactionHistoryFromCache: transactions.any(
              (transaction) => transaction.isFromCache,
            ),
            transactionHistoryPaginationFailure: null,
          ),
        );
      },
    );
  }

  List<Transaction> _mergeTransactions(
    List<Transaction> existing,
    List<Transaction> incoming,
  ) {
    final byId = <String, Transaction>{
      for (final transaction in existing) transaction.id: transaction,
    };
    for (final transaction in incoming) {
      byId[transaction.id] = transaction;
    }
    return _sortTransactions(byId.values.toList());
  }

  List<Transaction> _sortTransactions(List<Transaction> transactions) {
    return transactions
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
  }
}
