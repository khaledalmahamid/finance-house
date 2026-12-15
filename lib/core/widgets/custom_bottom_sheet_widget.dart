import 'package:finance_house/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Presents responsive, scrollable modal bottom-sheet content.
class CustomBottomSheetWidget extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? child;
  final List<Widget> actions;
  final double maxHeightFactor;

  const CustomBottomSheetWidget({
    super.key,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.maxHeightFactor = 0.65,
    this.child,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    String? subtitle,
    Widget? child,
    List<Widget> actions = const [],
    double maxHeightFactor = 0.65,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      builder: (_) => CustomBottomSheetWidget(
        title: title,
        subtitle: subtitle,
        actions: actions,
        maxHeightFactor: maxHeightFactor,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contentChildren = <Widget>[
      if (title != null)
        Text(title!, style: Theme.of(context).textTheme.titleLarge),
      if (title != null && subtitle != null) const SizedBox(height: 4),
      if (subtitle != null)
        Text(
          subtitle!,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.muted),
        ),
      if ((title != null || subtitle != null) && child != null)
        const SizedBox(height: 12),
    ];
    if (child != null) {
      contentChildren.add(child!);
    }
    if (actions.isNotEmpty) {
      contentChildren
        ..add(const SizedBox(height: 12))
        ..add(
          Row(
            children: [
              for (var index = 0; index < actions.length; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: actions[index]),
              ],
            ],
          ),
        );
    }
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: contentChildren,
    );
    final height = MediaQuery.sizeOf(context).height;

    if (height < 600) {
      return SizedBox(
        height: height * maxHeightFactor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: content,
        ),
      );
    }

    return Padding(padding: const EdgeInsets.all(24), child: content);
  }
}
