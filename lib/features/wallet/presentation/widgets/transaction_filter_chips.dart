import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:material_ui/material_ui.dart';

enum TransactionFilter { all, successful, failed }

/// Renders transaction history filters and counts.
class TransactionFilterChips extends StatelessWidget {
  final TransactionFilter selected;
  final ValueChanged<TransactionFilter> onSelected;
  final List<Transaction> transactions;

  const TransactionFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    final counts = {
      TransactionFilter.all: transactions.length,
      TransactionFilter.successful: transactions
          .where((item) => item.status == TransactionStatus.successful)
          .length,
      TransactionFilter.failed: transactions
          .where((item) => item.status == TransactionStatus.failed)
          .length,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: TransactionFilter.values.map((filter) {
          final isSelected = filter == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text('${_label(filter)} ${counts[filter]}'),
              selected: isSelected,
              onSelected: (_) => onSelected(filter),
              selectedColor: AppColors.primarySoft,
              backgroundColor: AppColors.surface,
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.line,
              ),
              labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isSelected ? AppColors.primary : AppColors.primaryDeep,
              ),
              showCheckmark: false,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(TransactionFilter filter) {
    return switch (filter) {
      TransactionFilter.all => 'All',
      TransactionFilter.successful => 'Successful',
      TransactionFilter.failed => 'Failed',
    };
  }
}
