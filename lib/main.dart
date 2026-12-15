import 'package:finance_house/app.dart';
import 'package:finance_house/core/di/dependency_injection.dart';
import 'package:finance_house/core/router/router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DependencyInjection().init();
  final router = createAppRouter();
  runApp(FinanceHouseApp(router: router));
}
