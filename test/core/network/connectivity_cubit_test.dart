import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivityService extends ConnectivityService {
  final StreamController<bool> _changes = StreamController<bool>();
  bool currentStatus = true;

  _FakeConnectivityService() : super(Connectivity());

  @override
  Future<bool> get isOnline async => currentStatus;

  @override
  Stream<bool> get onStatusChanged => _changes.stream;

  void emit(bool isOnline) {
    currentStatus = isOnline;
    _changes.add(isOnline);
  }

  Future<void> dispose() => _changes.close();
}

void main() {
  test(
    'emits live offline and restored states from one subscription',
    () async {
      final service = _FakeConnectivityService();
      final cubit = ConnectivityCubit(service);
      addTearDown(() async {
        await cubit.close();
        await service.dispose();
      });

      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isOnline, isTrue);

      final offlineState = cubit.stream.firstWhere((state) => !state.isOnline);
      service.emit(false);
      await offlineState;
      expect(cubit.state.isOnline, isFalse);

      final onlineState = cubit.stream.firstWhere((state) => state.isOnline);
      service.emit(true);
      await onlineState;
      expect(cubit.state.isOnline, isTrue);
    },
  );
}
