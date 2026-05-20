# Android MethodChannel example

This file shows a minimal Kotlin example for integrating with the Flutter module's platform channel `com.six.iot/device_control`.

Place this logic inside your Android host app (for example in `MainActivity`). It demonstrates sending `setInitialData` and `updateLightState` to Flutter, and handling `toggleLight` requests coming from Flutter.

```kotlin
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.six.iot/device_control"
    private lateinit var methodChannel: MethodChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        // Handle calls from Flutter
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "toggleLight" -> {
                    val args = call.arguments as? Map<String, Any>
                    val newState = args?.get("newState") as? Boolean ?: false
                    val deviceGuid = args?.get("deviceGuid") as? String

                    // TODO: send command to physical device / backend, then reply
                    // Example: perform async network call, then invoke result.success(null)

                    // After device state changes, notify Flutter:
                    methodChannel.invokeMethod("updateLightState", mapOf("isOn" to newState))
                    result.success(null)
                }
                "flutterUiReady" -> {
                    // Flutter UI signaled ready. Send initial data.
                    val initial = mapOf(
                        "name" to "Living Room Light",
                        "guid" to "device-1234",
                        "on" to 0, // 0 or 1
                        "language" to "en"
                    )
                    methodChannel.invokeMethod("setInitialData", initial)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
```

Notes:
- Adapt the async device control logic to your backend or local hardware APIs.
- Keep the channel name consistent with the Flutter side: `com.six.iot/device_control`.
