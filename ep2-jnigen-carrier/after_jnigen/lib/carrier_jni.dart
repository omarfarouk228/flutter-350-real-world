import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

import 'carrier.dart';
import 'src/android_bindings.dart';

/// Détecte l'opérateur de la SIM en appelant directement l'API Android.
/// Synchrone, typé, et sans permission requise.
Carrier detectCarrier() {
  // Contexte de l'application Android, exposé par le package jni_flutter
  final context = androidApplicationContext.as(
    Context.type,
    releaseOriginal: true,
  );
  final serviceName = Context.TELEPHONY_SERVICE;
  final telephony = context
      .getSystemService$1(serviceName)!
      .as(TelephonyManager.type, releaseOriginal: true);

  // Code MCC-MNC de la SIM, ex. "61501"
  final mccMnc = telephony.simOperator?.toDartString(releaseOriginal: true);

  // Les références JNI doivent être libérées à la main
  telephony.release();
  serviceName?.release();
  context.release();

  return carrierFromMccMnc(mccMnc);
}
