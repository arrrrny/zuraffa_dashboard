import 'package:flutter/widgets.dart';
import 'package:zuraffa_dashboard_android/zuraffa_dashboard_android.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ZuraffaDashboardAndroid.registerWith();
  runApp(const ZuraffaDashboardAndroidExampleApp());
}

class ZuraffaDashboardAndroidExampleApp extends StatelessWidget {
  const ZuraffaDashboardAndroidExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('zuraffa_dashboard_android registered')),
    );
  }
}
