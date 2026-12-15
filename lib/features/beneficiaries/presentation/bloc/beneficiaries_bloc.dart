import 'package:bloc/bloc.dart';
import 'package:finance_house/core/base/base_use_case.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/add_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/get_beneficiaries.dart';
import 'package:finance_house/features/beneficiaries/domain/usecases/remove_beneficiary.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_event.dart';
import 'package:finance_house/features/beneficiaries/presentation/bloc/beneficiaries_state.dart';

/// Coordinates beneficiary loading and mutations.
class BeneficiariesBloc extends Bloc<BeneficiariesEvent, BeneficiariesState> {
  final AddBeneficiary addBeneficiary;
  final GetBeneficiaries getBeneficiaries;
  final RemoveBeneficiary removeBeneficiary;
  bool _mutationInProgress = false;
  int _loadRequestId = 0;

  BeneficiariesBloc({
    required this.addBeneficiary,
    required this.getBeneficiaries,
    required this.removeBeneficiary,
  }) : super(const BeneficiariesInitial()) {
    on<LoadBeneficiariesEvent>((event, emit) => _load(emit));
    on<RefreshBeneficiariesEvent>((event, emit) => _load(emit));
    on<AddBeneficiaryEvent>((event, emit) => _add(event, emit));
    on<RemoveBeneficiaryEvent>((event, emit) => _remove(event, emit));
  }

  Future<void> _load(Emitter<BeneficiariesState> emit) async {
    if (state.loadStatus == BeneficiariesLoadStatus.loading) {
      return;
    }
    final requestId = ++_loadRequestId;
    emit(
      state.copyWith(
        loadStatus: BeneficiariesLoadStatus.loading,
        loadFailure: null,
      ),
    );

    final result = await getBeneficiaries(const NoParams());
    if (requestId != _loadRequestId) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: BeneficiariesLoadStatus.failure,
          loadFailure: failure,
        ),
      ),
      (beneficiaries) => emit(
        state.copyWith(
          loadStatus: BeneficiariesLoadStatus.success,
          beneficiaries: beneficiaries,
          dataFromCache: beneficiaries.any((item) => item.isFromCache),
          loadFailure: null,
        ),
      ),
    );
  }

  Future<void> _add(
    AddBeneficiaryEvent event,
    Emitter<BeneficiariesState> emit,
  ) async {
    if (_mutationInProgress) {
      return;
    }
    _loadRequestId++;
    _mutationInProgress = true;
    emit(
      state.copyWith(
        mutationStatus: BeneficiariesMutationStatus.loading,
        mutationFailure: null,
        mutationSuccessMessage: null,
      ),
    );
    try {
      final result = await addBeneficiary(event.beneficiary);
      result.fold(
        (failure) => emit(
          state.copyWith(
            mutationStatus: BeneficiariesMutationStatus.failure,
            mutationFailure: failure,
          ),
        ),
        (beneficiary) => emit(
          state.copyWith(
            mutationStatus: BeneficiariesMutationStatus.success,
            beneficiaries: [
              beneficiary,
              ...state.beneficiaries.where((item) => item.id != beneficiary.id),
            ],
            dataFromCache: state.beneficiaries.any((item) => item.isFromCache),
            mutationSuccessMessage: 'Beneficiary added successfully.',
          ),
        ),
      );
    } finally {
      _mutationInProgress = false;
    }
  }

  Future<void> _remove(
    RemoveBeneficiaryEvent event,
    Emitter<BeneficiariesState> emit,
  ) async {
    if (_mutationInProgress) {
      return;
    }
    _loadRequestId++;
    _mutationInProgress = true;
    emit(
      state.copyWith(
        mutationStatus: BeneficiariesMutationStatus.loading,
        mutationFailure: null,
        mutationSuccessMessage: null,
      ),
    );
    try {
      final result = await removeBeneficiary(event.beneficiaryId);
      result.fold(
        (failure) => emit(
          state.copyWith(
            mutationStatus: BeneficiariesMutationStatus.failure,
            mutationFailure: failure,
          ),
        ),
        (_) => emit(
          state.copyWith(
            mutationStatus: BeneficiariesMutationStatus.success,
            beneficiaries: state.beneficiaries
                .where((item) => item.id != event.beneficiaryId)
                .toList(),
            mutationSuccessMessage: 'Beneficiary removed successfully.',
          ),
        ),
      );
    } finally {
      _mutationInProgress = false;
    }
  }
}
