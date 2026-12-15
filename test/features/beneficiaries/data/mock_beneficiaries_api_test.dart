import 'package:dio/dio.dart';
import 'package:finance_house/core/error/exceptions.dart';
import 'package:finance_house/core/network/api_client.dart';
import 'package:finance_house/core/network/mock_api.dart';
import 'package:finance_house/features/beneficiaries/data/models/beneficiary_model.dart';
import 'package:finance_house/features/beneficiaries/data/datasources/beneficiaries_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'mock beneficiaries API preserves usage after remove and re-add',
    () async {
      final dio = Dio();
      MockApi(dio);
      final source = BeneficiariesRemoteDataSourceImpl(ApiClient(dio));

      final initial = await source.getBeneficiaries();
      final sarah = initial.first;
      await source.removeBeneficiary(sarah.id);

      final reAdded = await source.addBeneficiary(sarah);
      final refreshed = await source.getBeneficiaries();

      expect(reAdded.phoneNumber, sarah.phoneNumber);
      expect(reAdded.monthlyUsageFils, 5000);
      expect(refreshed.first.id, reAdded.id);
    },
  );

  test(
    'mock beneficiaries API enforces add validation independently',
    () async {
      final dio = Dio();
      MockApi(dio);
      final source = BeneficiariesRemoteDataSourceImpl(ApiClient(dio));

      Future<void> add({required String name, required String phone}) {
        return source.addBeneficiary(
          BeneficiaryModel(id: '', name: name, phoneNumber: phone),
        );
      }

      expect(
        () => add(name: '', phone: '+971501112233'),
        throwsA(isA<ServerException>()),
      );
      expect(
        () => add(name: 'Sarah', phone: '+971501234567'),
        throwsA(isA<ServerException>()),
      );
      expect(
        () => add(name: 'Sarah', phone: '+971401234567'),
        throwsA(isA<ServerException>()),
      );
      expect(
        () => add(name: '123456789012345678901', phone: '+971501112233'),
        throwsA(isA<ServerException>()),
      );

      await add(name: 'Person one', phone: '+971501112233');
      await add(name: 'Person two', phone: '+971501112234');
      await add(name: 'Person three', phone: '+971501112235');
      expect(
        () => add(name: 'Person four', phone: '+971501112236'),
        throwsA(isA<ServerException>()),
      );
    },
  );
}
