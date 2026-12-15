import 'package:equatable/equatable.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';

/// Defines beneficiary state-management events.
abstract class BeneficiariesEvent extends Equatable {
  const BeneficiariesEvent();

  @override
  List<Object?> get props => const [];
}

/// Requests the initial beneficiary list.
class LoadBeneficiariesEvent extends BeneficiariesEvent {
  const LoadBeneficiariesEvent();
}

/// Requests a fresh beneficiary list.
class RefreshBeneficiariesEvent extends BeneficiariesEvent {
  const RefreshBeneficiariesEvent();
}

/// Requests adding a beneficiary.
class AddBeneficiaryEvent extends BeneficiariesEvent {
  final Beneficiary beneficiary;

  const AddBeneficiaryEvent(this.beneficiary);

  @override
  List<Object?> get props => [beneficiary];
}

/// Requests removing a beneficiary.
class RemoveBeneficiaryEvent extends BeneficiariesEvent {
  final String beneficiaryId;

  const RemoveBeneficiaryEvent(this.beneficiaryId);

  @override
  List<Object?> get props => [beneficiaryId];
}
