import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the transaction history heading and optional back action.
class TransactionHistoryHeader extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback onBack;

  const TransactionHistoryHeader({
    super.key,
    required this.showBackButton,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton) ...[
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          const SizedBox(width: 4),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your activity',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
            Text(
              'Transaction history',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ],
    );
  }
}
