import 'dart:io';

import 'package:dio/dio.dart';
import 'package:finance_house/core/config/environment.dart';
import 'package:finance_house/core/network/connectivity_service.dart';

/// Configures the shared Dio HTTP client.
class DioClient {
  final ConnectivityService _connectivityService;

  final Dio instance = Dio(
    BaseOptions(
      baseUrl: Environment.baseUrl,
      headers: <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  DioClient(this._connectivityService) {
    instance.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!await _connectivityService.isOnline) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                error: const SocketException('No network connection.'),
                message: 'No network connection.',
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );
  }
}
