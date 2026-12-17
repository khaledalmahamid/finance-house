import 'package:bloc/bloc.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/core/error/failures.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/features/beneficiaries/domain/entities/beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/top_up/domain/top_up_rules.dart';
import 'package:finance_house/features/top_up/domain/usecases/get_top_up_options.dart';
import 'package:finance_house/features/top_up/domain/usecases/perform_top_up.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_monthly_limits.dart';
import 'package:finance_house/features/wallet/domain/usecases/get_wallet_balance.dart';
import 'package:finance_house/features/top_up/domain/entities/transaction_result.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_event.dart';
import 'package:finance_house/features/top_up/presentation/bloc/top_up_state.dart';

/// Coordinates top-up selection and submission state.
class TopUpBloc extends Bloc<TopUpEvent, TopUpState> {
  final GetTopUpOptions getTopUpOptions;
  final PerformTopUp performTopUp;
  final ConnectivityService connectivityService;
  final GetWalletBalance getWalletBalance;
  final GetMonthlyLimits getMonthlyLimits;
  final GetBeneficiaries getBeneficiaries;
  bool _submissionInProgress = false;

  TopUpBloc({
    required this.getTopUpOptions,
    required this.performTopUp,
    required this.connectivityService,
    required this.getWalletBalance,
    required this.getMonthlyLimits,
    required this.getBeneficiaries,
  }) : super(const TopUpInitial()) {
    on<LoadTopUpOptionsEvent>((event, emit) => _loadOptions(emit));
    on<SelectBeneficiaryEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedBeneficiary: event.beneficiary,
          selectedOption: null,
          amountFils: null,
          failure: null,
        ),
      );
    });
    on<SelectTopUpAmountEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedOption: event.option,
          amountFils: event.option?.amountFils,
          failure: null,
        ),
      );
    });
    on<EnterCustomAmountEvent>((event, emit) {
      emit(
        state.copyWith(
          selectedOption: null,
          amountFils: TopUpRules.parseAmountToFils(event.value),
          failure: null,
        ),
      );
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
    if (_submissionInProgress || !state.canSubmit) {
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
      if (!await connectivityService.isOnline) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: const NetworkFailure(
              'No internet connection. Please reconnect and try again.',
            ),
          ),
        );
        return;
      }

      final balanceResult = await getWalletBalance(const NoParams());
      final limitsResult = await getMonthlyLimits(const NoParams());
      final beneficiariesResult = await getBeneficiaries(const NoParams());
      final balance = balanceResult.fold((_) => null, (value) => value);
      final limits = limitsResult.fold((_) => null, (value) => value);
      final dataFailure =
          balanceResult.fold((value) => value, (_) => null) ??
          limitsResult.fold((value) => value, (_) => null) ??
          beneficiariesResult.fold((value) => value, (_) => null);

      if (dataFailure != null) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: dataFailure,
          ),
        );
        return;
      }

      final beneficiaries = beneficiariesResult.fold<List<Beneficiary>>(
        (_) => const [],
        (value) => value,
      );
      if (balance == null ||
          limits == null ||
          balance.isFromCache ||
          limits.isFromCache ||
          beneficiaries.any((beneficiary) => beneficiary.isFromCache)) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: const NetworkFailure(
              'Refresh your wallet data before confirming the top-up.',
            ),
          ),
        );
        return;
      }

      final selectedBeneficiary = state.selectedBeneficiary;
      final amountFils = state.amountFils;
      if (selectedBeneficiary == null || amountFils == null) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: const ValidationFailure(
              'Please enter a valid top-up amount.',
            ),
          ),
        );
        return;
      }
      Beneficiary? beneficiary;
      for (final item in beneficiaries) {
        if (item.id == selectedBeneficiary.id) {
          beneficiary = item;
          break;
        }
      }
      if (beneficiary == null) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: const ValidationFailure(
              'This beneficiary is no longer active.',
            ),
          ),
        );
        return;
      }
      if (!TopUpRules.canUseAmount(
        amountFils: amountFils,
        walletBalanceFils: balance.balanceFils,
        beneficiary: beneficiary,
        overallUsedFils: limits.usedFils,
      )) {
        emit(
          state.copyWith(
            submissionStatus: TopUpSubmissionStatus.failure,
            failure: const ValidationFailure(
              'The selected amount is not available for this top-up.',
            ),
          ),
        );
        return;
      }

      final result = await performTopUp(
        PerformTopUpParams(
          beneficiaryId: beneficiary.id,
          amountFils: amountFils,
          optionId: state.selectedOption?.id,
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
