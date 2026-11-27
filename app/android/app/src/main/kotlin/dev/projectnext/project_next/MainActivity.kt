package dev.projectnext.project_next

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

// GP-014: the health plugin's Health Connect permission dialog needs a FragmentActivity.
// D-071: Android is kept in the repo but not built for v1; this channel mirrors iOS (unverified).
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "project_next/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "timezone") result.success(TimeZone.getDefault().id) else result.notImplemented()
            }
    }
}
