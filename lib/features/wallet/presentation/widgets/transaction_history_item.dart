import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/presentation/widgets/transaction_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Renders one transaction with an optional month heading.
class TransactionHistoryItem extends StatelessWidget {
  final Transaction transaction;
  final String? monthTitle;

  const TransactionHistoryItem({
    super.key,
    required this.transaction,
    this.monthTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (monthTitle != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              monthTitle!,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
        TransactionTile(transaction: transaction),
      ],
    );
  }
}
