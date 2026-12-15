import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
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
  Future<Either<Failure, List<Transaction>>> getTransactionHistory() async {
    return const Right([]);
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
}
