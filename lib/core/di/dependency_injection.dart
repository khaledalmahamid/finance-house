import 'package:finance_house/core/di/beneficiaries_dependencies.dart';
import 'package:finance_house/core/di/landing_dependencies.dart';
import 'package:finance_house/core/di/network_dependencies.dart';
import 'package:finance_house/core/di/top_up_dependencies.dart';
import 'package:finance_house/core/di/wallet_dependencies.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'get_it_instance.dart';

/// Initializes and registers application dependencies.
class DependencyInjection {
  Future<void> init({ConnectivityService? connectivityService}) async {
    final preferences = await SharedPreferences.getInstance();
    getIt.registerSingleton<SharedPreferences>(preferences);
    getIt.registerLazySingleton<LocalStorage>(
      () => LocalStorage(getIt<SharedPreferences>()),
    );

    registerNetworkDependencies(connectivityService: connectivityService);
    registerLandingDependencies();
    registerBeneficiariesDependencies();
    registerTopUpDependencies();
    registerWalletDependencies();
  }
}
