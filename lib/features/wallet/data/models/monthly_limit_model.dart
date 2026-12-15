import 'package:finance_house/features/wallet/domain/entities/monthly_limit.dart';

/// Maps monthly limit data between JSON and the domain entity.
class MonthlyLimitModel extends MonthlyLimit {
  const MonthlyLimitModel({
    required super.totalLimitFils,
    required super.usedFils,
    required super.perBeneficiaryLimitFils,
    required super.currency,
    super.isFromCache = false,
  });

  factory MonthlyLimitModel.fromJson(Map<String, dynamic> json) {
    return MonthlyLimitModel(
      totalLimitFils: json['total_limit_fils'] as int,
      usedFils: json['used_fils'] as int,
      perBeneficiaryLimitFils: json['per_beneficiary_limit_fils'] as int,
      currency: json['currency'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_limit_fils': totalLimitFils,
      'used_fils': usedFils,
      'per_beneficiary_limit_fils': perBeneficiaryLimitFils,
      'currency': currency,
    };
  }

  MonthlyLimit toEntity({bool? isFromCache}) {
    return MonthlyLimit(
      totalLimitFils: totalLimitFils,
      usedFils: usedFils,
      perBeneficiaryLimitFils: perBeneficiaryLimitFils,
      currency: currency,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
