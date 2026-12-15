import 'package:equatable/equatable.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';

/// Stores the selected landing navigation tab.
class LandingState extends Equatable {
  final LandingTab selectedTab;

  const LandingState({this.selectedTab = LandingTab.home});

  @override
  List<Object> get props => [selectedTab];
}
