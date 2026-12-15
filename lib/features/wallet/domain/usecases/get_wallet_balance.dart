import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';

/// Retrieves the current wallet balance.
class GetWalletBalance extends BaseUseCase<WalletBalance, NoParams> {
  final WalletRepository repository;

  const GetWalletBalance(this.repository);

  @override
  Future<Either<Failure, WalletBalance>> call(NoParams params) {
    return repository.getWalletBalance();
  }
}
