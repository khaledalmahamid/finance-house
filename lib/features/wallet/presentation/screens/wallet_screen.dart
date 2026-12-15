import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:finance_house/features/wallet/presentation/widgets/monthly_limit_card.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_beneficiaries_widget.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_header_widget.dart';
import 'package:finance_house/features/wallet/presentation/widgets/wallet_quick_actions_widget.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_screen.dart';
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
    context.read<WalletBloc>().add(const LoadWalletEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ConnectivityCubit, ConnectivityState>(
        listenWhen: (previous, current) =>
            !previous.isOnline && current.isOnline,
        listener: (context, state) {
          context.read<WalletBloc>().add(const RefreshWalletEvent());
          context.read<BeneficiariesBloc>().add(
            const RefreshBeneficiariesEvent(),
          );
        },
        child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
          builder: (context, connectivityState) =>
              BlocBuilder<WalletBloc, WalletState>(
                buildWhen: (previous, current) =>
                    previous.walletStatus != current.walletStatus ||
                    previous.walletBalance != current.walletBalance ||
                    previous.monthlyLimit != current.monthlyLimit ||
                    previous.walletFailure != current.walletFailure ||
                    previous.walletDataFromCache != current.walletDataFromCache,
                builder: (context, state) {
                  final isOffline = !connectivityState.isOnline;
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey(_contentPhase(state)),
                      child: _buildContent(
                        context,
                        state,
                        isOffline: isOffline,
                      ),
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WalletState state, {
    required bool isOffline,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    final hasWalletData =
        state.walletBalance != null && state.monthlyLimit != null;

    if (!hasWalletData &&
        (state.walletStatus == WalletLoadStatus.initial ||
            state.walletStatus == WalletLoadStatus.loading)) {
      return const CustomLoadingWidget(message: 'Loading your wallet…');
    }

    if (!hasWalletData && state.walletStatus == WalletLoadStatus.failure) {
      return CustomErrorWidget(
        message: state.walletFailure?.message ?? 'Unable to load your wallet.',
        onRetry: () => context.read<WalletBloc>().add(const LoadWalletEvent()),
      );
    }

    if (!hasWalletData) {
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
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: isOffline
                      ? const Padding(
                          key: ValueKey('wallet-offline'),
                          padding: EdgeInsets.only(top: 0, bottom: 12),
                          child: CustomStatusBannerWidget(
                            icon: Icons.cloud_off_outlined,
                            message: 'You are offline. Showing your latest saved wallet data.',
                          ),
                        )
                      : state.walletStatus == WalletLoadStatus.failure
                      ? Padding(
                          key: const ValueKey('wallet-refresh-failure'),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomStatusBannerWidget(
                            icon: Icons.info_outline,
                            message:
                                state.walletFailure?.message ??
                                'Refresh failed.',
                          ),
                        )
                      : const SizedBox(
                          key: ValueKey('wallet-online'),
                          height: 0,
                        ),
                ),
                WalletBalanceCard(
                  balance: state.walletBalance!,
                  isRefreshing: state.walletStatus == WalletLoadStatus.loading,
                  onRefresh: () => context.read<WalletBloc>().add(
                    const RefreshWalletEvent(),
                  ),
                ),
                const SizedBox(height: 16),
                MonthlyLimitCard(monthlyLimit: state.monthlyLimit!),
                const SizedBox(height: 28),
                WalletQuickActionsWidget(
                  onTopUp: () => context.push(
                    AppRoutes.topUp,
                    extra: TopUpRouteArguments(
                      walletBloc: context.read<WalletBloc>(),
                      beneficiariesBloc: context.read<BeneficiariesBloc>(),
                    ),
                  ),
                  onAddBeneficiary: () => context.push(
                    AppRoutes.addBeneficiary,
                    extra: context.read<BeneficiariesBloc>(),
                  ),
                  onHistory: () => context.read<LandingCubit>().changeTab(2),
                ),
                const SizedBox(height: 28),
                _buildBeneficiariesPreview(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _contentPhase(WalletState state) {
    final hasWalletData =
        state.walletBalance != null && state.monthlyLimit != null;
    if (!hasWalletData &&
        (state.walletStatus == WalletLoadStatus.initial ||
            state.walletStatus == WalletLoadStatus.loading)) {
      return 'loading';
    }
    if (!hasWalletData && state.walletStatus == WalletLoadStatus.failure) {
      return 'error';
    }
    if (!hasWalletData) return 'empty';
    return 'ready';
  }

  Widget _buildBeneficiariesPreview(BuildContext context) {
    final beneficiariesBloc = context.read<BeneficiariesBloc>();

    void onViewAll() => context.read<LandingCubit>().changeTab(1);

    void onAddBeneficiary() =>
        context.push(AppRoutes.addBeneficiary, extra: beneficiariesBloc);

    return BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
      bloc: beneficiariesBloc,
      buildWhen: (previous, current) =>
          previous.beneficiaries != current.beneficiaries ||
          previous.loadStatus != current.loadStatus,
      builder: (context, state) => WalletBeneficiariesWidget(
        beneficiaries: state.beneficiaries,
        onViewAll: onViewAll,
        onAddBeneficiary: onAddBeneficiary,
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
