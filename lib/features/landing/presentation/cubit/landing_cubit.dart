import 'package:bloc/bloc.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_state.dart';

/// Manages the selected landing navigation tab.
class LandingCubit extends Cubit<LandingState> {
  LandingCubit() : super(const LandingState());

  void changeTab(int index) {
    emit(LandingState(selectedIndex: index));
  }
}
