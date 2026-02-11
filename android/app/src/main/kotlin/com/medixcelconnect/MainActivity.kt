package com.medixcelconnect

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    private val CHANNEL = "com.medixcelconnect/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "refreshWidgetList") {
                val context = this
                val intent = Intent(context, MyWidgetProvider::class.java).apply {
                    action = MyWidgetProvider.ACTION_REFRESH_WIDGETS
                }
                context.sendBroadcast(intent)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }

   /* private val CHANNEL = "com.medixcelconnect/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "refreshWidgetList" -> {
                    // Send broadcast so MyWidgetProvider receives it
                    val intent = Intent(MyWidgetProvider.ACTION_REFRESH_WIDGETS)
                    intent.setPackage(applicationContext.packageName) // keep it local
                    applicationContext.sendBroadcast(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }*/
}
