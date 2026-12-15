import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

enum CustomButtonVariant { primary, secondary, text }

/// Renders the shared application button variants.
class CustomButtonWidget extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final CustomButtonVariant variant;
  final IconData? leadingIcon;
  final bool isLoading;
  final double width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  const CustomButtonWidget({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = CustomButtonVariant.primary,
    this.leadingIcon,
    this.isLoading = false,
    this.width = double.infinity,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonChild = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _loadingColor,
            ),
          )
        : _buildButtonContent();

    final button = switch (variant) {
      CustomButtonVariant.primary => FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: _buttonStyle,
        child: buttonChild,
      ),
      CustomButtonVariant.secondary => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: _buttonStyle,
        child: buttonChild,
      ),
      CustomButtonVariant.text => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: _buttonStyle,
        child: buttonChild,
      ),
    };

    return SizedBox(width: width, child: button);
  }

  Color get _loadingColor {
    if (foregroundColor != null) {
      return foregroundColor!;
    }
    return switch (variant) {
      CustomButtonVariant.primary => AppColors.surface,
      CustomButtonVariant.secondary => AppColors.primaryDeep,
      CustomButtonVariant.text => AppColors.primary,
    };
  }

  ButtonStyle? get _buttonStyle {
    if (backgroundColor == null &&
        foregroundColor == null &&
        borderColor == null) {
      return null;
    }
    return ButtonStyle(
      backgroundColor: backgroundColor == null
          ? null
          : WidgetStatePropertyAll(backgroundColor),
      foregroundColor: foregroundColor == null
          ? null
          : WidgetStatePropertyAll(foregroundColor),
      side: borderColor == null
          ? null
          : WidgetStatePropertyAll(BorderSide(color: borderColor!)),
    );
  }

  Widget _buildButtonContent() {
    if (leadingIcon == null) {
      return Text(label);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(leadingIcon, size: 18),
        const SizedBox(width: 7),
        Text(label),
      ],
    );
  }
}
