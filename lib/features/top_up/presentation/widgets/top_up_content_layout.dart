import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/core/widgets/custom_connectivity_banner_widget.dart';
import 'package:finance_house/features/top_up/presentation/widgets/top_up_header_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Provides the shared responsive scroll layout for top-up states.
class TopUpContentLayout extends StatelessWidget {
  final VoidCallback onBack;
  final double contentSpacing;
  final Widget child;

  const TopUpContentLayout({
    super.key,
    required this.onBack,
    required this.contentSpacing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = AppBreakpoints.horizontalPadding(
      MediaQuery.sizeOf(context).width,
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            4,
            horizontalPadding,
            24,
          ),
          children: [
            TopUpHeaderWidget(onBack: onBack),
            const CustomConnectivityBannerWidget(
              message: 'You are offline. You can prepare the top-up safely.',
              padding: EdgeInsets.only(top: 12),
            ),
            SizedBox(height: contentSpacing),
            child,
          ],
        ),
      ),
    );
  }
}
