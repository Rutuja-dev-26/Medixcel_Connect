package com.medixcelconnect

import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.*

data class Appointment(
    val time: String,
    val name: String,
    val info: String,
    val status: String,
    val date: String,
    val isVideo: Boolean,
    val pendingAmount: String
)

class MyWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return AppointmentFactory(applicationContext)
    }
}

class AppointmentFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {

    private val items = mutableListOf<Any>() // Holds headers + appointments

    override fun onCreate() {}

    override fun onDataSetChanged() {
        items.clear()
        val prefs = HomeWidgetPlugin.getData(context)
        val count = prefs.getInt("appointment_count", 0)
        val appointments = mutableListOf<Appointment>()

        for (i in 1..count) {
            val time = prefs.getString("appointment${i}_time", "") ?: ""
            val name = prefs.getString("appointment${i}_name", "") ?: ""
            val info = prefs.getString("appointment${i}_info", "") ?: ""
            val status = prefs.getString("appointment${i}_status", "pending") ?: "pending"
            val date = prefs.getString("appointment${i}_date", "") ?: ""
            val tele = prefs.getString("appointment${i}_tele", "0") ?: "0"
            val pending = prefs.getString("appointment${i}_pendingAmount", "") ?: ""

            if (time.isNotEmpty() || name.isNotEmpty() || info.isNotEmpty()) {
                appointments.add(
                    Appointment(time, name, info, status, date, tele == "1", pending)
                )
            }
        }

        // ✅ Sort by date + time
        val sdf = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault())
        appointments.sortBy {
            try {
                sdf.parse("${it.date} ${it.time}")
            } catch (e: Exception) {
                null
            }
        }


        // ✅ Group by date
        val todayStr = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(Date())

        val grouped = appointments.groupBy { it.date }

        for ((date, list) in grouped) {
            val displayDate = try {
                val d = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).parse(date)
                val formattedDate = SimpleDateFormat("EEE, dd MMM", Locale.getDefault()).format(d!!)
                if (date == todayStr) {
                    "Today, $formattedDate"  // ✅ Show "Today, Mon 15 Oct"
                } else {
                    formattedDate
                }
            } catch (e: Exception) {
                date
            }
            if (date != todayStr) {
                items.add(displayDate)
            }

            items.addAll(list)
        }

    }

    override fun onDestroy() {
        items.clear()
    }

    override fun getCount(): Int = items.size

    override fun getViewAt(position: Int): RemoteViews {
        val item = items[position]

        return if (item is String) {
            // ✅ Date Header
            val views = RemoteViews(context.packageName, R.layout.appointment_date_row)
            views.setTextViewText(R.id.date_header, item)
            views
        } else if (item is Appointment) {
            // ✅ Appointment Row (unchanged logic)
            val appointment = item
            val views = RemoteViews(context.packageName, R.layout.appointment_row)

            val nameText = appointment.name
            val ageGenderPattern = "\\(\\w/\\d+\\)".toRegex()
            val ageGenderMatch = ageGenderPattern.find(nameText)
            val namePart = if (ageGenderMatch != null)
                nameText.substring(0, ageGenderMatch.range.first).trim()
            else nameText
            val ageGenderPart = ageGenderMatch?.value ?: ""

            views.setTextViewText(R.id.row_name, namePart)
            views.setTextViewText(R.id.row_age_gender, ageGenderPart)
            views.setTextViewText(R.id.row_time, appointment.time)
            views.setTextViewText(R.id.row_info, appointment.info)
            views.setViewVisibility(R.id.row_video, View.GONE)

            if (appointment.isVideo) {
                views.setViewVisibility(R.id.row_video, View.VISIBLE)
            }

            val barDrawable = if (appointment.status == "done") {
                R.drawable.bar_green
            } else {
                R.drawable.bar_orange
            }
            views.setInt(R.id.row_bar, "setBackgroundResource", barDrawable)

            if (appointment.status == "done") {
                views.setInt(R.id.appointment_row, "setBackgroundResource", R.drawable.bg_done_grey)
            } else {
                try {
                    val sdf = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault())
                    val now = Calendar.getInstance().time
                    val appointmentDateTime = sdf.parse("${appointment.date} ${appointment.time}")
                    if (appointmentDateTime != null) {
                        val diffMinutes = (appointmentDateTime.time - now.time) / (60 * 1000)
                        if (diffMinutes in 0..15) {
                            views.setInt(R.id.appointment_row, "setBackgroundResource", R.drawable.bg_upcoming_border)
                        }
                    }
                } catch (e: Exception) {
                    android.util.Log.e("MyWidgetService", "Date parse error: ${appointment.date} ${appointment.time}", e)
                }
            }

            val fillInIntent = Intent().apply {
                putExtra("appointment_position", position.toString())
            }
            views.setOnClickFillInIntent(R.id.appointment_row, fillInIntent)
            views
        } else {
            RemoteViews(context.packageName, R.layout.appointment_row)
        }
    }

    override fun getLoadingView(): RemoteViews? = null
    override fun getViewTypeCount(): Int = 2
    override fun getItemId(position: Int): Long = position.toLong()
    override fun hasStableIds(): Boolean = true
}
