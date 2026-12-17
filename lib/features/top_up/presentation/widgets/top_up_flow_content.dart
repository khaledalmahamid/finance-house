import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_quote.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_amount_form.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_beneficiary_selector.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_content_layout.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_financial_info.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_summary_card.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the selectable beneficiary and top-up payment flow.
class TopUpFlowContent extends StatelessWidget {
  final Beneficiary? beneficiary;
  final List<TopUpOption> options;
  final TopUpOption? selectedOption;
  final int? walletBalanceFils;
  final int? beneficiaryRemainingFils;
  final int? overallRemainingFils;
  final TopUpQuote? quote;
  final bool isProcessing;
  final TextEditingController amountController;
  final ValueChanged<String> onCustomAmountChanged;
  final bool Function(TopUpOption option)? isOptionEnabled;
  final VoidCallback onBack;
  final VoidCallback onSelectBeneficiary;
  final ValueChanged<TopUpOption>? onSelectAmount;
  final VoidCallback? onConfirm;

  const TopUpFlowContent({
    super.key,
    required this.beneficiary,
    required this.options,
    required this.selectedOption,
    required this.walletBalanceFils,
    required this.beneficiaryRemainingFils,
    required this.overallRemainingFils,
    required this.quote,
    required this.isProcessing,
    required this.amountController,
    required this.onCustomAmountChanged,
    required this.isOptionEnabled,
    required this.onBack,
    required this.onSelectBeneficiary,
    required this.onSelectAmount,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final validQuote = quote?.isValid == true ? quote : null;
    return TopUpContentLayout(
      onBack: onBack,
      contentSpacing: beneficiary == null ? 16 : 12,
      child: beneficiary == null
          ? Column(
              children: [
                TopUpBeneficiarySelector(
                  beneficiary: null,
                  enabled: true,
                  onChange: onSelectBeneficiary,
                ),
                const SizedBox(height: 10),
                Text(
                  'Choose who should receive the top-up to continue.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            )
          : Column(
              children: [
                TopUpBeneficiarySelector(
                  beneficiary: beneficiary,
                  enabled: !isProcessing,
                  onChange: onSelectBeneficiary,
                ),
                const SizedBox(height: 16),
                TopUpAmountForm(
                  options: options,
                  selectedOption: selectedOption,
                  isEnabled: isOptionEnabled,
                  onSelected: isProcessing ? null : onSelectAmount,
                  amountController: amountController,
                  onCustomAmountChanged: isProcessing
                      ? null
                      : onCustomAmountChanged,
                ),
                const SizedBox(height: 12),
                TopUpFinancialInfo(
                  walletBalanceFils: walletBalanceFils,
                  beneficiaryRemainingFils: beneficiaryRemainingFils,
                  overallRemainingFils: overallRemainingFils,
                ),
                const SizedBox(height: 12),
                if (validQuote != null)
                  TopUpSummaryCard(
                    amountFils: validQuote.amountFils,
                    feeFils: validQuote.feeFils,
                    totalFils: validQuote.totalFils,
                    remainingWalletBalanceFils:
                        validQuote.remainingWalletBalanceFils,
                  ),
                if (validQuote != null) ...[
                  const SizedBox(height: 10),
                  CustomButtonWidget(
                    label:
                        'Confirm top up · ${validQuote.totalFils.toCurrency()}',
                    isLoading: isProcessing,
                    onPressed: isProcessing ? null : onConfirm,
                  ),
                ],
              ],
            ),
    );
  }
}
