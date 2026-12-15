import 'package:equatable/equatable.dart';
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
  final Failure? walletFailure;
  final Failure? transactionHistoryFailure;
  final bool walletDataFromCache;
  final bool transactionHistoryFromCache;

  const WalletState({
    this.walletStatus = WalletLoadStatus.initial,
    this.transactionHistoryStatus = WalletLoadStatus.initial,
    this.walletBalance,
    this.monthlyLimit,
    this.transactions = const [],
    this.walletFailure,
    this.transactionHistoryFailure,
    this.walletDataFromCache = false,
    this.transactionHistoryFromCache = false,
  });

  WalletState copyWith({
    WalletLoadStatus? walletStatus,
    WalletLoadStatus? transactionHistoryStatus,
    WalletBalance? walletBalance,
    MonthlyLimit? monthlyLimit,
    List<Transaction>? transactions,
    Object? walletFailure = _unset,
    Object? transactionHistoryFailure = _unset,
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
      walletFailure: identical(walletFailure, _unset)
          ? this.walletFailure
          : walletFailure as Failure?,
      transactionHistoryFailure: identical(transactionHistoryFailure, _unset)
          ? this.transactionHistoryFailure
          : transactionHistoryFailure as Failure?,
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
    walletFailure,
    transactionHistoryFailure,
    walletDataFromCache,
    transactionHistoryFromCache,
  ];
}

/// Provides the initial wallet state.
class WalletInitial extends WalletState {
  const WalletInitial();
}
