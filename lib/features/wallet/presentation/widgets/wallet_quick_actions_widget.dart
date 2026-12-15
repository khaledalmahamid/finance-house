import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/wallet/presentation/widgets/quick_action_card_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the wallet quick-action group.
class WalletQuickActionsWidget extends StatelessWidget {
  final VoidCallback onTopUp;
  final VoidCallback onAddBeneficiary;
  final VoidCallback onHistory;

  const WalletQuickActionsWidget({
    super.key,
    required this.onTopUp,
    required this.onAddBeneficiary,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick actions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth < AppBreakpoints.compactPhone
                ? 2
                : 3;
            final cardWidth =
                (constraints.maxWidth - ((columns - 1) * 8)) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: QuickActionCardWidget(
                    icon: Icons.add_card_outlined,
                    iconColor: AppColors.primarySoft,
                    label: 'Top up',
                    caption: 'Choose a person',
                    onTap: onTopUp,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: QuickActionCardWidget(
                    icon: Icons.person_add_alt_1_outlined,
                    iconColor: AppColors.dangerSoft,
                    label: 'Add beneficiary',
                    caption: 'Up to 5 people',
                    onTap: onAddBeneficiary,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: QuickActionCardWidget(
                    icon: Icons.history,
                    iconColor: const Color(0xFFE8EFF3),
                    label: 'History',
                    caption: 'View activity',
                    onTap: onHistory,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
