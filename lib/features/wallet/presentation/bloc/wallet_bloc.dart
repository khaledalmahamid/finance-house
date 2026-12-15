import 'package:bloc/bloc.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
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
    if (state.transactionHistoryStatus == WalletLoadStatus.loading) {
      return;
    }
    final requestId = ++_transactionRequestId;
    emit(
      state.copyWith(
        transactionHistoryStatus: WalletLoadStatus.loading,
        transactionHistoryFailure: null,
      ),
    );

    final result = await getTransactionHistory(const NoParams());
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
            transactions: transactions,
            transactionHistoryFromCache: transactions.any(
              (transaction) => transaction.isFromCache,
            ),
            transactionHistoryFailure: null,
          ),
        );
      },
    );
  }
}
