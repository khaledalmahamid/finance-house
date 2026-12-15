import 'package:bloc/bloc.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/features/top_up/domain/usecases/get_top_up_options.dart';
import 'package:finance_house/features/top_up/domain/usecases/perform_top_up.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_state.dart';

/// Coordinates top-up selection and submission state.
class TopUpBloc extends Bloc<TopUpEvent, TopUpState> {
  final GetTopUpOptions getTopUpOptions;
  final PerformTopUp performTopUp;
  bool _submissionInProgress = false;

  TopUpBloc({required this.getTopUpOptions, required this.performTopUp})
    : super(const TopUpInitial()) {
    on<LoadTopUpOptionsEvent>((event, emit) => _loadOptions(emit));
    on<SelectBeneficiaryEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedBeneficiary: event.beneficiary,
          selectedOption: null,
          failure: null,
        ),
      );
    });
    on<SelectTopUpAmountEvent>((event, emit) {
      emit(state.copyWith(selectedOption: event.option, failure: null));
    });
    on<SubmitTopUpEvent>((event, emit) => _submit(emit));
    on<ResetTopUpEvent>((event, emit) => emit(const TopUpInitial()));
  }

  Future<void> _loadOptions(Emitter<TopUpState> emit) async {
    emit(state.copyWith(optionsStatus: TopUpLoadStatus.loading, failure: null));
    final result = await getTopUpOptions(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          optionsStatus: TopUpLoadStatus.failure,
          failure: failure,
        ),
      ),
      (options) => emit(
        state.copyWith(
          optionsStatus: TopUpLoadStatus.success,
          options: options,
          failure: null,
        ),
      ),
    );
  }

  Future<void> _submit(Emitter<TopUpState> emit) async {
    if (_submissionInProgress ||
        state.selectedBeneficiary == null ||
        state.selectedOption == null) {
      return;
    }
    _submissionInProgress = true;
    emit(
      state.copyWith(
        submissionStatus: TopUpSubmissionStatus.processing,
        failure: null,
        result: null,
      ),
    );
    try {
      final result = await performTopUp(
        PerformTopUpParams(
          beneficiaryId: state.selectedBeneficiary!.id,
          amountFils: state.selectedOption!.amountFils,
          optionId: state.selectedOption!.id,
        ),
      );
      result.fold(
        (failure) => emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: failure,
          ),
        ),
        (transaction) => emit(
          state.copyWith(
            submissionStatus: switch (transaction.status) {
              TopUpResultStatus.successful => TopUpSubmissionStatus.success,
              TopUpResultStatus.pending => TopUpSubmissionStatus.pending,
              TopUpResultStatus.failed => TopUpSubmissionStatus.failure,
            },
            result: transaction,
          ),
        ),
      );
    } finally {
      _submissionInProgress = false;
    }
  }
}
