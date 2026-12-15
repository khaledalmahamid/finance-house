import 'dart:io';

import 'package:dio/dio.dart';
import 'package:finance_house/core/base/base_remote_data_source.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

class _TestRemoteDataSource extends BaseRemoteDataSource {
  const _TestRemoteDataSource(super.apiClient);
}

void main() {
  test('execute returns the callback result', () async {
    final source = _source();

    final result = await source.execute(() async => 42);

    expect(result, 42);
  });

  test('execute preserves a valid empty callback result', () async {
    final source = _source();

    final result = await source.execute<int?>(() async => null);

    expect(result, isNull);
  });

  test('execute maps format and type errors', () async {
    final source = _source();

    expect(
      () => source.execute<Object>(() async {
        throw const FormatException('Malformed response');
      }),
      throwsA(isA<ServerException>()),
    );
    expect(
      () => source.execute<Object>(() async {
        throw TypeError();
      }),
      throwsA(isA<ServerException>()),
    );
  });

  test('execute maps timeout and connection errors', () async {
    final source = _source();

    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/timeout'),
          type: DioExceptionType.connectionTimeout,
        );
      }),
      throwsA(isA<TimeoutException>()),
    );
    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/connection'),
          type: DioExceptionType.connectionError,
        );
      }),
      throwsA(isA<NetworkException>()),
    );
  });

  test('execute keeps certificate and cancellation errors separate', () async {
    final source = _source();

    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/certificate'),
          type: DioExceptionType.badCertificate,
        );
      }),
      throwsA(isA<CertificateException>()),
    );
    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/cancelled'),
          type: DioExceptionType.cancel,
        );
      }),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('unknown non-network errors are server errors', () async {
    final source = _source();

    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/unknown'),
          type: DioExceptionType.unknown,
          error: StateError('unexpected'),
        );
      }),
      throwsA(isA<ServerException>()),
    );
  });

  test('unknown socket errors remain network errors', () async {
    final source = _source();

    expect(
      () => source.execute<Object>(() async {
        throw DioException(
          requestOptions: RequestOptions(path: '/socket'),
          type: DioExceptionType.unknown,
          error: const SocketException('offline'),
        );
      }),
      throwsA(isA<NetworkException>()),
    );
  });
}

_TestRemoteDataSource _source() {
  final dio = Dio();
  DioAdapter(dio: dio);
  return _TestRemoteDataSource(ApiClient(dio));
}
