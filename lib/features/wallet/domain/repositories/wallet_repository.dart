import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';

/// Defines the domain operations for wallet data.
abstract class WalletRepository {
  Future<Either<Failure, WalletBalance>> getWalletBalance();

  Future<Either<Failure, MonthlyLimit>> getMonthlyLimits();

  Future<Either<Failure, PaginatedResult<Transaction>>> getTransactionHistory({
    required int page,
    required int limit,
  });
}
