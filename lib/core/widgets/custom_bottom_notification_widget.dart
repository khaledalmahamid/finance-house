import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

enum CustomBottomNotificationType { success, error }

/// Shows compact success and error notifications above the bottom edge.
class CustomBottomNotificationWidget extends StatelessWidget {
  final String message;
  final CustomBottomNotificationType type;

  const CustomBottomNotificationWidget({
    super.key,
    required this.message,
    this.type = CustomBottomNotificationType.error,
  });

  static void show(
    BuildContext context, {
    required String message,
    CustomBottomNotificationType type = CustomBottomNotificationType.error,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 8;
    final horizontalMargin = ((MediaQuery.sizeOf(context).width - 600) / 2)
        .clamp(16.0, 600.0);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          margin: EdgeInsets.fromLTRB(
            horizontalMargin,
            0,
            horizontalMargin,
            bottom,
          ),
          padding: EdgeInsets.zero,
          duration: const Duration(seconds: 3),
          content: CustomBottomNotificationWidget(message: message, type: type),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess = type == CustomBottomNotificationType.success;
    final color = isSuccess ? AppColors.success : AppColors.danger;
    final background = isSuccess ? AppColors.successSoft : AppColors.dangerSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
