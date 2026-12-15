import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/router/app_routes.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/string_extension.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:finance_house/core/widgets/custom_empty_widget.dart';
import 'package:finance_house/core/widgets/custom_error_widget.dart';
import 'package:finance_house/core/widgets/custom_loading_widget.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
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
import 'package:finance_house/features/top_up/presentation/widgets/top_up_amount_form.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_event.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Carries shared BLoCs and an optional beneficiary to the top-up route.
class TopUpRouteArguments {
  final WalletBloc walletBloc;
  final BeneficiariesBloc beneficiariesBloc;
  final Beneficiary? beneficiary;

  const TopUpRouteArguments({
    required this.walletBloc,
    required this.beneficiariesBloc,
    this.beneficiary,
  });
}

/// Presents the beneficiary and amount top-up flow.
class TopUpScreen extends StatefulWidget {
  final Beneficiary? initialBeneficiary;

  const TopUpScreen({super.key, this.initialBeneficiary});

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

/// Manages top-up screen initialization and interactions.
class _TopUpScreenState extends State<TopUpScreen> {
  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) =>
              !previous.isOnline && current.isOnline,
          listener: (context, state) {
            context.read<WalletBloc>().add(const RefreshWalletEvent());
            context.read<BeneficiariesBloc>().add(
              const RefreshBeneficiariesEvent(),
            );
          },
          child: BlocListener<TopUpBloc, TopUpState>(
            listenWhen: (previous, current) =>
                previous.submissionStatus != current.submissionStatus,
            listener: (context, state) {
              if (state.submissionStatus == TopUpSubmissionStatus.success ||
                  state.submissionStatus == TopUpSubmissionStatus.failure ||
                  state.submissionStatus == TopUpSubmissionStatus.pending) {
                if (state.result != null) {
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
                } else {
                  CustomBottomNotificationWidget.show(
                    context,
                    message:
                        state.failure?.message ??
                        'Unable to complete the top-up.',
                  );
                }
              }
            },
            child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
              builder: (context, connectivityState) =>
                  BlocBuilder<TopUpBloc, TopUpState>(
                    builder: (context, topUpState) =>
                        BlocBuilder<WalletBloc, WalletState>(
                          builder: (context, walletState) =>
                              BlocBuilder<
                                BeneficiariesBloc,
                                BeneficiariesState
                              >(
                                builder: (context, beneficiariesState) {
                                  final isOffline = !connectivityState.isOnline;
                                  return AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    child: KeyedSubtree(
                                      key: ValueKey(
                                        _contentPhase(
                                          topUpState,
                                          beneficiariesState,
                                        ),
                                      ),
                                      child: _buildContent(
                                        context,
                                        topUpState,
                                        walletState,
                                        beneficiariesState,
                                        isOffline: isOffline,
                                      ),
                                    ),
                                  );
                                },
                              ),
                        ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  String _contentPhase(
    TopUpState topUpState,
    BeneficiariesState beneficiariesState,
  ) {
    if (topUpState.optionsStatus == TopUpLoadStatus.loading &&
        topUpState.options.isEmpty) {
      return 'loading';
    }
    if (topUpState.optionsStatus == TopUpLoadStatus.failure) {
      return 'error';
    }
    if (beneficiariesState.beneficiaries.isEmpty &&
        beneficiariesState.loadStatus == BeneficiariesLoadStatus.success) {
      return 'empty';
    }
    return 'ready';
  }

  Widget _buildContent(
    BuildContext context,
    TopUpState topUpState,
    WalletState walletState,
    BeneficiariesState beneficiariesState, {
    required bool isOffline,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    if (topUpState.optionsStatus == TopUpLoadStatus.loading &&
        topUpState.options.isEmpty) {
      return const CustomLoadingWidget(message: 'Loading top-up options…');
    }
    if (topUpState.optionsStatus == TopUpLoadStatus.failure) {
      return CustomErrorWidget(
        message:
            topUpState.failure?.message ?? 'Unable to load top-up options.',
        onRetry: () =>
            context.read<TopUpBloc>().add(const LoadTopUpOptionsEvent()),
      );
    }
    if (beneficiariesState.beneficiaries.isEmpty &&
        beneficiariesState.loadStatus == BeneficiariesLoadStatus.success) {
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
      return _buildBeforeBeneficiary(context, isOffline: isOffline);
    }
    final wallet = walletState.walletBalance;
    final limits = walletState.monthlyLimit;
    final isProcessing =
        topUpState.submissionStatus == TopUpSubmissionStatus.processing;
    final totalFils = topUpState.selectedOption == null
        ? 0
        : TopUpRules.totalFils(topUpState.selectedOption!.amountFils);
    final hasValidAmount =
        topUpState.selectedOption != null &&
        wallet != null &&
        limits != null &&
        TopUpRules.canUseAmount(
          amountFils: topUpState.selectedOption!.amountFils,
          walletBalanceFils: wallet.balanceFils,
          beneficiary: beneficiary,
          overallUsedFils: limits.usedFils,
        );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            4,
            horizontalPadding,
            24,
          ),
          children: [
            _Header(onBack: () => context.pop()),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: isOffline
                  ? const Padding(
                      key: ValueKey('top-up-offline'),
                      padding: EdgeInsets.only(top: 12),
                      child: CustomStatusBannerWidget(
                        icon: Icons.cloud_off_outlined,
                        message: 'You are offline. You can prepare the top-up safely.',
                      ),
                    )
                  : const SizedBox(key: ValueKey('top-up-online'), height: 0),
            ),
            const SizedBox(height: 12),
            _SelectedBeneficiary(
              beneficiary: beneficiary,
              enabled: !isProcessing,
              onChange: () => _showBeneficiaryPicker(
                context,
                beneficiariesState.beneficiaries,
              ),
            ),
            const SizedBox(height: 16),
            TopUpAmountForm(
              options: topUpState.options,
              selectedOption: topUpState.selectedOption,
              isEnabled: (option) =>
                  wallet != null &&
                  limits != null &&
                  TopUpRules.canUseAmount(
                    amountFils: option.amountFils,
                    walletBalanceFils: wallet.balanceFils,
                    beneficiary: beneficiary,
                    overallUsedFils: limits.usedFils,
                  ),
              onSelected: isProcessing
                  ? (_) {}
                  : (option) => context.read<TopUpBloc>().add(
                      SelectTopUpAmountEvent(option),
                    ),
            ),
            const SizedBox(height: 12),
            _FinancialInfo(
              walletBalanceFils: wallet?.balanceFils,
              beneficiaryRemainingFils: beneficiary.remainingAllowanceFils,
              overallRemainingFils: limits?.remainingFils,
            ),
            const SizedBox(height: 12),
            if (hasValidAmount)
              _SummaryCard(
                amountFils: topUpState.selectedOption!.amountFils,
                totalFils: totalFils,
                walletBalanceFils: wallet.balanceFils,
              ),
            if (hasValidAmount) ...[
              const SizedBox(height: 10),
              CustomButtonWidget(
                label: 'Confirm top up · ${totalFils.toCurrency()}',
                isLoading: isProcessing,
                onPressed: isProcessing
                    ? null
                    : () => _submitTopUp(
                        context,
                        isOffline: isOffline,
                        hasFreshWalletData: !walletState.walletDataFromCache,
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBeforeBeneficiary(
    BuildContext context, {
    required bool isOffline,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = AppBreakpoints.horizontalPadding(screenWidth);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            4,
            horizontalPadding,
            24,
          ),
          children: [
            _Header(onBack: () => context.pop()),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: isOffline
                  ? const Padding(
                      key: ValueKey('top-up-before-offline'),
                      padding: EdgeInsets.only(top: 12),
                      child: CustomStatusBannerWidget(
                        icon: Icons.cloud_off_outlined,
                        message: 'You are offline. You can prepare the top-up safely.',
                      ),
                    )
                  : const SizedBox(
                      key: ValueKey('top-up-before-online'),
                      height: 0,
                    ),
            ),
            const SizedBox(height: 16),
            _SelectedBeneficiary(
              beneficiary: null,
              enabled: true,
              onChange: () => _showBeneficiaryPicker(
                context,
                context.read<BeneficiariesBloc>().state.beneficiaries,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Choose who should receive the top-up to continue.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  void _submitTopUp(
    BuildContext context, {
    required bool isOffline,
    required bool hasFreshWalletData,
  }) {
    if (isOffline) {
      CustomBottomNotificationWidget.show(
        context,
        message: 'No internet connection. Please reconnect and try again.',
      );
      return;
    }
    if (!hasFreshWalletData) {
      CustomBottomNotificationWidget.show(
        context,
        message: 'Refresh your wallet data before confirming the top-up.',
      );
      return;
    }
    context.read<TopUpBloc>().add(const SubmitTopUpEvent());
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

/// Renders the top-up route header.
class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
      const SizedBox(width: 4),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top-up flow',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.muted),
          ),
          Text('Top up', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    ],
  );
}

/// Renders the selected beneficiary or picker action.
class _SelectedBeneficiary extends StatelessWidget {
  final Beneficiary? beneficiary;
  final bool enabled;
  final VoidCallback onChange;
  const _SelectedBeneficiary({
    required this.beneficiary,
    required this.enabled,
    required this.onChange,
  });
  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: beneficiary == null
          ? SizedBox(
              key: const ValueKey('no-beneficiary'),
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: enabled ? onChange : null,
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Choose a beneficiary'),
              ),
            )
          : Card(
              key: ValueKey(beneficiary!.id),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primarySoft,
                      child: Text(
                        beneficiary!.name.initials,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: AppColors.primaryDeep),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top up for',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                          Text(
                            beneficiary!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            beneficiary!.phoneNumber.toUaePhone(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: enabled ? onChange : null,
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Renders the current balance and remaining limits.
class _FinancialInfo extends StatelessWidget {
  final int? walletBalanceFils;
  final int? beneficiaryRemainingFils;
  final int? overallRemainingFils;
  const _FinancialInfo({
    required this.walletBalanceFils,
    required this.beneficiaryRemainingFils,
    required this.overallRemainingFils,
  });
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          _InfoRow('Available balance', walletBalanceFils, emphasized: true),
          const Divider(height: 1),
          _InfoRow('Beneficiary remaining limit', beneficiaryRemainingFils),
          const Divider(height: 1),
          _InfoRow('Overall remaining limit', overallRemainingFils),
        ],
      ),
    ),
  );
}

/// Renders a label and financial value pair.
class _InfoRow extends StatelessWidget {
  final String label;
  final int? valueFils;
  final bool emphasized;

  const _InfoRow(this.label, this.valueFils, {this.emphasized = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
        ),
        Flexible(
          child: Text(
            valueFils == null ? '—' : valueFils!.toCurrency(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: emphasized ? AppColors.primary : AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Renders the compact top-up payment summary.
class _SummaryCard extends StatelessWidget {
  final int? amountFils;
  final int totalFils;
  final int walletBalanceFils;
  const _SummaryCard({
    required this.amountFils,
    required this.totalFils,
    required this.walletBalanceFils,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primaryDeep,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: amountFils == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transaction summary',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.primarySoft),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select an amount',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: AppColors.surface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fee is added after selection',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.primarySoft),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transaction summary',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.primarySoft),
                  ),
                  const SizedBox(height: 6),
                  _SummaryRow('Top-up amount', amountFils!),
                  _SummaryRow('Transaction fee', TopUpRules.feeFils),
                  const Divider(color: AppColors.primarySoft, height: 12),
                  _SummaryRow('Total to pay', totalFils, strong: true),
                  _SummaryRow(
                    'Remaining wallet balance',
                    TopUpRules.remainingWalletFils(
                      walletBalanceFils: walletBalanceFils,
                      amountFils: amountFils!,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Renders one row in the top-up summary.
class _SummaryRow extends StatelessWidget {
  final String label;
  final int valueFils;
  final bool strong;
  const _SummaryRow(this.label, this.valueFils, {this.strong = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.primarySoft),
          ),
        ),
        Flexible(
          child: Text(
            valueFils.toCurrency(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style:
                (strong
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.bodySmall)
                    ?.copyWith(
                      color: AppColors.surface,
                      fontWeight: strong ? FontWeight.w700 : null,
                    ),
          ),
        ),
      ],
    ),
  );
}
