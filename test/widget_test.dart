import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:finance_house/app.dart';
import 'package:finance_house/core/di/dependency_injection.dart';
import 'package:finance_house/core/di/get_it_instance.dart';
import 'package:finance_house/core/network/connectivity_service.dart';
import 'package:finance_house/core/router/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OnlineConnectivityService extends ConnectivityService {
  _OnlineConnectivityService() : super(Connectivity());

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return const [ConnectivityResult.wifi];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DependencyInjection().init(
      connectivityService: _OnlineConnectivityService(),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('application starts and switches landing tabs', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(FinanceHouseApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Beneficiaries'), findsOneWidget);
    expect(find.text('History'), findsAtLeastNWidgets(1));

    final initialNavigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(initialNavigationBar.selectedIndex, 0);

    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pump();

    final updatedNavigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(updatedNavigationBar.selectedIndex, 2);
  });
}
