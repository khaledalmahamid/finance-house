import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_bottom_notification_widget.dart';
import 'package:finance_house/core/widgets/custom_bottom_sheet_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:finance_house/features/top_up/domain/top_up_rules.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_bloc.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_state.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_flow_content.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the beneficiary and amount top-up flow.
class TopUpScreen extends StatefulWidget {
  final Beneficiary? initialBeneficiary;

  const TopUpScreen({super.key, this.initialBeneficiary});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

/// Manages top-up screen initialization and interactions.
class _TopUpScreenState extends State<TopUpScreen> {
  late final TextEditingController amountController;

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
    final topUpBloc = context.read<TopUpBloc>();
    topUpBloc.add(const LoadTopUpOptionsEvent());
    if (widget.initialBeneficiary != null) {
      topUpBloc.add(SelectBeneficiaryEvent(widget.initialBeneficiary!));
    }
    final walletBloc = context.read<WalletBloc>();
    if (walletBloc.state.walletBalance == null) {
      walletBloc.add(const LoadWalletEvent());
    }
    final beneficiariesBloc = context.read<BeneficiariesBloc>();
    if (beneficiariesBloc.state.beneficiaries.isEmpty) {
      beneficiariesBloc.add(const LoadBeneficiariesEvent());
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: BlocListener<TopUpBloc, TopUpState>(
          listenWhen: (previous, current) =>
              previous.submissionStatus != current.submissionStatus,
          listener: (context, state) {
            final hasResultState =
                state.submissionStatus == TopUpSubmissionStatus.success ||
                state.submissionStatus == TopUpSubmissionStatus.failure ||
                state.submissionStatus == TopUpSubmissionStatus.pending;
            if (!hasResultState) return;

            if (state.result == null) {
              CustomBottomNotificationWidget.show(
                context,
                message:
                    state.failure?.message ?? 'Unable to complete the top-up.',
              );
              return;
            }

            if (state.submissionStatus == TopUpSubmissionStatus.success ||
                state.submissionStatus == TopUpSubmissionStatus.pending) {
              context.read<WalletBloc>().add(
                const RefreshTransactionHistoryEvent(),
              );
            }
            if (state.submissionStatus == TopUpSubmissionStatus.success) {
              context.read<WalletBloc>().add(const RefreshWalletEvent());
              context.read<BeneficiariesBloc>().add(
                const RefreshBeneficiariesEvent(),
              );
            }
            context.push(AppRoutes.topUpResult, extra: state.result);
          },
          child: BlocBuilder<TopUpBloc, TopUpState>(
            buildWhen: (previous, current) =>
                previous.optionsStatus != current.optionsStatus ||
                previous.options != current.options ||
                previous.selectedBeneficiary != current.selectedBeneficiary ||
                previous.selectedOption != current.selectedOption ||
                previous.amountFils != current.amountFils ||
                previous.submissionStatus != current.submissionStatus ||
                previous.failure != current.failure,
            builder: (context, topUpState) =>
                _buildStatefulContent(context, topUpState),
          ),
        ),
      ),
    );
  }

  Widget _buildStatefulContent(BuildContext context, TopUpState topUpState) {
    final walletState = context.watch<WalletBloc>().state;
    final beneficiariesState = context.watch<BeneficiariesBloc>().state;
    final phase = _contentPhase(topUpState, beneficiariesState);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey(phase),
        child: _buildContent(
          context,
          topUpState,
          walletState,
          beneficiariesState,
          phase: phase,
        ),
      ),
    );
  }

  ContentPhase _contentPhase(
    TopUpState topUpState,
    BeneficiariesState beneficiariesState,
  ) {
    if (topUpState.isLoadingOptions) {
      return ContentPhase.loading;
    }
    if (topUpState.optionsStatus == TopUpLoadStatus.failure) {
      return ContentPhase.error;
    }
    if (!beneficiariesState.hasBeneficiaries &&
        beneficiariesState.loadStatus == BeneficiariesLoadStatus.success) {
      return ContentPhase.empty;
    }
    return ContentPhase.ready;
  }

  Widget _buildContent(
    BuildContext context,
    TopUpState topUpState,
    WalletState walletState,
    BeneficiariesState beneficiariesState, {
    required ContentPhase phase,
  }) {
    if (phase == ContentPhase.loading) {
      return const CustomLoadingWidget(message: 'Loading top-up options…');
    }
    if (phase == ContentPhase.error) {
      return CustomErrorWidget(
        message:
            topUpState.failure?.message ?? 'Unable to load top-up options.',
        onRetry: () =>
            context.read<TopUpBloc>().add(const LoadTopUpOptionsEvent()),
      );
    }
    if (phase == ContentPhase.empty) {
      return CustomEmptyWidget(
        icon: Icons.people_outline,
        title: 'No beneficiaries yet',
        description: 'Add a beneficiary before starting a top-up.',
        actionLabel: 'Add beneficiary',
        onAction: () => context.push(AppRoutes.addBeneficiary),
      );
    }

    final beneficiary = topUpState.selectedBeneficiary;
    if (beneficiary == null) {
      return TopUpFlowContent(
        beneficiary: null,
        options: topUpState.options,
        selectedOption: null,
        walletBalanceFils: null,
        beneficiaryRemainingFils: null,
        overallRemainingFils: null,
        quote: null,
        isProcessing: false,
        isOptionEnabled: null,
        amountController: amountController,
        onCustomAmountChanged: (value) =>
            context.read<TopUpBloc>().add(EnterCustomAmountEvent(value)),
        onBack: () => context.pop(),
        onSelectBeneficiary: () =>
            _showBeneficiaryPicker(context, beneficiariesState.beneficiaries),
        onSelectAmount: null,
        onConfirm: null,
      );
    }
    final wallet = walletState.walletBalance;
    final limits = walletState.monthlyLimit;
    final quote = TopUpRules.quoteFor(
      amountFils: topUpState.amountFils,
      walletBalanceFils: wallet?.balanceFils,
      beneficiary: beneficiary,
      overallUsedFils: limits?.usedFils,
    );
    return TopUpFlowContent(
      beneficiary: beneficiary,
      options: topUpState.options,
      selectedOption: topUpState.selectedOption,
      walletBalanceFils: wallet?.balanceFils,
      beneficiaryRemainingFils: beneficiary.remainingAllowanceFils,
      overallRemainingFils: limits?.remainingFils,
      quote: quote,
      isProcessing: topUpState.isProcessing,
      amountController: amountController,
      onCustomAmountChanged: (value) =>
          context.read<TopUpBloc>().add(EnterCustomAmountEvent(value)),
      isOptionEnabled: (option) =>
          wallet != null &&
          limits != null &&
          TopUpRules.canUseAmount(
            amountFils: option.amountFils,
            walletBalanceFils: wallet.balanceFils,
            beneficiary: beneficiary,
            overallUsedFils: limits.usedFils,
          ),
      onBack: () => context.pop(),
      onSelectBeneficiary: () =>
          _showBeneficiaryPicker(context, beneficiariesState.beneficiaries),
      onSelectAmount: (option) {
        amountController.clear();
        context.read<TopUpBloc>().add(SelectTopUpAmountEvent(option));
      },
      onConfirm: () => context.read<TopUpBloc>().add(const SubmitTopUpEvent()),
    );
  }

  Future<void> _showBeneficiaryPicker(
    BuildContext context,
    List<Beneficiary> beneficiaries,
  ) async {
    await CustomBottomSheetWidget.show<void>(
      context: context,
      title: 'Choose beneficiary',
      subtitle: 'Select who will receive this top-up.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: beneficiaries
            .map(
              (beneficiary) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(beneficiary.name.initials),
                ),
                title: Text(beneficiary.name),
                subtitle: Text(beneficiary.phoneNumber.toUaePhone()),
                trailing:
                    context.read<TopUpBloc>().state.selectedBeneficiary ==
                        beneficiary
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : null,
                onTap: () {
                  amountController.clear();
                  context.read<TopUpBloc>().add(
                    SelectBeneficiaryEvent(beneficiary),
                  );
                  Navigator.of(context).pop();
                },
              ),
            )
            .toList(),
      ),
    );
  }
}
