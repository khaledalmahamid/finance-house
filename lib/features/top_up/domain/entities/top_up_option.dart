import 'package:equatable/equatable.dart';

/// Represents a selectable top-up amount.
class TopUpOption extends Equatable {
  final String id;
  final String label;
  final int amountFils;

  const TopUpOption({
    required this.id,
    required this.label,
    required this.amountFils,
  });

  @override
  List<Object?> get props => [id, label, amountFils];
}
