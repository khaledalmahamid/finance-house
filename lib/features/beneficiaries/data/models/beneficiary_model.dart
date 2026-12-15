import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';

/// Maps beneficiary data between JSON and the domain entity.
class BeneficiaryModel extends Beneficiary {
  const BeneficiaryModel({
    required super.id,
    required super.name,
    required super.phoneNumber,
    super.monthlyUsageFils,
    super.monthlyLimitFils,
    super.isFromCache,
  });

  factory BeneficiaryModel.fromJson(Map<String, dynamic> json) {
    return BeneficiaryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      monthlyUsageFils: json['monthly_usage_fils'] as int? ?? 0,
      monthlyLimitFils: json['monthly_limit_fils'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'monthly_usage_fils': monthlyUsageFils,
      'monthly_limit_fils': monthlyLimitFils,
    };
  }

  Beneficiary toEntity({bool? isFromCache}) {
    return Beneficiary(
      id: id,
      name: name,
      phoneNumber: phoneNumber,
      monthlyUsageFils: monthlyUsageFils,
      monthlyLimitFils: monthlyLimitFils,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
