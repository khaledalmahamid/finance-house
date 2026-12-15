import 'package:equatable/equatable.dart';

enum TransactionStatus { successful, failed, pending }

/// Represents a wallet transaction.
class Transaction extends Equatable {
  final String id;
  final String beneficiaryName;
  final String beneficiaryPhoneNumber;
  final int amountFils;
  final int feeFils;
  final int totalFils;
  final DateTime createdAt;
  final TransactionStatus status;
  final bool isFromCache;

  const Transaction({
    required this.id,
    required this.beneficiaryName,
    required this.beneficiaryPhoneNumber,
    required this.amountFils,
    required this.feeFils,
    required this.totalFils,
    required this.createdAt,
    required this.status,
    this.isFromCache = false,
  });

  int get totalAmountFils => amountFils + feeFils;

  @override
  List<Object?> get props => [
    id,
    beneficiaryName,
    beneficiaryPhoneNumber,
    amountFils,
    feeFils,
    totalFils,
    createdAt,
    status,
    isFromCache,
  ];
}
