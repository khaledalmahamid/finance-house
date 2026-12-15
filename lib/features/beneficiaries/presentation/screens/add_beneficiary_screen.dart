import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/widgets/custom_bottom_notification_widget.dart';
import 'package:finance_house/features/beneficiaries/domain/beneficiary_rules.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';
import 'package:finance_house/features/beneficiaries/presentation/widgets/beneficiary_form.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Presents the add-beneficiary form.
class AddBeneficiaryScreen extends StatefulWidget {
  const AddBeneficiaryScreen({super.key});

  @override
  State<AddBeneficiaryScreen> createState() => _AddBeneficiaryScreenState();
}

/// Manages the add-beneficiary screen lifecycle.
class _AddBeneficiaryScreenState extends State<AddBeneficiaryScreen> {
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
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocListener<BeneficiariesBloc, BeneficiariesState>(
          listenWhen: (previous, current) =>
              previous.mutationStatus != current.mutationStatus,
          listener: (context, state) {
            if (state.mutationStatus == BeneficiariesMutationStatus.success &&
                _canPop(context)) {
              _pop(context);
            } else if (state.mutationStatus ==
                BeneficiariesMutationStatus.failure) {
              CustomBottomNotificationWidget.show(
                context,
                message:
                    state.mutationFailure?.message ??
                    'Unable to save beneficiary.',
              );
            }
          },
          child: BlocListener<ConnectivityCubit, ConnectivityState>(
            listenWhen: (previous, current) =>
                !previous.isOnline && current.isOnline,
            listener: (context, state) {
              context.read<BeneficiariesBloc>().add(
                const RefreshBeneficiariesEvent(),
              );
            },
            child: BlocBuilder<ConnectivityCubit, ConnectivityState>(
              builder: (context, connectivityState) =>
                  BlocBuilder<BeneficiariesBloc, BeneficiariesState>(
                    buildWhen: (previous, current) =>
                        previous.loadStatus != current.loadStatus ||
                        previous.beneficiaries != current.beneficiaries ||
                        previous.mutationStatus != current.mutationStatus ||
                        previous.mutationFailure != current.mutationFailure,
                    builder: (context, state) => _buildContent(
                      context,
                      state,
                      isOffline: !connectivityState.isOnline,
                    ),
                  ),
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
    final isLoading =
        state.mutationStatus == BeneficiariesMutationStatus.loading;
    final isAtCapacity =
        state.beneficiaries.length >=
            BeneficiaryRules.maximumActiveBeneficiaries ||
        state.loadStatus == BeneficiariesLoadStatus.loading ||
        state.loadStatus == BeneficiariesLoadStatus.initial;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            8,
            horizontalPadding,
            32,
          ),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: _canPop(context) ? () => _pop(context) : null,
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.primaryDeep,
                  tooltip: 'Back',
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New contact',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: AppColors.muted),
                    ),
                    Text(
                      'Add beneficiary',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 34),
            if (isOffline)
              const CustomStatusBannerWidget(
                icon: Icons.cloud_off_outlined,
                message:
                    'You are offline. Beneficiary data may be out of date.',
              ),
            if (isAtCapacity &&
                state.loadStatus == BeneficiariesLoadStatus.success)
              const CustomStatusBannerWidget(
                icon: Icons.info_outline,
                message:
                    'You have reached the maximum of '
                    '${BeneficiaryRules.maximumActiveBeneficiaries} beneficiaries.',
              ),
            BeneficiaryForm(
              isSubmitting: isLoading,
              isAtCapacity: isAtCapacity,
              submissionError: null,
              onSubmit: (beneficiary) => _submit(context, beneficiary),
            ),
          ],
        ),
      ),
    );
  }

  void _submit(BuildContext context, Beneficiary beneficiary) {
    context.read<BeneficiariesBloc>().add(AddBeneficiaryEvent(beneficiary));
  }

  bool _canPop(BuildContext context) {
    return GoRouter.maybeOf(context)?.canPop() ??
        Navigator.of(context).canPop();
  }

  void _pop(BuildContext context) {
    if (GoRouter.maybeOf(context) != null) {
      context.pop();
    } else {
      Navigator.of(context).pop();
    }
  }
}
