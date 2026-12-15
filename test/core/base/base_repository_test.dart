import 'package:dartz/dartz.dart';
import 'package:finance_house/core/base/base_repository.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestRepository extends BaseRepository {
  const _TestRepository();
}

void main() {
  const repository = _TestRepository();

  void expectFailure(
    Either<Failure, dynamic> result,
    Type type,
    String message,
  ) {
    result.fold((failure) {
      expect(failure, isA<Failure>());
      expect(failure.runtimeType, type);
      expect(failure.message, message);
    }, (_) => fail('Expected a failure result.'));
  }

  test('execute returns Right for successful results', () async {
    final result = await repository.execute(() async => 42);

    expect(result, const Right<Failure, int>(42));
  });

  test('execute maps server exceptions to Left', () async {
    final result = await repository.execute<int>(() async {
      throw const ServerException('server failed');
    });

    expectFailure(result, ServerFailure, 'server failed');
  });

  test('network errors use the cache callback', () async {
    var cacheCalled = false;
    final result = await repository.execute(
      () async => throw const NetworkException('offline'),
      onCache: () async {
        cacheCalled = true;
        return 7;
      },
    );

    expect(result, const Right<Failure, int>(7));
    expect(cacheCalled, isTrue);
  });

  test('timeout errors use the cache callback', () async {
    final result = await repository.execute(
      () async => throw const TimeoutException('slow'),
      onCache: () async => 8,
    );

    expect(result, const Right<Failure, int>(8));
  });

  test('unavailable cache returns CacheFailure', () async {
    final result = await repository.execute(
      () async => throw const NetworkException(),
      onCache: () async => throw const CacheException('missing'),
    );

    expectFailure(result, CacheFailure, 'missing');
  });

  test('network errors remain NetworkFailure without cache', () async {
    final result = await repository.execute<int>(
      () async => throw const NetworkException('offline'),
    );

    expectFailure(result, NetworkFailure, 'offline');
  });

  test('cache write failures preserve the remote result', () async {
    await repository.cacheSafely(() async {
      throw const CacheException('write failed');
    });

    final result = await repository.execute(() async => 9);

    expect(result, const Right<Failure, int>(9));
  });

  test('server errors never trigger cache fallback', () async {
    var cacheCalled = false;
    final result = await repository.execute<int>(
      () async => throw const ServerException('server failed'),
      onCache: () async {
        cacheCalled = true;
        return 1;
      },
    );

    expectFailure(result, ServerFailure, 'server failed');
    expect(cacheCalled, isFalse);
  });

  test(
    'certificate and cancellation errors never trigger cache fallback',
    () async {
      for (final exception in [
        const CertificateException(),
        const RequestCancelledException(),
      ]) {
        var cacheCalled = false;
        final result = await repository.execute<int>(
          () async => throw exception,
          onCache: () async {
            cacheCalled = true;
            return 1;
          },
        );

        expect(result, isA<Left<Failure, int>>());
        expect(cacheCalled, isFalse);
      }
    },
  );
}
