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
import 'package:finance_house/features/beneficiaries/presentation/screens/beneficiaries_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Repository implements BeneficiaryRepository {
  Either<Failure, List<Beneficiary>> getResult = const Right([]);
  Either<Failure, void> removeResult = const Right(null);
  final Completer<Either<Failure, List<Beneficiary>>>? getCompleter;
  int removeCalls = 0;

  _Repository({this.getCompleter});

  @override
  Future<Either<Failure, List<Beneficiary>>> getBeneficiaries() {
    return getCompleter?.future ?? Future.value(getResult);
  }

  @override
  Future<Either<Failure, Beneficiary>> addBeneficiary(
    Beneficiary beneficiary,
  ) async {
    return Right(beneficiary);
  }

  @override
  Future<Either<Failure, void>> removeBeneficiary(String beneficiaryId) async {
    removeCalls++;
    return removeResult;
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

Widget _buildScreen(_Repository repository, {bool online = true}) {
  return BlocProvider<ConnectivityCubit>(
    create: (_) => ConnectivityCubit(_TestConnectivityService(online: online)),
    child: MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider(
        create: (_) => BeneficiariesBloc(
          getBeneficiaries: GetBeneficiaries(repository),
          addBeneficiary: AddBeneficiary(repository),
          removeBeneficiary: RemoveBeneficiary(repository),
        ),
        child: const BeneficiariesScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('shows loading while beneficiaries are being fetched', (
    tester,
  ) async {
    final completer = Completer<Either<Failure, List<Beneficiary>>>();
    await tester.pumpWidget(_buildScreen(_Repository(getCompleter: completer)));
    await tester.pump();

    expect(find.text('Loading beneficiaries…'), findsOneWidget);
    completer.complete(const Right([]));
  });

  testWidgets('shows the empty state when there are no beneficiaries', (
    tester,
  ) async {
    await tester.pumpWidget(_buildScreen(_Repository()));
    await tester.pumpAndSettle();

    expect(find.text('No beneficiaries yet'), findsOneWidget);
    expect(find.text('Add beneficiary'), findsOneWidget);
  });

  testWidgets('renders beneficiary details and usage', (tester) async {
    final repository = _Repository()
      ..getResult = const Right([
        Beneficiary(
          id: '1',
          name: 'Sarah Ahmed',
          phoneNumber: '+971501234567',
          monthlyUsageFils: 8000,
          monthlyLimitFils: 100000,
        ),
      ]);
    await tester.pumpWidget(_buildScreen(repository));
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 active'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.textContaining('Your limit: AED'), findsOneWidget);
    expect(find.text('Sarah Ahmed'), findsOneWidget);
    expect(find.text('+971 50 123 4567'), findsOneWidget);
    expect(find.text('AED 80.00'), findsOneWidget);
    expect(find.text('AED 920.00 remaining'), findsOneWidget);
  });

  testWidgets('renders the unverified AED 500 beneficiary limit', (
    tester,
  ) async {
    final repository = _Repository()
      ..getResult = const Right([
        Beneficiary(
          id: '1',
          name: 'Omar Khalid',
          phoneNumber: '+971551234567',
          monthlyLimitFils: 50000,
        ),
      ]);
    await tester.pumpWidget(_buildScreen(repository));
    await tester.pumpAndSettle();

    expect(find.text('Your limit: AED 500.00 per beneficiary'), findsOneWidget);
    expect(find.text('AED 500.00 remaining'), findsOneWidget);
  });

  testWidgets('shows the offline banner for cached beneficiaries', (
    tester,
  ) async {
    final repository = _Repository()
      ..getResult = const Right([
        Beneficiary(
          id: '1',
          name: 'Cached Sarah',
          phoneNumber: '+971501234567',
          isFromCache: true,
        ),
      ]);
    await tester.pumpWidget(_buildScreen(repository, online: false));
    await tester.pumpAndSettle();

    expect(
      find.text('You are offline. Showing your latest saved beneficiaries.'),
      findsOneWidget,
    );
  });

  testWidgets('disables adding when capacity is reached', (tester) async {
    final repository = _Repository()
      ..getResult = Right(
        List.generate(
          5,
          (index) => Beneficiary(
            id: '$index',
            name: 'Person $index',
            phoneNumber:
                '+97150$index'
                '234567',
          ),
        ),
      );
    await tester.pumpWidget(_buildScreen(repository));
    await tester.pumpAndSettle();

    final addButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(addButton.onPressed, isNull);
    expect(find.text('Maximum of 5 beneficiaries reached.'), findsOneWidget);
  });

  testWidgets('asks for confirmation before removing a beneficiary', (
    tester,
  ) async {
    final repository = _Repository()
      ..getResult = const Right([
        Beneficiary(id: '1', name: 'Sarah Ahmed', phoneNumber: '+971501234567'),
      ]);
    await tester.pumpWidget(_buildScreen(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Remove beneficiary?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Cancel'),
        matching: find.byType(OutlinedButton),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text('Remove'),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    expect(repository.removeCalls, 0);
  });
}
