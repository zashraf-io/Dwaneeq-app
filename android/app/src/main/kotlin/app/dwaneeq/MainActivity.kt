package app.dwaneeq

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** A FragmentActivity, because the fingerprint prompt needs one. */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null

    /** What was tapped on the home-screen widget, until the app asks for it. */
    private var tapped: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        take(intent)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.dwaneeq/widget")
            .apply {
                setMethodCallHandler { call, result ->
                    when (call.method) {
                        "takeTapped" -> {
                            result.success(tapped)
                            tapped = null
                        }
                        "show" -> {
                            ShortcutsWidget.save(
                                this@MainActivity,
                                ids = call.argument<List<String>>("ids").orEmpty(),
                                labels = call.argument<List<String>>("labels").orEmpty(),
                            )
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.dwaneeq/update")
            .setMethodCallHandler { call, result ->
                if (call.method != "install") return@setMethodCallHandler result.notImplemented()
                val path = call.argument<String>("path")
                    ?: return@setMethodCallHandler result.error("path", null, null)
                // Copying the APK to the installer takes a moment.
                Thread {
                    val answer = runCatching { UpdateInstaller.install(this, path) }
                    runOnUiThread {
                        answer.fold(
                            { result.success(it) },
                            { result.error("install", it.message, null) },
                        )
                    }
                }.start()
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        take(intent)
        if (tapped != null) channel?.invokeMethod("tapped", null)
    }

    private fun take(intent: Intent) {
        // Opening the app again from the list of recent apps repeats its intent.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        tapped = intent.getStringExtra(ShortcutsWidget.TAPPED) ?: return
        intent.removeExtra(ShortcutsWidget.TAPPED)
    }
}
