import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:finance_house/core/widgets/custom_status_banner_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an animated offline banner using the shared connectivity state.
class CustomConnectivityBannerWidget extends StatelessWidget {
  final String message;
  final EdgeInsetsGeometry padding;

  const CustomConnectivityBannerWidget({
    super.key,
    required this.message,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<ConnectivityCubit, ConnectivityState, bool>(
      selector: (state) => state.isOnline,
      builder: (context, isOnline) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: isOnline
            ? const SizedBox(key: ValueKey('connectivity-online'), height: 0)
            : Padding(
                key: const ValueKey('connectivity-offline'),
                padding: padding,
                child: CustomStatusBannerWidget(
                  icon: Icons.cloud_off_outlined,
                  message: message,
                ),
              ),
      ),
    );
  }
}
