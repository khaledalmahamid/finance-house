import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/error/failures.dart';

/// Provides shared result and failure handling for repositories.
abstract class BaseRepository {
  const BaseRepository();

  Future<Either<Failure, T>> execute<T>(
    Future<T> Function() callback, {
    Future<T> Function()? onCache,
  }) async {
    try {
      return Right(await callback());
    } on NetworkException catch (error) {
      return _executeCache(onCache, NetworkFailure(error.message));
    } on TimeoutException catch (error) {
      return _executeCache(onCache, TimeoutFailure(error.message));
    } catch (error) {
      return Left(_mapFailure(error));
    }
  }

  Future<void> cacheSafely(Future<void> Function() callback) async {
    try {
      await callback();
    } catch (_) {
      // A successful remote result remains valid when caching is unavailable.
    }
  }

  Future<Either<Failure, T>> _executeCache<T>(
    Future<T> Function()? onCache,
    Failure fallbackFailure,
  ) async {
    if (onCache == null) {
      return Left(fallbackFailure);
    }

    try {
      return Right(await onCache());
    } catch (error) {
      return Left(
        error is CacheException
            ? CacheFailure(error.message)
            : CacheFailure(error.toString()),
      );
    }
  }

  Failure _mapFailure(Object error) {
    if (error is ServerException) {
      return ServerFailure(error.message);
    }
    if (error is NetworkException) {
      return NetworkFailure(error.message);
    }
    if (error is TimeoutException) {
      return TimeoutFailure(error.message);
    }
    if (error is CacheException) {
      return CacheFailure(error.message);
    }
    if (error is CertificateException) {
      return ServerFailure(error.message);
    }
    if (error is RequestCancelledException) {
      return ServerFailure(error.message);
    }
    return ServerFailure(error.toString());
  }
}
