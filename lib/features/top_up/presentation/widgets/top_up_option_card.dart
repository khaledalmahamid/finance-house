import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/extensions/currency_extension.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:material_ui/material_ui.dart';

/// Renders one selectable top-up amount.
class TopUpOptionCard extends StatelessWidget {
  final TopUpOption option;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  const TopUpOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.line,
          ),
        ),
        child: Text(
          option.amountFils.toCurrency(
            includeCurrency: false,
            includeMinorUnits: false,
          ),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: selected
                ? AppColors.surface
                : enabled
                ? AppColors.primaryDeep
                : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
