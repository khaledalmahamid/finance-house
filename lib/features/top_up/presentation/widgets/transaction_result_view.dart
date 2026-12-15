import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/utils/extensions/date_time_extension.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:finance_house/core/utils/extensions/top_up_result_status_extension.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the success, failure, or pending transaction result.
class TransactionResultView extends StatelessWidget {
  final TransactionResult result;
  final VoidCallback onDone;

  const TransactionResultView({
    super.key,
    required this.result,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final status = result.status;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: status.backgroundColor,
            shape: BoxShape.circle,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Icon(
              key: ValueKey(result.status),
              status.icon,
              size: 30,
              color: status.color,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          status.title.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: status.color),
        ),
        const SizedBox(height: 6),
        Text(
          status.descriptionFor(result.beneficiaryName),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          result.message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              children: [
                _row(
                  context,
                  'Beneficiary',
                  '${result.beneficiaryName}\n${result.beneficiaryPhoneNumber.toUaePhone()}',
                  maxLines: 3,
                ),
                _row(context, 'Reference', result.transactionId),
                _row(context, 'Date', result.createdAt.toFormattedDateTime()),
                if (!status.isPending) ...[
                  const Divider(height: 12),
                  _row(
                    context,
                    status.isSuccessful ? 'Top-up amount' : 'Attempted amount',
                    result.amountFils.toCurrency(),
                  ),
                  if (status.isSuccessful)
                    _row(
                      context,
                      'Transaction fee',
                      result.feeFils.toCurrency(),
                    ),
                  _row(
                    context,
                    status.isSuccessful ? 'Total paid' : 'Amount deducted',
                    (status.isSuccessful ? result.totalAmountFils : 0)
                        .toCurrency(),
                    strong: true,
                  ),
                ],
                _row(
                  context,
                  'Status',
                  status.label,
                  valueColor: status.color,
                  strong: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        CustomButtonWidget(label: 'Back to home', onPressed: onDone),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool strong = false,
    Color? valueColor,
    int maxLines = 2,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          flex: 2,
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              value,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              textAlign: TextAlign.right,
              style:
                  (strong
                          ? Theme.of(context).textTheme.bodyMedium
                          : Theme.of(context).textTheme.bodySmall)
                      ?.copyWith(
                        color: valueColor ?? AppColors.ink,
                        fontWeight: strong ? FontWeight.w600 : null,
                      ),
            ),
          ),
        ),
      ],
    ),
  );
}
