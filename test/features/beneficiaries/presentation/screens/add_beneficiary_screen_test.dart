import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/repositories/beneficiary_repository.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/add_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/remove_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_bloc.dart';
import 'package:finance_house/features/beneficiaries/presentation/screens/add_beneficiary_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _Repository implements BeneficiaryRepository {
  Either<Failure, List<Beneficiary>> getResult = const Right([]);
  Either<Failure, Beneficiary> addResult = const Left(
    ServerFailure('Could not save beneficiary.'),
  );
  Completer<Either<Failure, Beneficiary>>? addCompleter;
  int addCalls = 0;

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() async {
    return getResult;
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(
    Beneficiary beneficiary,
  ) async {
    addCalls++;
    return addCompleter?.future ?? addResult;
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) async {
    return const Right(null);
  }
}

class _TestConnectivityService extends ConnectivityService {
  final bool online;

  _TestConnectivityService({this.online = true}) : super(Connectivity());

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return online
        ? const [ConnectivityResult.wifi]
        : const [ConnectivityResult.none];
  }
}

BeneficiariesBloc _bloc(_Repository repository) {
  return BeneficiariesBloc(
    getBeneficiaries: GetBeneficiaries(repository),
    addBeneficiary: AddBeneficiary(repository),
    removeBeneficiary: RemoveBeneficiary(repository),
  );
}

Widget _screen(_Repository repository, {bool online = true}) {
  return BlocProvider<ConnectivityCubit>(
    create: (_) => ConnectivityCubit(_TestConnectivityService(online: online)),
    child: MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider.value(
        value: _bloc(repository),
        child: const AddBeneficiaryScreen(),
      ),
    ),
  );
}

Future<void> _enterValidForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), 'Sarah');
  await tester.enterText(find.byType(TextField).at(1), '501234567');
  await tester.pump();
}

void main() {
  testWidgets('keeps save disabled when required fields are empty', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(_Repository()));
    await tester.pumpAndSettle();

    final saveButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(saveButton.onPressed, isNull);
    expect(find.text('Nickname'), findsOneWidget);
    expect(find.text('UAE mobile number'), findsOneWidget);
  });

  testWidgets('enforces nickname length and invalid phone validation', (
    tester,
  ) async {
    await tester.pumpWidget(_screen(_Repository()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      '123456789012345678901',
    );
    await tester.enterText(find.byType(TextField).at(1), '531234567');
    await tester.pump();

    expect(find.text('20/20'), findsOneWidget);
    expect(find.text('Enter a valid UAE mobile number.'), findsOneWidget);
    final saveButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(saveButton.onPressed, isNull);
  });

  testWidgets('shows loading and prevents duplicate submissions', (
    tester,
  ) async {
    final repository = _Repository()
      ..addCompleter = Completer<Either<Failure, Beneficiary>>();
    await tester.pumpWidget(_screen(repository));
    await tester.pumpAndSettle();
    await _enterValidForm(tester);

    await tester.tap(find.text('Save beneficiary'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(FilledButton));
    expect(repository.addCalls, 1);
    repository.addCompleter!.complete(
      const Right(
        Beneficiary(id: '1', name: 'Sarah', phoneNumber: '+971501234567'),
      ),
    );
  });

  testWidgets('preserves values and shows failure feedback', (tester) async {
    final repository = _Repository();
    await tester.pumpWidget(_screen(repository));
    await tester.pumpAndSettle();
    await _enterValidForm(tester);

    await tester.tap(find.text('Save beneficiary'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save beneficiary.'), findsOneWidget);
    expect(find.text('Sarah'), findsOneWidget);
    expect(find.text('501234567'), findsOneWidget);
  });

  testWidgets('navigates back after successful submission', (tester) async {
    final repository = _Repository()
      ..addResult = const Right(
        Beneficiary(id: '1', name: 'Sarah', phoneNumber: '+971501234567'),
      );
    final bloc = _bloc(repository);
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('Home')),
        ),
        GoRoute(
          path: '/add',
          builder: (context, state) => BlocProvider.value(
            value: bloc,
            child: const AddBeneficiaryScreen(),
          ),
        ),
      ],
    );
    addTearDown(() {
      bloc.close();
      router.dispose();
    });
    await tester.pumpWidget(
      BlocProvider<ConnectivityCubit>(
        create: (_) => ConnectivityCubit(_TestConnectivityService()),
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    router.push('/add');
    await tester.pumpAndSettle();
    await _enterValidForm(tester);
    await tester.tap(find.text('Save beneficiary'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });
}
