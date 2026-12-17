import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:finance_house/core/network/api_endpoints.dart';
import 'package:finance_house/core/utils/extensions/phone_number_extension.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

enum MockUserType { verified, unverified }

enum MockTopUpOutcome { successful, failed, pending }

/// Provides the in-process HTTP mock API and mutable fixture state.
class MockApi {
  static const _responseDelay = Duration(milliseconds: 200);
  static const _maximumBeneficiaries = 5;
  static const _maximumNicknameLength = 20;
  static const _minimumCustomTopUpFils = 500;
  static const _maximumCustomTopUpFils = 10000;
  static const _overallLimitFils = 300000;
  static const _verifiedPerBeneficiaryLimitFils = 100000;
  static const _unverifiedPerBeneficiaryLimitFils = 50000;
  static const _initialBeneficiaries = [
    {
      'id': 'beneficiary-sarah',
      'name': 'Sarah Ahmed',
      'phone_number': '+971501234567',
      'monthly_usage_fils': 5000,
      'monthly_limit_fils': 100000,
    },
    {
      'id': 'beneficiary-mohammed',
      'name': 'Mohammed Khan',
      'phone_number': '+971559871234',
      'monthly_usage_fils': 0,
      'monthly_limit_fils': 100000,
    },
  ];
  static const _initialTransactions = [
    {
      'id': 'FH-240918-8041',
      'beneficiary_name': 'Sarah Ahmed',
      'beneficiary_phone_number': '+971 50 123 4567',
      'amount_fils': 5000,
      'fee_fils': 300,
      'total_fils': 5300,
      'created_at': '2024-09-18T10:24:00Z',
      'status': 'successful',
    },
    {
      'id': 'FH-240917-2198',
      'beneficiary_name': 'Omar Khalid',
      'beneficiary_phone_number': '+971 55 987 6543',
      'amount_fils': 2000,
      'fee_fils': 300,
      'total_fils': 2300,
      'created_at': '2024-09-17T15:42:00Z',
      'status': 'failed',
    },
  ];

  final List<Map<String, dynamic>> _beneficiaries;
  final Map<String, int> _usageByPhone;
  final MockUserType userType;
  final MockTopUpOutcome topUpOutcome;
  final DateTime Function() _clock;
  final List<Map<String, dynamic>> _transactions;
  static const _feeFils = 300;
  static const _topUpAmountsFils = [500, 1000, 2000, 3000, 5000, 7500, 10000];
  int _walletBalanceFils = 250000;
  int _overallUsageFils = 5000;
  int _nextBeneficiaryId = 1;
  int _nextTransactionId = 9000;
  bool _topUpInProgress = false;
  late String _usagePeriodKey;

