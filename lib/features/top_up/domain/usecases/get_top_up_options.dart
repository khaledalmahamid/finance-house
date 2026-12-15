import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/repositories/top_up_repository.dart';

/// Retrieves the available top-up options.
class GetTopUpOptions extends BaseUseCase<List<TopUpOption>, NoParams> {
  final TopUpRepository repository;

  const GetTopUpOptions(this.repository);

  @override
  Future<Either<Failure, List<TopUpOption>>> call(NoParams params) {
    return repository.getTopUpOptions();
  }
}
