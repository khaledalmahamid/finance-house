import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_connectivity_banner_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:finance_house/features/wallet/presentation/widgets/monthly_limit_card.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_beneficiaries_section.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_header_widget.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_quick_actions_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the wallet home screen.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

/// Manages wallet loading and refresh interactions.
class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<WalletBloc>();
    if (bloc.state.walletStatus == WalletLoadStatus.initial) {
      bloc.add(const LoadWalletEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<WalletBloc, WalletState>(
        buildWhen: (previous, current) =>
            previous.walletStatus != current.walletStatus ||
            previous.walletBalance != current.walletBalance ||
            previous.monthlyLimit != current.monthlyLimit ||
            previous.walletFailure != current.walletFailure ||
            previous.walletDataFromCache != current.walletDataFromCache,
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(state.walletContentPhase),
              child: _buildContent(context, state, state.walletContentPhase),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WalletState state,
    ContentPhase phase,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);

    if (phase == ContentPhase.loading) {
      return const CustomLoadingWidget(message: 'Loading your wallet…');
    }

    if (phase == ContentPhase.error) {
      return CustomErrorWidget(
        message: state.walletFailure?.message ?? 'Unable to load your wallet.',
        onRetry: () => context.read<WalletBloc>().add(const LoadWalletEvent()),
      );
    }

    if (phase == ContentPhase.empty) {
      return const CustomEmptyWidget(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Your wallet is ready',
        description: 'Your balance and monthly limits will appear here.',
      );
    }

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.contentMaxWidth,
          ),
          child: RefreshIndicator(
            onRefresh: _refreshWallet,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                12,
                horizontalPadding,
                32,
              ),
              children: [
                const WalletHeaderWidget(),
                const SizedBox(height: 16),
                const CustomConnectivityBannerWidget(
                  message:
                      'You are offline. Showing your latest saved wallet data.',
                ),
                if (state.walletStatus == WalletLoadStatus.failure)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CustomStatusBannerWidget(
                      icon: Icons.info_outline,
                      message:
                          state.walletFailure?.message ?? 'Refresh failed.',
                    ),
                  ),
                WalletBalanceCard(
                  balance: state.walletBalance!,
                  isRefreshing: state.isRefreshingWallet,
                  onRefresh: () => context.read<WalletBloc>().add(
                    const RefreshWalletEvent(),
                  ),
                ),
                const SizedBox(height: 16),
                MonthlyLimitCard(monthlyLimit: state.monthlyLimit!),
                const SizedBox(height: 28),
                WalletQuickActionsWidget(
                  onTopUp: () => context.push(AppRoutes.topUp),
                  onAddBeneficiary: () =>
                      context.push(AppRoutes.addBeneficiary),
                  onHistory: () => context.read<LandingCubit>().changeTab(
                    LandingTab.history,
                  ),
                ),
                const SizedBox(height: 28),
                WalletBeneficiariesSection(
                  onViewAll: () => context.read<LandingCubit>().changeTab(
                    LandingTab.beneficiaries,
                  ),
                  onAddBeneficiary: () =>
                      context.push(AppRoutes.addBeneficiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshWallet() async {
    final bloc = context.read<WalletBloc>();
    if (bloc.state.walletStatus == WalletLoadStatus.loading) {
      await bloc.stream.firstWhere(
        (state) => state.walletStatus != WalletLoadStatus.loading,
      );
      return;
    }
    final completed = bloc.stream.firstWhere(
      (state) => state.walletStatus != WalletLoadStatus.loading,
    );
    bloc.add(const RefreshWalletEvent());
    await completed;
  }
}
