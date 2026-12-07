import 'package:material_ui/material_ui.dart';

import 'bench_page.dart';
import 'metrics.dart';

void main() {
  runApp(const BenchApp());
  // Temps jusqu'au premier affichage : de la navigation à la première frame Flutter
  WidgetsBinding.instance.addPostFrameCallback((_) {
    BenchPage.firstFrameMs = Metrics.now();
  });
}

class BenchApp extends StatelessWidget {
  const BenchApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Flutter 3.50 · Wasm bench',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0175C2)),
    home: const BenchPage(),
  );
}
