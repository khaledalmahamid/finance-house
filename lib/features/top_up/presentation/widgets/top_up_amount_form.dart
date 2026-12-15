import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_option_card.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the selectable top-up amount grid.
class TopUpAmountForm extends StatelessWidget {
  final List<TopUpOption> options;
  final TopUpOption? selectedOption;
  final bool Function(TopUpOption option)? isEnabled;
  final ValueChanged<TopUpOption>? onSelected;

  const TopUpAmountForm({
    super.key,
    required this.options,
    required this.selectedOption,
    required this.isEnabled,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Choose an amount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Text(
              'AED',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AppBreakpoints.amountGridColumns(
                  constraints.maxWidth,
                ),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 48,
              ),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                return TopUpOptionCard(
                  option: option,
                  selected: selectedOption == option,
                  enabled: isEnabled?.call(option) ?? true,
                  onTap: onSelected == null ? null : () => onSelected!(option),
                );
              },
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Available amounts are checked against balance and limits.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
