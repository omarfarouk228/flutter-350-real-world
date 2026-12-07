import 'package:flutter/services.dart';

import 'carrier.dart';

// Doit correspondre exactement au nom déclaré côté Kotlin
const _channel = MethodChannel('kof.dev/carrier');

/// Lit le code MCC-MNC de la SIM via le platform channel (asynchrone).
Future<String?> readMccMnc() => _channel.invokeMethod<String>('getSimOperator');

/// Détecte l'opérateur de la SIM : un aller-retour Dart → Kotlin → Android.
Future<Carrier> detectCarrier() async => carrierFromMccMnc(await readMccMnc());
