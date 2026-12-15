import 'package:material_ui/material_ui.dart';

/// Renders the shared responsive dialog layout.
class CustomDialogWidget extends StatelessWidget {
  final String title;
  final Widget? content;
  final List<Widget> actions;

  const CustomDialogWidget({
    super.key,
    required this.title,
    this.content,
    this.actions = const [],
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    Widget? content,
    List<Widget> actions = const [],
  }) {
    return showDialog<T>(
      context: context,
      builder: (_) =>
          CustomDialogWidget(title: title, content: content, actions: actions),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      title: Text(title),
      content: content,
      actions: actions.isEmpty
          ? null
          : [
              Row(
                children: [
                  for (var index = 0; index < actions.length; index++) ...[
                    if (index > 0) const SizedBox(width: 10),
                    Expanded(child: actions[index]),
                  ],
                ],
              ),
            ],
    );
  }
}
