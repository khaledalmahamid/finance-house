import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the top-up route header.
class TopUpHeaderWidget extends StatelessWidget {
  final VoidCallback onBack;

  const TopUpHeaderWidget({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top-up flow',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted),
            ),
            Text('Top up', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ],
    );
  }
}
