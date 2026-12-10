package ru.university.myapp

import android.app.ActivityManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ru.university.myapp/device"
        ).setMethodCallHandler { call, result ->
            if (call.method == "totalMemoryBytes") {
                val manager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                val memoryInfo = ActivityManager.MemoryInfo()
                manager.getMemoryInfo(memoryInfo)
                result.success(memoryInfo.totalMem)
            } else {
                result.notImplemented()
            }
        }
    }
}
