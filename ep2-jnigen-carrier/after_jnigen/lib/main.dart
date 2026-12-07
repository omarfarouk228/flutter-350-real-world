import 'package:material_ui/material_ui.dart';

import 'carrier_jni.dart';
import 'payment_screen.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Carrier · JNIgen',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0175C2)),
        // Appel synchrone : l'opérateur est connu tout de suite, sans FutureBuilder
        home: PaymentScreen(carrier: detectCarrier(), mode: 'JNIgen'),
      );
}
