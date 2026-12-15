import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/network/connectivity_state.dart';

/// Exposes live connectivity status to the UI.
class ConnectivityCubit extends Cubit<ConnectivityState> {
  final ConnectivityService _connectivityService;
  late final StreamSubscription<bool> _subscription;

  ConnectivityCubit(this._connectivityService)
    : super(const ConnectivityState.online()) {
    _subscription = _connectivityService.onStatusChanged.listen(_onChanged);
    _loadCurrentStatus();
  }

  Future<void> _loadCurrentStatus() async {
    final isOnline = await _connectivityService.isOnline;
    if (!isClosed) {
      emit(state.copyWith(isOnline: isOnline));
    }
  }

  void _onChanged(bool isOnline) {
    if (!isClosed) {
      emit(state.copyWith(isOnline: isOnline));
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
