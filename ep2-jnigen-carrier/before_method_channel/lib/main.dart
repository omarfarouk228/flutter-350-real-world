import 'package:material_ui/material_ui.dart';

import 'carrier.dart';
import 'carrier_channel.dart';
import 'payment_screen.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Carrier · MethodChannel',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0175C2)),
        // Appel asynchrone : il faut attendre la réponse du Kotlin avant d'afficher l'écran
        home: FutureBuilder<Carrier>(
          future: detectCarrier(),
          builder: (context, snapshot) => snapshot.hasData
              ? PaymentScreen(carrier: snapshot.data!, mode: 'MethodChannel')
              : const Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
      );
}
