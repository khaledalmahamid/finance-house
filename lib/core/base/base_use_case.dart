import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:finance_house/core/error/failures.dart';

/// Defines the common contract for application use cases.
abstract class BaseUseCase<T, Params> {
  const BaseUseCase();

  Future<Either<Failure, T>> call(Params params);
}

/// Represents a use case call without input parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
