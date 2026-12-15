import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_local_datasource.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_remote_datasource.dart';
import 'package:finance_house/features/top_up/data/repositories/top_up_repository_impl.dart';
import 'package:finance_house/features/top_up/domain/repositories/top_up_repository.dart';
import 'package:finance_house/features/top_up/domain/usecases/get_top_up_options.dart';
import 'package:finance_house/features/top_up/domain/usecases/perform_top_up.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';

void registerTopUpDependencies() {
  // Data sources
  getIt.registerLazySingleton<TopUpRemoteDataSource>(
    () => TopUpRemoteDataSourceImpl(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<TopUpLocalDataSource>(
    () => TopUpLocalDataSourceImpl(getIt<LocalStorage>()),
  );

  // Repositories
  getIt.registerLazySingleton<TopUpRepository>(
    () => TopUpRepositoryImpl(
      remoteDataSource: getIt<TopUpRemoteDataSource>(),
      localDataSource: getIt<TopUpLocalDataSource>(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<GetTopUpOptions>(
    () => GetTopUpOptions(getIt<TopUpRepository>()),
  );
  getIt.registerLazySingleton<PerformTopUp>(
    () => PerformTopUp(getIt<TopUpRepository>()),
  );

  // BLoCs
  getIt.registerFactory<TopUpBloc>(
    () => TopUpBloc(
      getTopUpOptions: getIt<GetTopUpOptions>(),
      performTopUp: getIt<PerformTopUp>(),
      connectivityService: getIt<ConnectivityService>(),
      getWalletBalance: getIt<GetWalletBalance>(),
      getMonthlyLimits: getIt<GetMonthlyLimits>(),
      getBeneficiaries: getIt<GetBeneficiaries>(),
    ),
  );
}
