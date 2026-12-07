import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// true quand l'app est compilée avec --wasm (et que le navigateur l'exécute en Wasm)
const bool isWasm = bool.fromEnvironment('dart.tool.dart2wasm');

@JS('navigator.deviceMemory')
external JSNumber? get _deviceMemory;

@JS('crossOriginIsolated')
external JSBoolean? get _crossOriginIsolated;

@JS('benchResult')
external set _benchResult(JSString value);

/// Mesures lues dans le navigateur (API Performance), identiques en JS et en Wasm.
class Metrics {
  /// Millisecondes écoulées depuis le début de la navigation.
  static double now() => web.window.performance.now();

  /// Octets réellement transférés sur le réseau (page + toutes les ressources).
  static int transferredBytes() {
    var total = 0;
    for (final type in ['navigation', 'resource']) {
      final entries = web.window.performance.getEntriesByType(type).toDart;
      for (final e in entries) {
        total += (e as web.PerformanceResourceTiming).transferSize;
      }
    }
    return total;
  }

  /// En-têtes COOP/COEP actifs : nécessaire pour le multithreading du rendu Wasm.
  static bool get crossOriginIsolated => _crossOriginIsolated?.toDart ?? false;

  /// Mémoire de l'appareil en Go (arrondie par Chrome ; absente sur Safari et Firefox).
  static double? get deviceMemoryGb => _deviceMemory?.toDartDouble;

  /// Même écriture en JS et en Wasm (8 et non 8.0).
  static String get deviceMemoryLabel {
    final gb = deviceMemoryGb;
    if (gb == null) return '';
    return gb == gb.roundToDouble() ? gb.toInt().toString() : gb.toString();
  }

  static int get cpuCores => web.window.navigator.hardwareConcurrency;

  static String get userAgent => web.window.navigator.userAgent;

  /// Nom court du navigateur et sa version, lus dans le user agent.
  static String get browser {
    final ua = userAgent;
    for (final (name, re) in [
      ('Edge', RegExp(r'Edg/(\d+)')),
      ('Firefox', RegExp(r'Firefox/(\d+)')),
      ('Chrome', RegExp(r'Chrome/(\d+)')),
      ('Safari', RegExp(r'Version/(\d+(\.\d+)?).*Safari')),
    ]) {
      final m = re.firstMatch(ua);
      if (m != null) return '$name ${m.group(1)}';
    }
    return 'Inconnu';
  }

  /// Expose le résultat (window.benchResult) pour les mesures automatisées,
  /// et le copie dans le presse-papiers sur demande.
  static void publish(String csvLine) => _benchResult = csvLine.toJS;

  static Future<void> copy(String text) =>
      web.window.navigator.clipboard.writeText(text).toDart;

  /// Niveau de charge du benchmark, lu dans l'URL (?load=1 à 8, 1 par défaut).
  static int get load =>
      (int.tryParse(Uri.base.queryParameters['load'] ?? '') ?? 1).clamp(1, 8);

  /// Dossier de la build servie (/js/, /wasm/ ou /wasm-noheaders/).
  static String get variant =>
      web.window.location.pathname
          .split('/')
          .where((s) => s.isNotEmpty)
          .firstOrNull ??
      '/';
}
