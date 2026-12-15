import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/domain/repositories/top_up_repository.dart';

/// Performs a top-up through the repository.
class PerformTopUp extends BaseUseCase<TransactionResult, PerformTopUpParams> {
  final TopUpRepository repository;

  const PerformTopUp(this.repository);

  @override
  Future<Either<Failure, TransactionResult>> call(PerformTopUpParams params) {
    return repository.performTopUp(
      beneficiaryId: params.beneficiaryId,
      amountFils: params.amountFils,
      optionId: params.optionId,
    );
  }
}

/// Holds the inputs required for a top-up.
class PerformTopUpParams extends Equatable {
  final String beneficiaryId;
  final int amountFils;
  final String optionId;

  const PerformTopUpParams({
    required this.beneficiaryId,
    required this.amountFils,
    required this.optionId,
  });

  @override
  List<Object?> get props => [beneficiaryId, amountFils, optionId];
}
