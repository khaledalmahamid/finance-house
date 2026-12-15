import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/screens/add_beneficiary_screen.dart';
import 'package:finance_house/features/beneficiaries/presentation/screens/beneficiaries_screen.dart';
import 'package:finance_house/features/landing/presentation/screens/landing_screen.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_result_screen.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_screen.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/screens/transaction_history_screen.dart';
import 'package:finance_house/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.landing,
    routes: [
      GoRoute(
        path: AppRoutes.landing,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<LandingCubit>(create: (_) => getIt<LandingCubit>()),
            BlocProvider<WalletBloc>(create: (_) => getIt<WalletBloc>()),
            BlocProvider<BeneficiariesBloc>(
              create: (_) => getIt<BeneficiariesBloc>(),
            ),
          ],
          child: const LandingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.beneficiaries,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<BeneficiariesBloc>(
              create: (_) => getIt<BeneficiariesBloc>(),
            ),
            BlocProvider<WalletBloc>(create: (_) => getIt<WalletBloc>()),
          ],
          child: const BeneficiariesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.addBeneficiary,
        pageBuilder: (context, state) => _slideUpPage(
          state: state,
          child: BlocProvider<BeneficiariesBloc>.value(
            value: state.extra is BeneficiariesBloc
                ? state.extra! as BeneficiariesBloc
                : getIt<BeneficiariesBloc>(),
            child: const AddBeneficiaryScreen(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.topUp,
        pageBuilder: (context, state) => _slideUpPage(
          state: state,
          child: MultiBlocProvider(
            providers: [
              state.extra is TopUpRouteArguments
                  ? BlocProvider<WalletBloc>.value(
                      value: (state.extra! as TopUpRouteArguments).walletBloc,
                    )
                  : BlocProvider<WalletBloc>(
                      create: (_) => getIt<WalletBloc>(),
                    ),
              state.extra is TopUpRouteArguments
                  ? BlocProvider<BeneficiariesBloc>.value(
                      value: (state.extra! as TopUpRouteArguments)
                          .beneficiariesBloc,
                    )
                  : BlocProvider<BeneficiariesBloc>(
                      create: (_) => getIt<BeneficiariesBloc>(),
                    ),
              BlocProvider<TopUpBloc>(create: (_) => getIt<TopUpBloc>()),
            ],
            child: TopUpScreen(
              initialBeneficiary: state.extra is TopUpRouteArguments
                  ? (state.extra! as TopUpRouteArguments).beneficiary
                  : null,
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.topUpResult,
        pageBuilder: (context, state) => _slideUpPage(
          state: state,
          child: TopUpResultScreen(
            result: state.extra is TransactionResult
                ? state.extra! as TransactionResult
                : null,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<LandingCubit>(create: (_) => getIt<LandingCubit>()),
            BlocProvider<WalletBloc>(create: (_) => getIt<WalletBloc>()),
            BlocProvider<BeneficiariesBloc>(
              create: (_) => getIt<BeneficiariesBloc>(),
            ),
          ],
          child: const WalletScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.transactionHistory,
        builder: (context, state) => BlocProvider<WalletBloc>(
          create: (_) => getIt<WalletBloc>(),
          child: const TransactionHistoryScreen(),
        ),
      ),
    ],
  );
}

CustomTransitionPage<void> _slideUpPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final position = animation.drive(
        Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
      );
      return SlideTransition(position: position, child: child);
    },
  );
}
