import 'package:dartz/dartz.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finance_house/core/network/connectivity_cubit.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/theme/app_theme.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';
import 'package:finance_house/features/wallet/domain/entities/transaction.dart';
import 'package:finance_house/features/wallet/domain/entities/wallet_balance.dart';
import 'package:finance_house/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_transaction_history.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:finance_house/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:finance_house/features/wallet/presentation/screens/transaction_history_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Repository implements WalletRepository {
  final List<Transaction> transactions;

  _Repository(this.transactions);

  @override
  Future<Either<Failure, WalletBalance>> getWalletBalance() async =>
      const Right(
        WalletBalance(
          balanceFils: 250000,
          currency: 'AED',
          isVerified: true,
          monthlyUsageFils: 5000,
          monthlyLimitFils: 300000,
        ),
      );

  @override
  Future<Either<Failure, MonthlyLimit>> getMonthlyLimits() async => const Right(
    MonthlyLimit(
      totalLimitFils: 300000,
      usedFils: 5000,
      perBeneficiaryLimitFils: 100000,
      currency: 'AED',
    ),
  );

  @override
  Future<Either<Failure, List<Transaction>>> getTransactionHistory() async =>
      Right(transactions);
}

class _TestConnectivityService extends ConnectivityService {
  _TestConnectivityService() : super(Connectivity());

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return const [ConnectivityResult.wifi];
  }
}

Widget _buildScreen(List<Transaction> transactions) {
  final repository = _Repository(transactions);
  return BlocProvider<ConnectivityCubit>(
    create: (_) => ConnectivityCubit(_TestConnectivityService()),
    child: MaterialApp(
      theme: AppTheme.light,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<LandingCubit>(create: (_) => LandingCubit()),
          BlocProvider<WalletBloc>(
            create: (_) => WalletBloc(
              getWalletBalance: GetWalletBalance(repository),
              getMonthlyLimits: GetMonthlyLimits(repository),
              getTransactionHistory: GetTransactionHistory(repository),
            ),
          ),
        ],
        child: const TransactionHistoryScreen(),
      ),
    ),
  );
}

final _transactions = [
  Transaction(
    id: '1',
    beneficiaryName: 'Sarah Ahmed',
    beneficiaryPhoneNumber: '+971501234567',
    amountFils: 5000,
    feeFils: 300,
    totalFils: 5300,
    createdAt: DateTime.utc(2024, 9, 18, 10, 24),
    status: TransactionStatus.successful,
  ),
  Transaction(
    id: '2',
    beneficiaryName: 'A very long beneficiary name for testing',
    beneficiaryPhoneNumber: '+971559871234',
    amountFils: 3000,
    feeFils: 300,
    totalFils: 3300,
    createdAt: DateTime.utc(2024, 9, 17, 9),
    status: TransactionStatus.failed,
  ),
  Transaction(
    id: '3',
    beneficiaryName: 'Mohammed Khan',
    beneficiaryPhoneNumber: '+971559871234',
    amountFils: 2000,
    feeFils: 300,
    totalFils: 2300,
    createdAt: DateTime.utc(2024, 9, 16, 9),
    status: TransactionStatus.pending,
  ),
];

void main() {
  testWidgets('renders grouped transactions and keeps pending under All', (
    tester,
  ) async {
    await tester.pumpWidget(_buildScreen(_transactions));
    await tester.pumpAndSettle();

    expect(find.text('Transaction history'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(find.text('September 2024'), findsOneWidget);
    expect(find.text('Sarah Ahmed'), findsOneWidget);
    expect(find.textContaining('AED 53.00'), findsOneWidget);
    expect(find.textContaining('Pending'), findsOneWidget);
    expect(find.textContaining('no deduction'), findsWidgets);
  });

  testWidgets('filters successful and failed transactions independently', (
    tester,
  ) async {
    await tester.pumpWidget(_buildScreen(_transactions));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Successful 1'));
    await tester.pump();
    expect(find.text('Sarah Ahmed'), findsOneWidget);
    expect(find.text('Mohammed Khan'), findsNothing);

    await tester.tap(find.text('Failed 1'));
    await tester.pump();
    expect(find.textContaining('long beneficiary'), findsOneWidget);
    expect(find.text('Sarah Ahmed'), findsNothing);
  });
}
