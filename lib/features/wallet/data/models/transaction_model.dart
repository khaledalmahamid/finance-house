import 'package:finance_house/features/wallet/domain/entities/transaction.dart';

/// Maps transaction data between JSON and the domain entity.
class TransactionModel extends Transaction {
  const TransactionModel({
    required super.id,
    required super.beneficiaryName,
    required super.beneficiaryPhoneNumber,
    required super.amountFils,
    required super.feeFils,
    required super.totalFils,
    required super.createdAt,
    required super.status,
    super.isFromCache = false,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      beneficiaryName: json['beneficiary_name'] as String,
      beneficiaryPhoneNumber: json['beneficiary_phone_number'] as String,
      amountFils: json['amount_fils'] as int,
      feeFils: json['fee_fils'] as int,
      totalFils: json['total_fils'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      status: _statusFromJson(json['status'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'beneficiary_name': beneficiaryName,
      'beneficiary_phone_number': beneficiaryPhoneNumber,
      'amount_fils': amountFils,
      'fee_fils': feeFils,
      'total_fils': totalFils,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
    };
  }

  Transaction toEntity({bool? isFromCache}) {
    return Transaction(
      id: id,
      beneficiaryName: beneficiaryName,
      beneficiaryPhoneNumber: beneficiaryPhoneNumber,
      amountFils: amountFils,
      feeFils: feeFils,
      totalFils: totalFils,
      createdAt: createdAt,
      status: status,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  static TransactionStatus _statusFromJson(String value) {
    return switch (value) {
      'successful' || 'success' => TransactionStatus.successful,
      'failed' => TransactionStatus.failed,
      'pending' => TransactionStatus.pending,
      _ => throw FormatException('Unsupported transaction status: $value'),
    };
  }
}
