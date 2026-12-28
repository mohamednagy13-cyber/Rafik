package com.umrahduas.umrah_duas

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews

/** The prayer that comes next, of the five of [day]. */
class NextPrayer private constructor(
    val day: PrayerTimeEngine.DaySchedule,
    val index: Int,
    val minutes: Int,
    val epochMs: Long,
) {
    companion object {
        fun at(config: PrayerTimeEngine.LocationConfig, nowMs: Long): NextPrayer {
            // Around midnight the prayers can still belong to yesterday.
            val day = PrayerTimeEngine.activeDay(config, nowMs)
            val index = day.epochMillis.indexOfFirst { nowMs < it }
            if (index >= 0) return NextPrayer(day, index, day.minutes[index], day.epochMillis[index])
            // After Isha it is the Fajr of the day after.
            val following = PrayerTimeEngine.daysAround(config, nowMs)
                .first { it.epochMillis[0] > nowMs }
            return NextPrayer(day, 0, following.minutes[0], following.epochMillis[0])
        }
    }
}

/** A small widget with only the next prayer, over a photograph of its time of day. */
class NextPrayerWidgetProvider : AppWidgetProvider() {

    companion object {
        private val USUAL_SIZE = WidgetLook.Size(155, 180)

        fun refreshAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NextPrayerWidgetProvider::class.java),
            )
            for (id in ids) {
                updateWidgetView(context, manager, id)
            }
        }

        fun updateWidgetView(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int,
        ) {
            val size = WidgetLook.size(appWidgetManager, appWidgetId, USUAL_SIZE)
            appWidgetManager.updateAppWidget(appWidgetId, buildViews(context, size))
        }

        fun buildViews(
            context: Context,
            size: WidgetLook.Size,
            nowMs: Long = System.currentTimeMillis(),
        ): RemoteViews {
            val config = PrayerTimeEngine.loadConfig(context)
            val text = AppLanguage.localized(context)
            val next = NextPrayer.at(config, nowMs)

            val views = RemoteViews(context.packageName, R.layout.next_prayer_widget)
            WidgetLook.setDirection(context, views, R.id.np_root)
            WidgetLook.setPhoto(context, views, R.id.np_photo, next.index, size)
            views.setTextViewText(R.id.np_city, config.shortCity)
            WidgetLook.setText(
                context,
                views,
                R.id.np_name,
                text.resources.getStringArray(R.array.prayer_names)[next.index],
                WidgetLook.HEADING_FONT,
                sizeSp = 28f,
                smallest = 14f,
                room = WidgetLook.Size(size.width - 28, 48),
                shadow = true,
            )
            views.setTextViewText(R.id.np_time, PrayerTimeEngine.format12h(text, next.minutes))
            WidgetLook.setCountdown(views, R.id.np_countdown, next.epochMs, nowMs)
            views.setOnClickPendingIntent(R.id.np_root, PrayerTimesWidgetProvider.openApp(context))
            return views
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            updateWidgetView(context, appWidgetManager, id)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) = updateWidgetView(context, appWidgetManager, appWidgetId)
}
