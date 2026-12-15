import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/storage/local_storage.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_local_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_remote_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/repositories/beneficiary_repository_impl.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/add_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/remove_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';

void registerBeneficiariesDependencies() {
  // Data sources
  getIt.registerLazySingleton<BeneficiariesRemoteDataSource>(
    () => BeneficiariesRemoteDataSourceImpl(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<BeneficiariesLocalDataSource>(
    () => BeneficiariesLocalDataSourceImpl(getIt<LocalStorage>()),
  );

  // Repositories
  getIt.registerLazySingleton<BeneficiaryRepository>(
    () => BeneficiaryRepositoryImpl(
      remoteDataSource: getIt<BeneficiariesRemoteDataSource>(),
      localDataSource: getIt<BeneficiariesLocalDataSource>(),
    ),
  );

  // Use cases
  getIt.registerLazySingleton<AddBeneficiary>(
    () => AddBeneficiary(getIt<BeneficiaryRepository>()),
  );
  getIt.registerLazySingleton<GetBeneficiaries>(
    () => GetBeneficiaries(getIt<BeneficiaryRepository>()),
  );
  getIt.registerLazySingleton<RemoveBeneficiary>(
    () => RemoveBeneficiary(getIt<BeneficiaryRepository>()),
  );

  // BLoCs
  getIt.registerFactory<BeneficiariesBloc>(
    () => BeneficiariesBloc(
      addBeneficiary: getIt<AddBeneficiary>(),
      getBeneficiaries: getIt<GetBeneficiaries>(),
      removeBeneficiary: getIt<RemoveBeneficiary>(),
    ),
  );
}
