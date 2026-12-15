import 'package:finance_house/core/constants/app_colors.dart';
import 'package:finance_house/core/utils/app_breakpoints.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';
import 'package:material_ui/material_ui.dart';

/// Renders the shared bottom navigation bar.
class CustomBottomNavBarWidget extends StatelessWidget {
  final LandingTab selectedTab;
  final ValueChanged<LandingTab> onDestinationSelected;

  const CustomBottomNavBarWidget({
    super.key,
    required this.selectedTab,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final navigationWidth =
                constraints.maxWidth > AppBreakpoints.contentMaxWidth
                ? AppBreakpoints.contentMaxWidth
                : constraints.maxWidth;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: navigationWidth,
                  child: NavigationBar(
                    height: 76,
                    labelBehavior:
                        NavigationDestinationLabelBehavior.alwaysShow,
                    selectedIndex: selectedTab.index,
                    onDestinationSelected: (index) =>
                        onDestinationSelected(LandingTab.values[index]),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.people_outline),
                        selectedIcon: Icon(Icons.people),
                        label: 'Beneficiaries',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.history_outlined),
                        selectedIcon: Icon(Icons.history),
                        label: 'History',
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
