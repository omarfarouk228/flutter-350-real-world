import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'metrics.dart';

/// Overlay qui affiche le mode de compilation et les FPS mesurés.
class FpsCounter extends StatefulWidget {
  const FpsCounter({super.key});

  @override
  State<FpsCounter> createState() => _FpsCounterState();
}

class _FpsCounterState extends State<FpsCounter>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _frames = 0;
  Duration _windowStart = Duration.zero;
  double _fps = 0;

  @override
  void initState() {
    super.initState();
    // Le ticker est appelé à chaque frame : on compte les frames par fenêtre d'une seconde
    _ticker = createTicker((elapsed) {
      _frames++;
      final window = elapsed - _windowStart;
      if (window >= const Duration(seconds: 1)) {
        setState(() => _fps = _frames * 1000 / window.inMilliseconds);
        _frames = 0;
        _windowStart = elapsed;
      }
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    color: Colors.black87,
    child: Text(
      '${isWasm ? "WASM" : "JS"} · ${_fps.toStringAsFixed(0)} FPS',
      style: const TextStyle(color: Colors.white, fontSize: 18),
    ),
  );
}
