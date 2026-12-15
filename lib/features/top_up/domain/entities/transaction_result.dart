import 'package:equatable/equatable.dart';

enum TopUpResultStatus { successful, failed, pending }

/// Represents the outcome of a top-up transaction.
class TransactionResult extends Equatable {
  final String transactionId;
  final TopUpResultStatus status;
  final String message;
  final String beneficiaryName;
  final String beneficiaryPhoneNumber;
  final int amountFils;
  final int feeFils;
  final int totalFils;
  final DateTime createdAt;

  const TransactionResult({
    required this.transactionId,
    required this.status,
    required this.message,
    required this.beneficiaryName,
    required this.beneficiaryPhoneNumber,
    required this.amountFils,
    required this.feeFils,
    required this.totalFils,
    required this.createdAt,
  });

  bool get isSuccessful => status == TopUpResultStatus.successful;
  int get totalAmountFils => amountFils + feeFils;

  @override
  List<Object?> get props => [
    transactionId,
    status,
    message,
    beneficiaryName,
    beneficiaryPhoneNumber,
    amountFils,
    feeFils,
    totalFils,
    createdAt,
  ];
}
