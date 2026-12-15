import 'package:finance_house/features/beneficiaries/presentation/screens/beneficiaries_screen.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_state.dart';
import 'package:finance_house/features/landing/presentation/widgets/custom_bottom_nav_bar_widget.dart';
import 'package:finance_house/features/wallet/presentation/screens/transaction_history_screen.dart';
import 'package:finance_house/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts the main tabbed application experience.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  static const _screens = [
    WalletScreen(),
    BeneficiariesScreen(),
    TransactionHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final landingCubit = context.read<LandingCubit>();

    return BlocBuilder<LandingCubit, LandingState>(
      builder: (context, state) {
        return Scaffold(
          body: IndexedStack(
            index: state.selectedTab.index,
            children: _screens,
          ),
          bottomNavigationBar: CustomBottomNavBarWidget(
            selectedTab: state.selectedTab,
            onDestinationSelected: landingCubit.changeTab,
          ),
        );
      },
    );
  }
}
