import 'package:equatable/equatable.dart';

/// Describes the calculated amounts and eligibility for a top-up selection.
class TopUpQuote extends Equatable {
  final int amountFils;
  final int feeFils;
  final int totalFils;
  final int remainingWalletBalanceFils;
  final bool isValid;

  const TopUpQuote({
    required this.amountFils,
    required this.feeFils,
    required this.totalFils,
    required this.remainingWalletBalanceFils,
    required this.isValid,
  });

  @override
  List<Object?> get props => [
    amountFils,
    feeFils,
    totalFils,
    remainingWalletBalanceFils,
    isValid,
  ];
}
