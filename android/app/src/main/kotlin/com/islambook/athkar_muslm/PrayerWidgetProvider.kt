package com.islambook.athkar_muslm

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.*

class PrayerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.prayer_widget).apply {
                val nextPrayerName = widgetData.getString("next_prayer_name", "---")
                val nextPrayerTimestamp = widgetData.getLong("next_prayer_timestamp", 0)

                setTextViewText(R.id.prayer_name, nextPrayerName)
                
                if (nextPrayerTimestamp != 0L) {
                    val date = Date(nextPrayerTimestamp)
                    val format = SimpleDateFormat("hh:mm a", Locale("ar"))
                    setTextViewText(R.id.prayer_time, format.format(date))
                } else {
                    setTextViewText(R.id.prayer_time, "--:--")
                }
            }

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
