import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'fps_counter.dart';
import 'metrics.dart';

/// Page de test : 2 000 cartes (image + ombre) et une animation continue.
/// Le benchmark défile tout seul pendant 10 s puis affiche les résultats.
class BenchPage extends StatefulWidget {
  const BenchPage({super.key});

  /// Renseigné par main() après la première frame.
  static double? firstFrameMs;

  static const itemCount = 2000;
  static const scrollDuration = Duration(seconds: 10);

  @override
  State<BenchPage> createState() => _BenchPageState();
}

class _BenchPageState extends State<BenchPage> with TickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  Ticker? _frameTicker;
  int _frames = 0;
  Duration _lastFrame = Duration.zero;
  final _frameGaps = <double>[];
  _Result? _result;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    // On laisse 1,5 s à l'app pour finir de charger les images avant de mesurer
    Future.delayed(const Duration(milliseconds: 1500), _run);
  }

  Future<void> _run() async {
    if (!mounted || _running) return;
    setState(() {
      _running = true;
      _result = null;
    });
    _scroll.jumpTo(0);
    _frames = 0;
    _frameGaps.clear();
    _lastFrame = Duration.zero;
    // Le ticker est appelé à chaque frame : on compte les frames et les écarts entre elles
    _frameTicker = createTicker((elapsed) {
      if (_frames > 0) {
        _frameGaps.add((elapsed - _lastFrame).inMicroseconds / 1000);
      }
      _lastFrame = elapsed;
      _frames++;
    })..start();
    final start = Metrics.now();
    // Défilement linéaire et continu : la même charge en JS et en Wasm
    await _scroll.animateTo(
      _scroll.position.maxScrollExtent * 0.4,
      duration: BenchPage.scrollDuration,
      curve: Curves.linear,
    );
    final seconds = (Metrics.now() - start) / 1000;
    _frameTicker!.dispose();
    _frameTicker = null;
    final sorted = [..._frameGaps]..sort();
    final jank = _frameGaps.where((g) => g > 1000 / 60 * 2).length;
    setState(() {
      _running = false;
      _result = _Result(
        fps: _frames / seconds,
        p90FrameMs: sorted.isEmpty
            ? 0
            : sorted[(sorted.length * 0.9).floor().clamp(0, sorted.length - 1)],
        jankFrames: jank,
        firstFrameMs: BenchPage.firstFrameMs ?? 0,
        transferredMb: Metrics.transferredBytes() / 1e6,
      );
    });
    Metrics.publish(_result!.toCsv());
  }

  @override
  void dispose() {
    _frameTicker?.dispose();
    _spin.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('${isWasm ? "WASM" : "JS"} · Flutter 3.50 bench'),
      actions: [
        // Animation continue : rotation + opacité
        AnimatedBuilder(
          animation: _spin,
          builder: (context, child) => Opacity(
            opacity:
                0.4 + 0.6 * (0.5 + 0.5 * math.sin(_spin.value * 2 * math.pi)),
            child: Transform.rotate(
              angle: _spin.value * 2 * math.pi,
              child: child,
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: FlutterLogo(size: 28),
          ),
        ),
      ],
    ),
    body: Stack(
      children: [
        ListView.builder(
          controller: _scroll,
          itemCount: BenchPage.itemCount,
          itemBuilder: (context, i) => _BenchCard(index: i, spin: _spin),
        ),
        const Positioned(top: 8, left: 8, child: FpsCounter()),
        if (_result != null)
          Positioned.fill(
            child: _ResultCard(result: _result!, onRerun: _run),
          ),
      ],
    ),
  );
}

class _BenchCard extends StatelessWidget {
  const _BenchCard({required this.index, required this.spin});

  final int index;
  final Animation<double> spin;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(16),
          ),
          child: Image.asset(
            'assets/images/card_${index % 8}.jpg',
            width: 96,
            height: 96,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Carte n°${index + 1}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Image, ombre et animation continue',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Charge supplémentaire (?load=N) : des pastilles ombrées qui tournent
              if (Metrics.load > 1) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var k = 0; k < (Metrics.load - 1) * 3; k++)
                      RotationTransition(
                        turns: spin,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Color(0xFF0175C2 + k * 0x101010),
                            borderRadius: BorderRadius.circular(5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x55000000),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        // Chaque carte tourne aussi : la charge d'animation suit le défilement
        RotationTransition(
          turns: spin,
          child: const Icon(Icons.sync, color: Color(0xFF0175C2)),
        ),
        const SizedBox(width: 16),
      ],
    ),
  );
}

class _Result {
  const _Result({
    required this.fps,
    required this.p90FrameMs,
    required this.jankFrames,
    required this.firstFrameMs,
    required this.transferredMb,
  });

  final double fps;
  final double p90FrameMs;
  final int jankFrames;
  final double firstFrameMs;
  final double transferredMb;

  /// Une ligne pour results.csv : appareil et réseau sont à compléter à la main.
  String toCsv() => [
    DateTime.now().toIso8601String().substring(0, 10),
    'APPAREIL',
    Metrics.deviceMemoryLabel,
    Metrics.cpuCores,
    Metrics.browser,
    'RESEAU',
    Metrics.variant,
    Metrics.load,
    (firstFrameMs / 1000).toStringAsFixed(2),
    fps.toStringAsFixed(1),
    p90FrameMs.toStringAsFixed(1),
    jankFrames,
    transferredMb.toStringAsFixed(2),
    Metrics.crossOriginIsolated ? 'yes' : 'no',
    isWasm ? 'wasm' : 'js',
  ].join(',');
}

/// Carte de résultats, pensée pour une capture d'écran.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onRerun});

  final _Result result;
  final VoidCallback onRerun;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Mode', isWasm ? 'WebAssembly' : 'JavaScript'),
      ('Build', '/${Metrics.variant}/ · charge ${Metrics.load}'),
      (
        'Premier affichage',
        '${(result.firstFrameMs / 1000).toStringAsFixed(2)} s',
      ),
      ('FPS moyens (10 s)', result.fps.toStringAsFixed(1)),
      ('Frame p90', '${result.p90FrameMs.toStringAsFixed(1)} ms'),
      ('Frames > 33 ms', '${result.jankFrames}'),
      ('Transféré', '${result.transferredMb.toStringAsFixed(2)} Mo'),
      ('COOP/COEP', Metrics.crossOriginIsolated ? 'oui' : 'non'),
      ('Navigateur', Metrics.browser),
      (
        'Appareil',
        '${Metrics.cpuCores} cœurs · ${Metrics.deviceMemoryLabel} Go',
      ),
    ];
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Résultats',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (final (label, value) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(label)),
                        Text(
                          value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton(
                      onPressed: onRerun,
                      child: const Text('Relancer'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Metrics.copy(result.toCsv()),
                      child: const Text('Copier en CSV'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