  MockApi(
    Dio dio, {
    this.userType = MockUserType.verified,
    this.topUpOutcome = MockTopUpOutcome.successful,
    List<Map<String, dynamic>>? initialTransactions,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _beneficiaries = _initialBeneficiaries
           .map(Map<String, dynamic>.from)
           .toList(),
       _transactions = (initialTransactions ?? _initialTransactions)
           .map(Map<String, dynamic>.from)
           .toList(),
       _usageByPhone = {'+971501234567': 5000, '+971559871234': 0} {
    final limitFils = _perBeneficiaryLimitFils;
    for (final beneficiary in _beneficiaries) {
      beneficiary['monthly_limit_fils'] = limitFils;
    }
    _usagePeriodKey = _periodKey(_clock());
    final adapter = DioAdapter(dio: dio);

    adapter.onGet(
      ApiEndpoints.mockHealth,
      (server) => server.reply(200, const <String, String>{
        'status': 'ok',
        'message': 'Mock response',
      }, delay: _responseDelay),
    );

    adapter.onGet(ApiEndpoints.walletBalance, (server) {
      server.replyCallback(200, (_) {
        _resetUsageIfNeeded();
        return <String, dynamic>{
          'balance_fils': _walletBalanceFils,
          'currency': 'AED',
          'is_verified': userType == MockUserType.verified,
          'monthly_usage_fils': _overallUsageFils,
          'monthly_limit_fils': _overallLimitFils,
        };
      }, delay: _responseDelay);
    });

    adapter.onGet(ApiEndpoints.walletMonthlyLimits, (server) {
      server.replyCallback(200, (_) {
        _resetUsageIfNeeded();
        return <String, dynamic>{
          'total_limit_fils': _overallLimitFils,
          'used_fils': _overallUsageFils,
          'per_beneficiary_limit_fils': _perBeneficiaryLimitFils,
          'verified_per_beneficiary_limit_fils':
              _verifiedPerBeneficiaryLimitFils,
          'unverified_per_beneficiary_limit_fils':
              _unverifiedPerBeneficiaryLimitFils,
          'currency': 'AED',
        };
      }, delay: _responseDelay);
    });

    adapter.onGet(ApiEndpoints.walletTransactions, (server) {
      server.replyCallback(200, (options) {
        _resetUsageIfNeeded();
        final page = _positiveInt(options.queryParameters['page'], fallback: 1);
        final limit = _positiveInt(
          options.queryParameters['limit'],
          fallback: ApiEndpoints.defaultPageSize,
        );
        final sortedTransactions =
            _transactions.map(Map<String, dynamic>.from).toList()..sort((
              first,
              second,
            ) {
              final firstDate = DateTime.parse(first['created_at'] as String);
              final secondDate = DateTime.parse(second['created_at'] as String);
              return secondDate.compareTo(firstDate);
            });
        final start = (page - 1) * limit;
        final end = start >= sortedTransactions.length
            ? start
            : (start + limit < sortedTransactions.length
                  ? start + limit
                  : sortedTransactions.length);
        final items = start >= sortedTransactions.length
            ? <Map<String, dynamic>>[]
            : sortedTransactions.sublist(start, end);
        return <String, dynamic>{
          'items': items,
          'current_page': page,
          'has_more': end < sortedTransactions.length,
        };
      }, delay: _responseDelay);
    });

    adapter.onGet(
      ApiEndpoints.topUpOptions,
      (server) => server.reply(
        200,
        _topUpAmountsFils
            .map(
              (amountFils) => {
                'id': 'top-up-$amountFils',
                'label': 'AED ${amountFils ~/ 100}',
                'amount_fils': amountFils,
              },
            )
            .toList(),
        delay: _responseDelay,
      ),
    );

    adapter.onPost(ApiEndpoints.topUp, (server) {
      server.replyCallback(200, (options) {
        final rawData = options.data;
        final data = rawData is String
            ? Map<String, dynamic>.from(jsonDecode(rawData) as Map)
            : Map<String, dynamic>.from(rawData as Map);
        final result = _performTopUp(data);
        return result;
      }, delay: _responseDelay);
    }, data: Matchers.any);

    adapter.onGet(ApiEndpoints.beneficiaries, (server) {
      server.replyCallback(200, (_) {
        _resetUsageIfNeeded();
        return _beneficiaries.map(Map<String, dynamic>.from).toList();
      }, delay: _responseDelay);
    });

    adapter.onPost(ApiEndpoints.beneficiaries, (server) {
      server.replyCallback(201, (options) {
        _resetUsageIfNeeded();
        final rawData = options.data;
        final data = rawData is String
            ? Map<String, dynamic>.from(jsonDecode(rawData) as Map)
            : Map<String, dynamic>.from(rawData as Map);
        final name = data['name'] as String? ?? '';
        final normalizedPhone = (data['phone_number'] as String? ?? '')
            .toNormalizedUaePhone();
        if (name.trim().isEmpty) {
          throw const FormatException('Nickname is required.');
        }
        if (name.trim().length > _maximumNicknameLength) {
          throw const FormatException(
            'Nickname must be 20 characters or fewer.',
          );
        }
        if (normalizedPhone == null) {
          throw const FormatException('Enter a valid UAE mobile number.');
        }
        if (_beneficiaries.length >= _maximumBeneficiaries) {
          throw const FormatException('You can add up to five beneficiaries.');
        }
        if (_beneficiaries.any(
          (item) => item['phone_number'] == normalizedPhone,
        )) {
          throw const FormatException('This mobile number is already active.');
        }
        final phoneNumber = normalizedPhone;

        final beneficiary = <String, dynamic>{
          'id': 'beneficiary-${_nextBeneficiaryId++}',
          'name': name.trim(),
          'phone_number': phoneNumber,
          'monthly_usage_fils': _usageByPhone[phoneNumber] ?? 0,
          'monthly_limit_fils': _perBeneficiaryLimitFils,
        };
        _usageByPhone[phoneNumber] = beneficiary['monthly_usage_fils'] as int;
        _beneficiaries.insert(0, beneficiary);
        return beneficiary;
      }, delay: _responseDelay);
    }, data: Matchers.any);

    adapter.onDelete(RegExp(r'/beneficiaries/[^/]+'), (server) {
      server.replyCallback(204, (options) {
        final path = options.path;
        final beneficiaryId = path.substring(path.lastIndexOf('/') + 1);
        final index = _beneficiaries.indexWhere(
          (item) => item['id'] == beneficiaryId,
        );
        if (index == -1) {
          throw StateError('Beneficiary not found.');
        }
        _beneficiaries.removeAt(index);
        return null;
      }, delay: _responseDelay);
    });
  }

  Map<String, dynamic> _performTopUp(Map<String, dynamic> data) {
    _resetUsageIfNeeded();
    final beneficiaryId = data['beneficiary_id'] as String?;
    final rawAmountFils = data['amount_fils'];
    final amountFils = rawAmountFils is int ? rawAmountFils : null;
    final rawOptionId = data['option_id'];
    final optionId = rawOptionId is String ? rawOptionId : null;
    final hasInvalidOptionId = rawOptionId != null && rawOptionId is! String;
    final now = _clock().toUtc();
    final transactionId =
        'FH-${now.year % 100}${now.month.toString().padLeft(2, '0')}'
        '-${_nextTransactionId++}';
    Map<String, dynamic> failure(String message) => {
      'transaction_id': transactionId,
      'status': 'failed',
      'message': message,
      'beneficiary_name': '',
      'beneficiary_phone_number': '',
      'amount_fils': amountFils ?? 0,
      'fee_fils': _feeFils,
      'total_fils': (amountFils ?? 0) + _feeFils,
      'created_at': now.toIso8601String(),
    };
    if (_topUpInProgress) return failure('A top-up is already processing.');
    if (beneficiaryId == null ||
        amountFils == null ||
        amountFils <= 0 ||
        hasInvalidOptionId) {
      return failure('Please select a beneficiary and amount.');
    }
    if (optionId != null) {
      if (!_topUpAmountsFils.contains(amountFils) ||
          optionId != 'top-up-$amountFils') {
        return failure('The selected top-up amount is not available.');
      }
    } else if (amountFils < _minimumCustomTopUpFils ||
        amountFils > _maximumCustomTopUpFils ||
        amountFils % 100 != 0) {
      return failure(
        'Custom top-up amounts must be whole AED values from 5 to 100.',
      );
    }
    final index = _beneficiaries.indexWhere(
      (item) => item['id'] == beneficiaryId,
    );
    if (index == -1) return failure('This beneficiary is no longer active.');
    final beneficiary = _beneficiaries[index];
    final usageFils = beneficiary['monthly_usage_fils'] as int? ?? 0;
    final limitFils = beneficiary['monthly_limit_fils'] as int? ?? 100000;
    if (_walletBalanceFils < amountFils + _feeFils) {
      return failure('Your wallet balance is insufficient for this top-up.');
    }
    if (usageFils + amountFils > limitFils) {
      return failure('This amount exceeds the beneficiary allowance.');
    }
    if (_overallUsageFils + amountFils > _overallLimitFils) {
      return failure('This amount exceeds the overall monthly allowance.');
    }
    if (topUpOutcome != MockTopUpOutcome.successful) {
      final isPending = topUpOutcome == MockTopUpOutcome.pending;
      final result = {
        'transaction_id': transactionId,
        'status': isPending ? 'pending' : 'failed',
        'message': isPending
            ? 'The transaction is still being verified.'
            : 'The top-up was declined by the server.',
        'beneficiary_name': beneficiary['name'],
        'beneficiary_phone_number': beneficiary['phone_number'],
        'amount_fils': amountFils,
        'fee_fils': _feeFils,
        'total_fils': amountFils + _feeFils,
        'created_at': now.toIso8601String(),
      };
      if (isPending) {
        _transactions.insert(0, {
          'id': transactionId,
          'beneficiary_name': beneficiary['name'],
          'beneficiary_phone_number': beneficiary['phone_number'],
          'amount_fils': amountFils,
          'fee_fils': _feeFils,
          'total_fils': amountFils + _feeFils,
          'created_at': now.toIso8601String(),
          'status': 'pending',
        });
      }
      return result;
    }
    _topUpInProgress = true;
    _walletBalanceFils -= amountFils + _feeFils;
    beneficiary['monthly_usage_fils'] = usageFils + amountFils;
    _usageByPhone[beneficiary['phone_number'] as String] =
        usageFils + amountFils;
    _overallUsageFils += amountFils;
    final result = {
      'transaction_id': transactionId,
      'status': 'successful',
      'message': 'Top-up completed successfully.',
      'beneficiary_name': beneficiary['name'],
      'beneficiary_phone_number': beneficiary['phone_number'],
      'amount_fils': amountFils,
      'fee_fils': _feeFils,
      'total_fils': amountFils + _feeFils,
      'created_at': now.toIso8601String(),
    };
    _transactions.insert(0, {
      'id': transactionId,
      'beneficiary_name': beneficiary['name'],
      'beneficiary_phone_number': beneficiary['phone_number'],
      'amount_fils': amountFils,
      'fee_fils': _feeFils,
      'total_fils': amountFils + _feeFils,
      'created_at': now.toIso8601String(),
      'status': 'successful',
    });
    _topUpInProgress = false;
    return result;
  }

  int get _perBeneficiaryLimitFils => userType == MockUserType.verified
      ? _verifiedPerBeneficiaryLimitFils
      : _unverifiedPerBeneficiaryLimitFils;

  int _positiveInt(Object? value, {required int fallback}) {
    final parsed = value is int ? value : int.tryParse('$value');
    return parsed != null && parsed > 0 ? parsed : fallback;
  }

  String _periodKey(DateTime dateTime) {
    final uaeDate = dateTime.toUtc().add(const Duration(hours: 4));
    return '${uaeDate.year}-${uaeDate.month}';
  }

  void _resetUsageIfNeeded() {
    final currentPeriodKey = _periodKey(_clock());
    if (currentPeriodKey == _usagePeriodKey) {
      return;
    }
    _usagePeriodKey = currentPeriodKey;
    _overallUsageFils = 0;
    for (final beneficiary in _beneficiaries) {
      final phoneNumber = beneficiary['phone_number'] as String;
      beneficiary['monthly_usage_fils'] = 0;
      _usageByPhone[phoneNumber] = 0;
    }
  }
}
