import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:finance_house/core/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Configures the root Finance House application.
class FinanceHouseApp extends StatelessWidget {
  final GoRouter router;

  const FinanceHouseApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConnectivityCubit>(
      create: (_) => getIt<ConnectivityCubit>(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Finance House',
        routerConfig: router,
        theme: AppTheme.light,
      ),
    );
  }
}
