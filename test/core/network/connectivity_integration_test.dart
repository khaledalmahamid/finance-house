import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/network/dio_client.dart';
import 'package:finance_house/core/network/mock_api.dart';
import 'package:finance_house/core/models/paginated_result.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_local_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_remote_datasource.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/beneficiaries/data/repositories/beneficiary_repository_impl.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_local_datasource.dart';
import 'package:finance_house/features/top_up/data/datasources/top_up_remote_datasource.dart';
import 'package:finance_house/features/top_up/data/models/top_up_option_model.dart';
import 'package:finance_house/features/top_up/data/models/transaction_result_model.dart';
import 'package:finance_house/features/top_up/data/repositories/top_up_repository_impl.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:finance_house/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:finance_house/features/wallet/data/models/monthly_limit_model.dart';
import 'package:finance_house/features/wallet/data/models/transaction_model.dart';
import 'package:finance_house/features/wallet/data/models/wallet_balance_model.dart';
import 'package:finance_house/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivityService extends ConnectivityService {
  List<ConnectivityResult> status;

  _FakeConnectivityService(this.status) : super(Connectivity());

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => status;
}

class _WalletCache implements WalletLocalDataSource {
  @override
  Future<WalletBalanceModel> getCachedWalletBalance() async =>
      const WalletBalanceModel(
        balanceFils: 250000,
        currency: 'AED',
        isVerified: true,
        monthlyUsageFils: 5000,
        monthlyLimitFils: 300000,
      );

  @override
  Future<MonthlyLimitModel> getCachedMonthlyLimits() async =>
      const MonthlyLimitModel(
        totalLimitFils: 300000,
        usedFils: 5000,
        perBeneficiaryLimitFils: 100000,
        currency: 'AED',
      );

  @override
  Future<List<TransactionModel>> getCachedTransactionHistory() async =>
      const [];

  @override
  Future<PaginatedResult<TransactionModel>> getCachedTransactionHistoryPage({
    required int page,
    required int limit,
  }) async {
    return const PaginatedResult<TransactionModel>(
      items: [],
      currentPage: 1,
      hasMore: false,
    );
  }

  @override
  Future<void> cacheWalletBalance(WalletBalanceModel balance) async {}

  @override
  Future<void> cacheMonthlyLimits(MonthlyLimitModel limits) async {}

  @override
  Future<void> cacheTransactionHistory(
    List<TransactionModel> transactions,
  ) async {}

  @override
  Future<void> cacheTransactionHistoryPage(
    PaginatedResult<TransactionModel> page,
  ) async {}
}

class _BeneficiaryCache implements BeneficiariesLocalDataSource {
  @override
  Future<List<BeneficiaryModel>> getCachedBeneficiaries() async => const [
    BeneficiaryModel(
      id: 'beneficiary-sarah',
      name: 'Sarah Ahmed',
      phoneNumber: '+971501234567',
      isFromCache: true,
    ),
  ];

  @override
  Future<void> cacheBeneficiaries(List<BeneficiaryModel> beneficiaries) async {}

  @override
  Future<void> removeCachedBeneficiary(String beneficiaryId) async {}
}

class _TopUpCache implements TopUpLocalDataSource {
  @override
  Future<List<TopUpOptionModel>> getCachedTopUpOptions() async => const [];

  @override
  Future<void> cacheTopUpOptions(List<TopUpOptionModel> options) async {}

  @override
  Future<void> cacheTransactionResult(TransactionResultModel result) async {}
}

void main() {
  test(
    'blocks mock requests offline and resumes after connectivity returns',
    () async {
      final connectivity = _FakeConnectivityService([ConnectivityResult.none]);
      final dio = DioClient(connectivity).instance;
      MockApi(dio);
      final client = ApiClient(dio);

      await expectLater(
        client.get<Map<String, dynamic>>('/mock/health'),
        throwsA(
          isA<DioException>().having(
            (error) => error.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );

      connectivity.status = [ConnectivityResult.wifi];
      final response = await client.get<Map<String, dynamic>>('/mock/health');

      expect(response.statusCode, 200);
      expect(response.data?['status'], 'ok');
    },
  );

  test('uses read cache offline and rejects remote mutations', () async {
    final connectivity = _FakeConnectivityService([ConnectivityResult.none]);
    final dio = DioClient(connectivity).instance;
    MockApi(dio);
    final client = ApiClient(dio);

    final walletRepository = WalletRepositoryImpl(
      remoteDataSource: WalletRemoteDataSourceImpl(client),
      localDataSource: _WalletCache(),
    );
    final cachedBalance = await walletRepository.getWalletBalance();
    expect(cachedBalance.isRight(), isTrue);
    cachedBalance.fold(
      (_) => fail('Expected cached wallet data.'),
      (balance) => expect(balance.isFromCache, isTrue),
    );

    final beneficiariesRepository = BeneficiaryRepositoryImpl(
      remoteDataSource: BeneficiariesRemoteDataSourceImpl(client),
      localDataSource: _BeneficiaryCache(),
    );
    final addResult = await beneficiariesRepository.addBeneficiary(
      const BeneficiaryModel(
        id: '',
        name: 'New person',
        phoneNumber: '+971501112233',
      ),
    );
    final removeResult = await beneficiariesRepository.removeBeneficiary(
      'beneficiary-sarah',
    );

    final topUpRepository = TopUpRepositoryImpl(
      remoteDataSource: TopUpRemoteDataSourceImpl(client),
      localDataSource: _TopUpCache(),
    );
    final topUpResult = await topUpRepository.performTopUp(
      beneficiaryId: 'beneficiary-sarah',
      amountFils: 5000,
      optionId: 'top-up-5000',
    );

    expect(addResult.isLeft(), isTrue);
    expect(removeResult.isLeft(), isTrue);
    expect(topUpResult.isLeft(), isTrue);
  });
}
