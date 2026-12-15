import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the beneficiary heading, capacity, and add action.
class BeneficiariesHeaderWidget extends StatelessWidget {
  final int count;
  final int maximum;
  final int monthlyLimitFils;
  final VoidCallback? onAdd;

  const BeneficiariesHeaderWidget({
    super.key,
    required this.count,
    required this.maximum,
    required this.monthlyLimitFils,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final isFull = count >= maximum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your saved people',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 3),
        Text('Beneficiaries', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final countText = Text(
              '$count of $maximum active',
              style: Theme.of(context).textTheme.titleMedium,
            );
            final indicator = _CapacityIndicator(
              count: count,
              maximum: maximum,
            );
            if (constraints.maxWidth < 300) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [countText, const SizedBox(height: 8), indicator],
              );
            }
            return Row(
              children: [
                Expanded(child: countText),
                indicator,
              ],
            );
          },
        ),
        const SizedBox(height: 7),
        Text(
          'Your limit: ${monthlyLimitFils.toCurrency()} per beneficiary',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        CustomButtonWidget(
          width: double.infinity,
          label: 'Add beneficiary',
          leadingIcon: Icons.add,
          onPressed: isFull ? null : onAdd,
        ),
        if (isFull) ...[
          const SizedBox(height: 6),
          Text(
            'Maximum of $maximum beneficiaries reached.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

/// Renders the beneficiary capacity segments.
class _CapacityIndicator extends StatelessWidget {
  final int count;
  final int maximum;

  const _CapacityIndicator({required this.count, required this.maximum});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count of $maximum beneficiaries active',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          maximum,
          (index) => Container(
            width: 18,
            height: 5,
            margin: EdgeInsets.only(left: index == 0 ? 0 : 4),
            decoration: BoxDecoration(
              color: index < count ? AppColors.primary : AppColors.line,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}
