import 'package:flutter/widgets.dart';
import 'package:zuraffa_dashboard_macos/zuraffa_dashboard_macos.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ZuraffaDashboardMacos.registerWith();
  runApp(const ZuraffaDashboardMacosExampleApp());
}

class ZuraffaDashboardMacosExampleApp extends StatelessWidget {
  const ZuraffaDashboardMacosExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('zuraffa_dashboard_macos registered')),
    );
  }
}
