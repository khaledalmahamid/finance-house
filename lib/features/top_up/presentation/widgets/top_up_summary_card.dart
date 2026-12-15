import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the compact top-up payment summary.
class TopUpSummaryCard extends StatelessWidget {
  final int amountFils;
  final int feeFils;
  final int totalFils;
  final int remainingWalletBalanceFils;

  const TopUpSummaryCard({
    super.key,
    required this.amountFils,
    required this.feeFils,
    required this.totalFils,
    required this.remainingWalletBalanceFils,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primaryDeep,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction summary',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.primarySoft),
            ),
            const SizedBox(height: 6),
            TopUpSummaryRow('Top-up amount', amountFils),
            TopUpSummaryRow('Transaction fee', feeFils),
            const Divider(color: AppColors.primarySoft, height: 12),
            TopUpSummaryRow('Total to pay', totalFils, strong: true),
            TopUpSummaryRow(
              'Remaining wallet balance',
              remainingWalletBalanceFils,
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders one row in the top-up summary.
class TopUpSummaryRow extends StatelessWidget {
  final String label;
  final int valueFils;
  final bool strong;

  const TopUpSummaryRow(
    this.label,
    this.valueFils, {
    super.key,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          Expanded(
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
}
