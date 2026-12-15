import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';

/// Defines the domain operations for top-ups.
abstract class TopUpRepository {
  Future<Either<Failure, List<TopUpOption>>> getTopUpOptions();

  Future<Either<Failure, TransactionResult>> performTopUp({
    required String beneficiaryId,
    required int amountFils,
    required String optionId,
  });
}
