import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';

/// Retrieves wallet transaction history.
class GetTransactionHistory extends BaseUseCase<List<Transaction>, NoParams> {
  final WalletRepository repository;

  const GetTransactionHistory(this.repository);

  @override
  Future<Either<Failure, List<Transaction>>> call(NoParams params) {
    return repository.getTransactionHistory();
  }
}
