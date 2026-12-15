import 'package:finance_house/features/landing/presentation/cubit/landing_cubit.dart';
import 'package:finance_house/features/landing/presentation/cubit/landing_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('changes landing tabs using the typed tab enum', () {
    final cubit = LandingCubit();
    addTearDown(cubit.close);

    expect(cubit.state.selectedTab, LandingTab.home);

    cubit.changeTab(LandingTab.history);

    expect(cubit.state.selectedTab, LandingTab.history);
  });
}
