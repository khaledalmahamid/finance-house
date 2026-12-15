import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/widgets/connectivity_listener.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>(
          create: (_) => getIt<ConnectivityCubit>(),
        ),
        BlocProvider<LandingCubit>(create: (_) => getIt<LandingCubit>()),
        BlocProvider<WalletBloc>(create: (_) => getIt<WalletBloc>()),
        BlocProvider<BeneficiariesBloc>(
          create: (_) => getIt<BeneficiariesBloc>(),
        ),
      ],
      child: ConnectivityListener(
        onReconnected: (context) {
          context.read<WalletBloc>().add(const RefreshWalletEvent());
          context.read<WalletBloc>().add(
            const RefreshTransactionHistoryEvent(),
          );
          context.read<BeneficiariesBloc>().add(
            const RefreshBeneficiariesEvent(),
          );
        },
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Finance House',
          routerConfig: router,
          theme: AppTheme.light,
        ),
      ),
    );
  }
}
