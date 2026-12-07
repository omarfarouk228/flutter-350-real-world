package dev.ofaroukk.carrier

import android.content.Context
import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Nom du canal partagé avec le code Dart
    private val channel = "kof.dev/carrier"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                // Le nom de méthode est une simple chaîne :
                // une faute de frappe ne se voit qu'à l'exécution
                if (call.method == "getSimOperator") {
                    val tm = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
                    // Code MCC-MNC de la SIM, ex. "61501"
                    result.success(tm.simOperator)
                } else {
                    result.notImplemented()
                }
            }
    }
}
