import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Runs one application-level callback when connectivity is restored.
class ConnectivityListener extends StatelessWidget {
  final Widget child;
  final void Function(BuildContext context) onReconnected;

  const ConnectivityListener({
    super.key,
    required this.child,
    required this.onReconnected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConnectivityCubit, ConnectivityState>(
      listenWhen: (previous, current) => !previous.isOnline && current.isOnline,
      listener: (context, _) => onReconnected(context),
      child: child,
    );
  }
}
