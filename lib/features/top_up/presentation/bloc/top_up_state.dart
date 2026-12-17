import 'package:equatable/equatable.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/top_up/domain/entities/top_up_option.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';

enum TopUpLoadStatus { initial, loading, success, failure }

enum TopUpSubmissionStatus { initial, processing, success, failure, pending }

/// Stores top-up selections and operation statuses.
class TopUpState extends Equatable {
  final TopUpLoadStatus optionsStatus;
  final TopUpSubmissionStatus submissionStatus;
  final List<TopUpOption> options;
  final Beneficiary? selectedBeneficiary;
  final TopUpOption? selectedOption;
  final int? amountFils;
  final TransactionResult? result;
  final Failure? failure;

  const TopUpState({
    this.optionsStatus = TopUpLoadStatus.initial,
    this.submissionStatus = TopUpSubmissionStatus.initial,
    this.options = const [],
    this.selectedBeneficiary,
    this.selectedOption,
    this.amountFils,
    this.result,
    this.failure,
  });

  bool get isLoadingOptions =>
      options.isEmpty &&
      (optionsStatus == TopUpLoadStatus.initial ||
          optionsStatus == TopUpLoadStatus.loading);

  bool get isProcessing => submissionStatus == TopUpSubmissionStatus.processing;

  bool get canSubmit =>
      selectedBeneficiary != null &&
      amountFils != null &&
      amountFils! > 0 &&
      !isProcessing;

  TopUpState copyWith({
    TopUpLoadStatus? optionsStatus,
    TopUpSubmissionStatus? submissionStatus,
    List<TopUpOption>? options,
    Object? selectedBeneficiary = _unset,
    Object? selectedOption = _unset,
    Object? amountFils = _unset,
    Object? result = _unset,
    Object? failure = _unset,
  }) {
    return TopUpState(
      optionsStatus: optionsStatus ?? this.optionsStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      options: options ?? this.options,
      selectedBeneficiary: identical(selectedBeneficiary, _unset)
          ? this.selectedBeneficiary
          : selectedBeneficiary as Beneficiary?,
      selectedOption: identical(selectedOption, _unset)
          ? this.selectedOption
          : selectedOption as TopUpOption?,
      amountFils: identical(amountFils, _unset)
          ? this.amountFils
          : amountFils as int?,
      result: identical(result, _unset)
          ? this.result
          : result as TransactionResult?,
      failure: identical(failure, _unset) ? this.failure : failure as Failure?,
    );
  }

  static const _unset = Object();

  @override
  List<Object?> get props => [
    optionsStatus,
    submissionStatus,
    options,
    selectedBeneficiary,
    selectedOption,
    amountFils,
    result,
    failure,
  ];
}

/// Provides the initial top-up state.
class TopUpInitial extends TopUpState {
  const TopUpInitial();
}
