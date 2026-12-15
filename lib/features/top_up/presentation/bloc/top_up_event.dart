import 'package:equatable/equatable.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';

/// Defines top-up state-management events.
abstract class TopUpEvent extends Equatable {
  const TopUpEvent();

  @override
  List<Object?> get props => const [];
}

/// Requests the available top-up options.
class LoadTopUpOptionsEvent extends TopUpEvent {
  const LoadTopUpOptionsEvent();
}

/// Selects the beneficiary for a top-up.
class SelectBeneficiaryEvent extends TopUpEvent {
  final Beneficiary beneficiary;
  const SelectBeneficiaryEvent(this.beneficiary);
  @override
  List<Object?> get props => [beneficiary];
}

/// Selects the amount for a top-up.
class SelectTopUpAmountEvent extends TopUpEvent {
  final TopUpOption? option;
  const SelectTopUpAmountEvent(this.option);
  @override
  List<Object?> get props => [option];
}

/// Requests top-up submission.
class SubmitTopUpEvent extends TopUpEvent {
  const SubmitTopUpEvent();
}

/// Resets the top-up flow state.
class ResetTopUpEvent extends TopUpEvent {
  const ResetTopUpEvent();
}
