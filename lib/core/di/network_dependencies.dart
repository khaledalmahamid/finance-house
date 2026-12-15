import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:finance_house/core/config/environment.dart';
import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/dio_client.dart';
import 'package:finance_house/core/network/mock_api.dart';

void registerNetworkDependencies({ConnectivityService? connectivityService}) {
  getIt.registerLazySingleton<Connectivity>(Connectivity.new);
  if (connectivityService == null) {
    getIt.registerLazySingleton<ConnectivityService>(
      () => ConnectivityService(getIt<Connectivity>()),
    );
  } else {
    getIt.registerSingleton<ConnectivityService>(connectivityService);
  }
  getIt.registerLazySingleton<ConnectivityCubit>(
    () => ConnectivityCubit(getIt<ConnectivityService>()),
  );
  getIt.registerLazySingleton<Dio>(
    () => DioClient(getIt<ConnectivityService>()).instance,
  );
  if (Environment.isDevelopment && Environment.enableMockApi) {
    getIt.registerSingleton<MockApi>(MockApi(getIt<Dio>()));
  }
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()));
}
