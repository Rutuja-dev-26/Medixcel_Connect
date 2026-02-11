package com.medixcelconnect

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MyWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_REFRESH_WIDGETS = "com.medixcelconnect.ACTION_REFRESH_WIDGETS"
    }

    /*override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        if (intent.action == ACTION_REFRESH_WIDGETS) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val thisWidget = ComponentName(context, MyWidgetProvider::class.java)
            val appWidgetIds = appWidgetManager.getAppWidgetIds(thisWidget)
            if (appWidgetIds.isNotEmpty()) {
                // Refresh the list
                appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetIds, R.id.appointmentsList)
                onUpdate(context, appWidgetManager, appWidgetIds)
            }
        }
    }*/
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        val appWidgetManager = AppWidgetManager.getInstance(context)
        val thisWidget = ComponentName(context, MyWidgetProvider::class.java)
        val appWidgetIds = appWidgetManager.getAppWidgetIds(thisWidget)

        if (appWidgetIds.isNotEmpty()) {
            if (intent.action == ACTION_REFRESH_WIDGETS ||
                intent.action == AppWidgetManager.ACTION_APPWIDGET_UPDATE) {

                // 🔥 Force list refresh
                appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetIds, R.id.appointmentsList)

                // Update widget views
                onUpdate(context, appWidgetManager, appWidgetIds)
            }
        }
    }


    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        // Read saved doctor & clinic names from HomeWidget storage
        val prefs = HomeWidgetPlugin.getData(context)
        val doctorName = prefs.getString("doctor_name", "") ?: ""
        val clinicName = prefs.getString("clinic_name", "") ?: ""

        for (appWidgetId in appWidgetIds) {
            val serviceIntent = Intent(context, MyWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            }

            val views = RemoteViews(context.packageName, R.layout.home_widget)
            views.setRemoteAdapter(R.id.appointmentsList, serviceIntent)
            views.setEmptyView(R.id.appointmentsList, android.R.id.empty)

            // ✅ Set doctor & clinic text
            views.setTextViewText(R.id.doctor_info, "$doctorName, $clinicName")
            //views.setTextViewText(R.id.doctor_name, doctorName)
            //views.setTextViewText(R.id.clinic_name, "$clinicName")

            val todayStr = SimpleDateFormat("EEE dd MMM", Locale.ENGLISH).format(Date())
            views.setTextViewText(R.id.today_date, "Today, $todayStr")

            // ✅ Intent to open Flutter app when widget is clicked
            val clickIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            clickIntent?.putExtra("open_screen", "appointments")

            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                clickIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            // ✅ Make the whole widget clickable
            views.setOnClickPendingIntent(R.id.widgetLayout, pendingIntent)
            views.setPendingIntentTemplate(R.id.appointmentsList, pendingIntent)


            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
