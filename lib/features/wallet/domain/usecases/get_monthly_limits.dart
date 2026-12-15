import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';

/// Retrieves the wallet monthly limits.
class GetMonthlyLimits extends BaseUseCase<MonthlyLimit, NoParams> {
  final WalletRepository repository;

  const GetMonthlyLimits(this.repository);

  @override
  Future<Either<Failure, MonthlyLimit>> call(NoParams params) {
    return repository.getMonthlyLimits();
  }
}
