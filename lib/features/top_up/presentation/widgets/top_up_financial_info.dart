import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the current balance and remaining top-up limits.
class TopUpFinancialInfo extends StatelessWidget {
  final int? walletBalanceFils;
  final int? beneficiaryRemainingFils;
  final int? overallRemainingFils;

  const TopUpFinancialInfo({
    super.key,
    required this.walletBalanceFils,
    required this.beneficiaryRemainingFils,
    required this.overallRemainingFils,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: [
            TopUpFinancialInfoRow(
              label: 'Available balance',
              valueFils: walletBalanceFils,
              emphasized: true,
            ),
            const Divider(height: 1),
            TopUpFinancialInfoRow(
              label: 'Beneficiary remaining limit',
              valueFils: beneficiaryRemainingFils,
            ),
            const Divider(height: 1),
            TopUpFinancialInfoRow(
              label: 'Overall remaining limit',
              valueFils: overallRemainingFils,
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders one top-up financial label and value pair.
class TopUpFinancialInfoRow extends StatelessWidget {
  final String label;
  final int? valueFils;
  final bool emphasized;

  const TopUpFinancialInfoRow({
    super.key,
    required this.label,
    required this.valueFils,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          Expanded(
            child: Text(
              valueFils?.toCurrency() ?? '—',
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
}
