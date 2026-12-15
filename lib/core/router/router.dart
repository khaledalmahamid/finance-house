import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/features/beneficiaries/presentation/screens/add_beneficiary_screen.dart';
import 'package:finance_house/features/beneficiaries/presentation/screens/beneficiaries_screen.dart';
import 'package:finance_house/features/landing/presentation/screens/landing_screen.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_result_screen.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_screen.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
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
      ShellRoute(
        builder: (context, state, child) => child,
        routes: [
          GoRoute(
            path: AppRoutes.landing,
            builder: (context, state) => const LandingScreen(),
          ),
          GoRoute(
            path: AppRoutes.beneficiaries,
            builder: (context, state) => const BeneficiariesScreen(),
          ),
          GoRoute(
            path: AppRoutes.addBeneficiary,
            pageBuilder: (context, state) =>
                _slideUpPage(state: state, child: const AddBeneficiaryScreen()),
          ),
          GoRoute(
            path: AppRoutes.topUp,
            pageBuilder: (context, state) => _slideUpPage(
              state: state,
              child: BlocProvider<TopUpBloc>(
                create: (_) => getIt<TopUpBloc>(),
                child: TopUpScreen(
                  initialBeneficiary: state.extra is Beneficiary
                      ? state.extra! as Beneficiary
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
            builder: (context, state) => const WalletScreen(),
          ),
          GoRoute(
            path: AppRoutes.transactionHistory,
            builder: (context, state) => const TransactionHistoryScreen(),
          ),
        ],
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
