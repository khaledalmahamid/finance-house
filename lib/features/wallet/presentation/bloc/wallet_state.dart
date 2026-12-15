import 'package:equatable/equatable.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';

enum WalletLoadStatus { initial, loading, success, failure }

/// Stores wallet data, history, and operation statuses.
class WalletState extends Equatable {
  static const _unset = Object();

  final WalletLoadStatus walletStatus;
  final WalletLoadStatus transactionHistoryStatus;
  final WalletBalance? walletBalance;
  final MonthlyLimit? monthlyLimit;
  final List<Transaction> transactions;
  final int transactionHistoryCurrentPage;
  final bool transactionHistoryHasMore;
  final bool isLoadingMoreTransactions;
  final Failure? walletFailure;
  final Failure? transactionHistoryFailure;
  final Failure? transactionHistoryPaginationFailure;
  final bool walletDataFromCache;
  final bool transactionHistoryFromCache;

  const WalletState({
    this.walletStatus = WalletLoadStatus.initial,
    this.transactionHistoryStatus = WalletLoadStatus.initial,
    this.walletBalance,
    this.monthlyLimit,
    this.transactions = const [],
    this.transactionHistoryCurrentPage = 0,
    this.transactionHistoryHasMore = true,
    this.isLoadingMoreTransactions = false,
    this.walletFailure,
    this.transactionHistoryFailure,
    this.transactionHistoryPaginationFailure,
    this.walletDataFromCache = false,
    this.transactionHistoryFromCache = false,
  });

  bool get hasWalletData => walletBalance != null && monthlyLimit != null;

  bool get isLoadingWallet =>
      !hasWalletData &&
      (walletStatus == WalletLoadStatus.initial ||
          walletStatus == WalletLoadStatus.loading);

  bool get isRefreshingWallet =>
      walletStatus == WalletLoadStatus.loading && hasWalletData;

  bool get isLoadingTransactionHistory =>
      transactions.isEmpty &&
      !isLoadingMoreTransactions &&
      (transactionHistoryStatus == WalletLoadStatus.initial ||
          transactionHistoryStatus == WalletLoadStatus.loading);

  bool get canLoadMoreTransactions =>
      transactionHistoryStatus == WalletLoadStatus.success &&
      transactionHistoryHasMore &&
      !isLoadingMoreTransactions;

  ContentPhase get walletContentPhase {
    if (isLoadingWallet) return ContentPhase.loading;
    if (!hasWalletData && walletStatus == WalletLoadStatus.failure) {
      return ContentPhase.error;
    }
    if (!hasWalletData) return ContentPhase.empty;
    return ContentPhase.ready;
  }

  ContentPhase get transactionHistoryContentPhase {
    if (isLoadingTransactionHistory) return ContentPhase.loading;
    if (transactions.isEmpty &&
        transactionHistoryStatus == WalletLoadStatus.failure) {
      return ContentPhase.error;
    }
    if (transactions.isEmpty) return ContentPhase.empty;
    return ContentPhase.ready;
  }

  WalletState copyWith({
    WalletLoadStatus? walletStatus,
    WalletLoadStatus? transactionHistoryStatus,
    WalletBalance? walletBalance,
    MonthlyLimit? monthlyLimit,
    List<Transaction>? transactions,
    int? transactionHistoryCurrentPage,
    bool? transactionHistoryHasMore,
    bool? isLoadingMoreTransactions,
    Object? walletFailure = _unset,
    Object? transactionHistoryFailure = _unset,
    Object? transactionHistoryPaginationFailure = _unset,
    bool? walletDataFromCache,
    bool? transactionHistoryFromCache,
  }) {
    return WalletState(
      walletStatus: walletStatus ?? this.walletStatus,
      transactionHistoryStatus:
          transactionHistoryStatus ?? this.transactionHistoryStatus,
      walletBalance: walletBalance ?? this.walletBalance,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      transactions: transactions ?? this.transactions,
      transactionHistoryCurrentPage:
          transactionHistoryCurrentPage ?? this.transactionHistoryCurrentPage,
      transactionHistoryHasMore:
          transactionHistoryHasMore ?? this.transactionHistoryHasMore,
      isLoadingMoreTransactions:
          isLoadingMoreTransactions ?? this.isLoadingMoreTransactions,
      walletFailure: identical(walletFailure, _unset)
          ? this.walletFailure
          : walletFailure as Failure?,
      transactionHistoryFailure: identical(transactionHistoryFailure, _unset)
          ? this.transactionHistoryFailure
          : transactionHistoryFailure as Failure?,
      transactionHistoryPaginationFailure:
          identical(transactionHistoryPaginationFailure, _unset)
          ? this.transactionHistoryPaginationFailure
          : transactionHistoryPaginationFailure as Failure?,
      walletDataFromCache: walletDataFromCache ?? this.walletDataFromCache,
      transactionHistoryFromCache:
          transactionHistoryFromCache ?? this.transactionHistoryFromCache,
    );
  }

  @override
  List<Object?> get props => [
    walletStatus,
    transactionHistoryStatus,
    walletBalance,
    monthlyLimit,
    transactions,
    transactionHistoryCurrentPage,
    transactionHistoryHasMore,
    isLoadingMoreTransactions,
    walletFailure,
    transactionHistoryFailure,
    transactionHistoryPaginationFailure,
    walletDataFromCache,
    transactionHistoryFromCache,
  ];
}

/// Provides the initial wallet state.
class WalletInitial extends WalletState {
  const WalletInitial();
}
