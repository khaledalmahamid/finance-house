import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/widgets/custom_connectivity_banner_widget.dart';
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
    final bloc = context.read<BeneficiariesBloc>();
    if (bloc.state.loadStatus == BeneficiariesLoadStatus.initial) {
      bloc.add(const LoadBeneficiariesEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<BeneficiariesBloc, BeneficiariesState>(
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
              type: state.mutationStatus == BeneficiariesMutationStatus.success
                  ? CustomBottomNotificationType.success
                  : CustomBottomNotificationType.error,
            );
          }
        },
        child: BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
          buildWhen: (previous, current) =>
              previous.loadStatus != current.loadStatus ||
              previous.mutationStatus != current.mutationStatus ||
              previous.beneficiaries != current.beneficiaries ||
              previous.loadFailure != current.loadFailure ||
              previous.mutationFailure != current.mutationFailure ||
              previous.dataFromCache != current.dataFromCache,
          builder: (context, state) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(state.contentPhase),
                child: _buildContent(context, state, state.contentPhase),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    BeneficiariesState state,
    ContentPhase phase,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);

    if (phase == ContentPhase.loading) {
      return const CustomLoadingWidget(message: 'Loading beneficiaries…');
    }

    if (phase == ContentPhase.error) {
      return CustomErrorWidget(
        message: state.loadFailure?.message ?? 'Unable to load beneficiaries.',
        onRetry: () => context.read<BeneficiariesBloc>().add(
          const LoadBeneficiariesEvent(),
        ),
      );
    }

    if (phase == ContentPhase.empty) {
      return CustomEmptyWidget(
        icon: Icons.people_outline,
        title: 'No beneficiaries yet',
        description: 'Add a beneficiary to start a top-up.',
        actionLabel: 'Add beneficiary',
        onAction: () => context.push(AppRoutes.addBeneficiary),
      );
    }

    final isMutating = state.isMutating;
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
                      : () => context.push(AppRoutes.addBeneficiary),
                ),
                const SizedBox(height: 20),
                const CustomConnectivityBannerWidget(
                  message: 'You are offline. Showing your latest saved beneficiaries.',
                ),
                if (state.loadStatus == BeneficiariesLoadStatus.failure)
                  CustomStatusBannerWidget(
                    icon: Icons.info_outline,
                    message: state.loadFailure?.message ?? 'Refresh failed.',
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
                      onTopUp: () =>
                          context.push(AppRoutes.topUp, extra: beneficiary),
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
