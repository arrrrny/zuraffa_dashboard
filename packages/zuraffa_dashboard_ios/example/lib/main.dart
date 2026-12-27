import 'package:flutter/widgets.dart';
import 'package:zuraffa_dashboard_ios/zuraffa_dashboard_ios.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ZuraffaDashboardIOS.registerWith();
  runApp(const ZuraffaDashboardIOSExampleApp());
}

class ZuraffaDashboardIOSExampleApp extends StatelessWidget {
  const ZuraffaDashboardIOSExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('zuraffa_dashboard_ios registered')),
    );
  }
}
