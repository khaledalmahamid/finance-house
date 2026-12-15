import 'package:bloc/bloc.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_state.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';

/// Manages the selected landing navigation tab.
class LandingCubit extends Cubit<LandingState> {
  LandingCubit() : super(const LandingState());

  void changeTab(LandingTab tab) {
    if (tab == state.selectedTab) return;
    emit(LandingState(selectedTab: tab));
  }
}
