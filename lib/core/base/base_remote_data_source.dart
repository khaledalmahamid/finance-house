import 'dart:io';

import 'package:dio/dio.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/network/api_client.dart';

/// Provides shared execution handling for remote data sources.
abstract class BaseRemoteDataSource {
  final ApiClient apiClient;

  const BaseRemoteDataSource(this.apiClient);

  Future<T> execute<T>(Future<T> Function() callback) async {
    try {
      return await callback();
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw ServerException(error.message);
    } on TypeError catch (error) {
      throw ServerException(error.toString());
    }
  }

  Exception _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(error.message ?? 'The request timed out.');
      case DioExceptionType.connectionError:
        return NetworkException(
          error.message ?? 'A network connection error occurred.',
        );
      case DioExceptionType.badCertificate:
        return CertificateException(
          error.message ?? 'The server certificate is invalid.',
        );
      case DioExceptionType.cancel:
        return RequestCancelledException(
          error.message ?? 'The request was cancelled.',
        );
      case DioExceptionType.badResponse:
        return ServerException(
          'Server returned status ${error.response?.statusCode ?? 'unknown'}.',
        );
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return NetworkException(
            error.message ?? 'A network connection error occurred.',
          );
        }
        return ServerException(error.message ?? 'A server error occurred.');
    }
  }
}
