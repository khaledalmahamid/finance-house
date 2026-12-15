import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';

/// Maps transaction result data between JSON and the domain entity.
class TransactionResultModel extends TransactionResult {
  const TransactionResultModel({
    required super.transactionId,
    required super.status,
    required super.message,
    required super.beneficiaryName,
    required super.beneficiaryPhoneNumber,
    required super.amountFils,
    required super.feeFils,
    required super.totalFils,
    required super.createdAt,
  });

  factory TransactionResultModel.fromJson(Map<String, dynamic> json) {
    final status = switch (json['status'] as String) {
      'successful' => TopUpResultStatus.successful,
      'pending' => TopUpResultStatus.pending,
      _ => TopUpResultStatus.failed,
    };
    return TransactionResultModel(
      transactionId: json['transaction_id'] as String,
      status: status,
      message: json['message'] as String,
      beneficiaryName: json['beneficiary_name'] as String? ?? '',
      beneficiaryPhoneNumber: json['beneficiary_phone_number'] as String? ?? '',
      amountFils: json['amount_fils'] as int? ?? 0,
      feeFils: json['fee_fils'] as int? ?? 0,
      totalFils: json['total_fils'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'transaction_id': transactionId,
    'status': status.name,
    'message': message,
    'beneficiary_name': beneficiaryName,
    'beneficiary_phone_number': beneficiaryPhoneNumber,
    'amount_fils': amountFils,
    'fee_fils': feeFils,
    'total_fils': totalFils,
    'created_at': createdAt.toIso8601String(),
  };
}
