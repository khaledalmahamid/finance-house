import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:finance_house/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_transaction_history.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';

void registerWalletDependencies() {
  // Data sources
  getIt.registerLazySingleton<WalletRemoteDataSource>(
    () => WalletRemoteDataSourceImpl(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<WalletLocalDataSource>(
    () => WalletLocalDataSourceImpl(getIt<LocalStorage>()),
  );

  // Repositories
  getIt.registerLazySingleton<WalletRepository>(
    () => WalletRepositoryImpl(
      remoteDataSource: getIt<WalletRemoteDataSource>(),
      localDataSource: getIt<WalletLocalDataSource>(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<GetWalletBalance>(
    () => GetWalletBalance(getIt<WalletRepository>()),
  );
  getIt.registerLazySingleton<GetMonthlyLimits>(
    () => GetMonthlyLimits(getIt<WalletRepository>()),
  );
  getIt.registerLazySingleton<GetTransactionHistory>(
    () => GetTransactionHistory(getIt<WalletRepository>()),
  );

  // BLoCs
  getIt.registerFactory<WalletBloc>(
    () => WalletBloc(
      getWalletBalance: getIt<GetWalletBalance>(),
      getMonthlyLimits: getIt<GetMonthlyLimits>(),
      getTransactionHistory: getIt<GetTransactionHistory>(),
    ),
  );
}
