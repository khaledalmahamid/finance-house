import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/widgets/custom_button_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a reusable empty-content state.
class CustomEmptyWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const CustomEmptyWidget({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final showAction = actionLabel != null && onAction != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
            if (showAction) ...[
              const SizedBox(height: 16),
              CustomButtonWidget(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
