import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/widgets/connectivity_listener.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeConnectivityService extends ConnectivityService {
  final StreamController<bool> _changes = StreamController<bool>();

  _FakeConnectivityService() : super(Connectivity());

  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => _changes.stream;

  void emit(bool isOnline) => _changes.add(isOnline);

  Future<void> dispose() => _changes.close();
}

void main() {
  testWidgets('runs reconnection handling once per offline-to-online change', (
    tester,
  ) async {
    final service = _FakeConnectivityService();
    final cubit = ConnectivityCubit(service);
    var reconnectionCount = 0;
    addTearDown(() async {
      await cubit.close();
      await service.dispose();
    });

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: ConnectivityListener(
            onReconnected: (_) => reconnectionCount++,
            child: const SizedBox(),
          ),
        ),
      ),
    );
    await tester.pump();

    service.emit(false);
    await tester.pump();
    service.emit(true);
    await tester.pump();
    service.emit(true);
    await tester.pump();

    expect(reconnectionCount, 1);

    service.emit(false);
    await tester.pump();
    service.emit(true);
    await tester.pump();

    expect(reconnectionCount, 2);
  });
}
