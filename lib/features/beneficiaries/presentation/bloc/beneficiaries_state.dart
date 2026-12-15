import 'package:equatable/equatable.dart';
import 'package:finance_house/core/enums/content_phase.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';

enum BeneficiariesLoadStatus { initial, loading, success, failure }

enum BeneficiariesMutationStatus { initial, loading, success, failure }

/// Stores beneficiary data and operation statuses.
class BeneficiariesState extends Equatable {
  static const _unset = Object();

  final BeneficiariesLoadStatus loadStatus;
  final BeneficiariesMutationStatus mutationStatus;
  final List<Beneficiary> beneficiaries;
  final Failure? loadFailure;
  final Failure? mutationFailure;
  final String? mutationSuccessMessage;
  final bool dataFromCache;

  const BeneficiariesState({
    this.loadStatus = BeneficiariesLoadStatus.initial,
    this.mutationStatus = BeneficiariesMutationStatus.initial,
    this.beneficiaries = const [],
    this.loadFailure,
    this.mutationFailure,
    this.mutationSuccessMessage,
    this.dataFromCache = false,
  });

  bool get hasBeneficiaries => beneficiaries.isNotEmpty;

  bool get isLoading =>
      !hasBeneficiaries &&
      (loadStatus == BeneficiariesLoadStatus.initial ||
          loadStatus == BeneficiariesLoadStatus.loading);

  bool get isMutating => mutationStatus == BeneficiariesMutationStatus.loading;

  ContentPhase get contentPhase {
    if (isLoading) return ContentPhase.loading;
    if (!hasBeneficiaries && loadStatus == BeneficiariesLoadStatus.failure) {
      return ContentPhase.error;
    }
    if (!hasBeneficiaries) return ContentPhase.empty;
    return ContentPhase.ready;
  }

  BeneficiariesState copyWith({
    BeneficiariesLoadStatus? loadStatus,
    BeneficiariesMutationStatus? mutationStatus,
    List<Beneficiary>? beneficiaries,
    Object? loadFailure = _unset,
    Object? mutationFailure = _unset,
    Object? mutationSuccessMessage = _unset,
    bool? dataFromCache,
  }) {
    return BeneficiariesState(
      loadStatus: loadStatus ?? this.loadStatus,
      mutationStatus: mutationStatus ?? this.mutationStatus,
      beneficiaries: beneficiaries ?? this.beneficiaries,
      loadFailure: identical(loadFailure, _unset)
          ? this.loadFailure
          : loadFailure as Failure?,
      mutationFailure: identical(mutationFailure, _unset)
          ? this.mutationFailure
          : mutationFailure as Failure?,
      mutationSuccessMessage: identical(mutationSuccessMessage, _unset)
          ? this.mutationSuccessMessage
          : mutationSuccessMessage as String?,
      dataFromCache: dataFromCache ?? this.dataFromCache,
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    mutationStatus,
    beneficiaries,
    loadFailure,
    mutationFailure,
    mutationSuccessMessage,
    dataFromCache,
  ];
}

/// Provides the initial beneficiary state.
class BeneficiariesInitial extends BeneficiariesState {
  const BeneficiariesInitial();
}
