import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/core/widgets/custom_bottom_notification_widget.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:finance_house/core/widgets/custom_dialog_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/beneficiary_rules.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:finance_house/features/beneficiaries/presentation/widgets/beneficiaries_header_widget.dart';
import 'package:finance_house/features/beneficiaries/presentation/widgets/beneficiary_card.dart';
import 'package:finance_house/features/top_up/presentation/screens/top_up_screen.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the active beneficiary list.
class BeneficiariesScreen extends StatefulWidget {
  const BeneficiariesScreen({super.key});

  @override
  State<BeneficiariesScreen> createState() => _BeneficiariesScreenState();
}

/// Manages beneficiary list interactions and refreshes.
class _BeneficiariesScreenState extends State<BeneficiariesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BeneficiariesBloc>().add(const LoadBeneficiariesEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ConnectivityCubit, ConnectivityState>(
        listenWhen: (previous, current) =>
            !previous.isOnline && current.isOnline,
        listener: (context, state) {
          context.read<BeneficiariesBloc>().add(
            const RefreshBeneficiariesEvent(),
          );
        },
        child: BlocListener<BeneficiariesBloc, BeneficiariesState>(
          listenWhen: (previous, current) =>
              previous.mutationStatus != current.mutationStatus,
          listener: (context, state) {
            final message =
                state.mutationStatus == BeneficiariesMutationStatus.success
                ? state.mutationSuccessMessage
                : state.mutationStatus == BeneficiariesMutationStatus.failure
                ? state.mutationFailure?.message
                : null;
            if (message != null) {
              CustomBottomNotificationWidget.show(
                context,
                message: message,
                type:
                    state.mutationStatus == BeneficiariesMutationStatus.success
                    ? CustomBottomNotificationType.success
                    : CustomBottomNotificationType.error,
              );
            }
          },
          child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
            builder: (context, connectivityState) =>
                BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
                  buildWhen: (previous, current) =>
                      previous.loadStatus != current.loadStatus ||
                      previous.mutationStatus != current.mutationStatus ||
                      previous.beneficiaries != current.beneficiaries ||
                      previous.loadFailure != current.loadFailure ||
                      previous.mutationFailure != current.mutationFailure ||
                      previous.dataFromCache != current.dataFromCache,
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
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    BeneficiariesState state, {
    required bool isOffline,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    final hasBeneficiaries = state.beneficiaries.isNotEmpty;
    final isInitialLoading =
        !hasBeneficiaries &&
        (state.loadStatus == BeneficiariesLoadStatus.initial ||
            state.loadStatus == BeneficiariesLoadStatus.loading);

    if (isInitialLoading) {
      return const CustomLoadingWidget(message: 'Loading beneficiaries…');
    }

    if (!hasBeneficiaries &&
        state.loadStatus == BeneficiariesLoadStatus.failure) {
      return CustomErrorWidget(
        message: state.loadFailure?.message ?? 'Unable to load beneficiaries.',
        onRetry: () => context.read<BeneficiariesBloc>().add(
          const LoadBeneficiariesEvent(),
        ),
      );
    }

    if (!hasBeneficiaries) {
      return CustomEmptyWidget(
        icon: Icons.people_outline,
        title: 'No beneficiaries yet',
        description: 'Add a beneficiary to start a top-up.',
        actionLabel: 'Add beneficiary',
        onAction: () => context.push(
          AppRoutes.addBeneficiary,
          extra: context.read<BeneficiariesBloc>(),
        ),
      );
    }

    final isMutating =
        state.mutationStatus == BeneficiariesMutationStatus.loading;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.contentMaxWidth,
          ),
          child: RefreshIndicator(
            onRefresh: _refreshBeneficiaries,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                20,
                horizontalPadding,
                32,
              ),
              children: [
                BeneficiariesHeaderWidget(
                  count: state.beneficiaries.length,
                  maximum: BeneficiaryRules.maximumActiveBeneficiaries,
                  monthlyLimitFils: state.beneficiaries.first.monthlyLimitFils,
                  onAdd: isMutating
                      ? null
                      : () => context.push(
                          AppRoutes.addBeneficiary,
                          extra: context.read<BeneficiariesBloc>(),
                        ),
                ),
                const SizedBox(height: 20),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: isOffline
                      ? const CustomStatusBannerWidget(
                          key: ValueKey('beneficiaries-offline'),
                          icon: Icons.cloud_off_outlined,
                          message: 'You are offline. Showing your latest saved beneficiaries.',
                        )
                      : !isOffline &&
                            state.loadStatus == BeneficiariesLoadStatus.failure
                      ? CustomStatusBannerWidget(
                          key: const ValueKey('beneficiaries-refresh-failure'),
                          icon: Icons.info_outline,
                          message:
                              state.loadFailure?.message ?? 'Refresh failed.',
                        )
                      : const SizedBox(
                          key: ValueKey('beneficiaries-online'),
                          height: 0,
                        ),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'People',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 12),
                ...state.beneficiaries.map(
                  (beneficiary) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BeneficiaryCard(
                      beneficiary: beneficiary,
                      isRemoving: isMutating,
                      onTopUp: () => context.push(
                        AppRoutes.topUp,
                        extra: TopUpRouteArguments(
                          walletBloc: context.read<WalletBloc>(),
                          beneficiariesBloc: context.read<BeneficiariesBloc>(),
                          beneficiary: beneficiary,
                        ),
                      ),
                      onRemove: () => _confirmRemoval(context, beneficiary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _contentPhase(BeneficiariesState state) {
    final hasBeneficiaries = state.beneficiaries.isNotEmpty;
    if (!hasBeneficiaries &&
        (state.loadStatus == BeneficiariesLoadStatus.initial ||
            state.loadStatus == BeneficiariesLoadStatus.loading)) {
      return 'loading';
    }
    if (!hasBeneficiaries &&
        state.loadStatus == BeneficiariesLoadStatus.failure) {
      return 'error';
    }
    if (!hasBeneficiaries) return 'empty';
    return 'ready';
  }

  Future<void> _confirmRemoval(
    BuildContext context,
    Beneficiary beneficiary,
  ) async {
    final confirmed = await CustomDialogWidget.show<bool>(
      context: context,
      title: 'Remove beneficiary?',
      content: Text(
        'Remove ${beneficiary.name} from your active beneficiaries?',
      ),
      actions: [
        SizedBox(
          height: 44,
          child: CustomButtonWidget(
            label: 'Cancel',
            variant: CustomButtonVariant.secondary,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.ink,
            borderColor: AppColors.line,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        SizedBox(
          height: 44,
          child: CustomButtonWidget(
            label: 'Remove',
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.surface,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
    if (confirmed == true && context.mounted) {
      context.read<BeneficiariesBloc>().add(
        RemoveBeneficiaryEvent(beneficiary.id),
      );
    }
  }

  Future<void> _refreshBeneficiaries() async {
    final bloc = context.read<BeneficiariesBloc>();
    if (bloc.state.loadStatus == BeneficiariesLoadStatus.loading) {
      await bloc.stream.firstWhere(
        (state) => state.loadStatus != BeneficiariesLoadStatus.loading,
      );
      return;
    }
    final completed = bloc.stream.firstWhere(
      (state) => state.loadStatus != BeneficiariesLoadStatus.loading,
    );
    bloc.add(const RefreshBeneficiariesEvent());
    await completed;
  }
}
