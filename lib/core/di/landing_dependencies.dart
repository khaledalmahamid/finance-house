import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';

void registerLandingDependencies() {
  getIt.registerFactory<LandingCubit>(LandingCubit.new);
}
