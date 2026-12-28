package com.umrahduas.umrah_duas

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

/** The next prayer over a photograph of its time of day, and all five prayers below. */
class PrayerTimesWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_REFRESH_PRAYERS = "com.umrahduas.umrah_duas.ACTION_REFRESH_PRAYERS"

        private val USUAL_SIZE = WidgetLook.Size(320, 180)

        private val cellIds = intArrayOf(
            R.id.pw_cell_fajr, R.id.pw_cell_dhuhr, R.id.pw_cell_asr,
            R.id.pw_cell_maghrib, R.id.pw_cell_isha,
        )
        private val iconIds = intArrayOf(
            R.id.pw_icon_fajr, R.id.pw_icon_dhuhr, R.id.pw_icon_asr,
            R.id.pw_icon_maghrib, R.id.pw_icon_isha,
        )
        private val labelIds = intArrayOf(
            R.id.pw_lbl_fajr, R.id.pw_lbl_dhuhr, R.id.pw_lbl_asr,
            R.id.pw_lbl_maghrib, R.id.pw_lbl_isha,
        )
        private val timeIds = intArrayOf(
            R.id.pw_time_fajr, R.id.pw_time_dhuhr, R.id.pw_time_asr,
            R.id.pw_time_maghrib, R.id.pw_time_isha,
        )

        fun saveLocationAndRefresh(
            context: Context,
            lat: Double,
            lng: Double,
            utcOffsetHours: Double,
            useDeviceTz: Boolean,
            cityLabel: String,
            methodKey: String,
            madhabKey: String,
            adjustments: List<Int>,
        ) {
            PrayerTimeEngine.saveConfig(
                context,
                lat,
                lng,
                utcOffsetHours,
                useDeviceTz,
                cityLabel,
                methodKey,
                madhabKey,
                adjustments,
            )
            refreshAllWidgets(context)
            PrayerAlarmReceiver.reschedulePrayers(context)
        }

        /** Refreshes the prayer widgets of both sizes. */
        fun refreshAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, PrayerTimesWidgetProvider::class.java),
            )
            for (id in ids) {
                updateWidgetView(context, manager, id)
            }
            NextPrayerWidgetProvider.refreshAllWidgets(context)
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
            val today = PrayerTimeEngine.computeDay(config, dayOffset = 0, utcNowMs = nowMs)
            val next = NextPrayer.at(config, nowMs)
            val names = text.resources.getStringArray(R.array.prayer_names)
            val hijriMonths = text.resources.getStringArray(R.array.hijri_months)

            val views = RemoteViews(context.packageName, R.layout.prayer_times_widget)
            WidgetLook.setDirection(context, views, R.id.prayer_widget_root)
            WidgetLook.setPhoto(context, views, R.id.pw_photo, next.index, size)
            views.setTextViewText(
                R.id.pw_hijri_date,
                text.getString(
                    R.string.prayer_hijri_date,
                    today.hijriDay.toString(),
                    hijriMonths[(today.hijriMonth - 1).coerceIn(0, 11)],
                    today.hijriYear.toString(),
                ),
            )
            views.setTextViewText(R.id.pw_city, config.shortCity)

            // On a low widget the date, the city and the signs give way to the name
            // and the time of the prayer.
            val low = size.height < 160
            for (id in intArrayOf(R.id.pw_hijri_date, R.id.pw_city, R.id.pw_countdown)) {
                views.setViewVisibility(id, if (low) View.GONE else View.VISIBLE)
            }
            WidgetLook.setText(
                context,
                views,
                R.id.pw_next_name,
                names[next.index],
                WidgetLook.HEADING_FONT,
                sizeSp = if (low) 24f else 32f,
                smallest = 16f,
                room = WidgetLook.Size(size.width - 150, if (low) 38 else 56),
                shadow = true,
            )
            views.setTextViewText(
                R.id.pw_next_time,
                PrayerTimeEngine.format12h(text, next.minutes),
            )
            WidgetLook.setCountdown(views, R.id.pw_countdown, next.epochMs, nowMs)

            for (i in 0..4) {
                val isNext = i == next.index
                // After Isha the next Fajr is tomorrow's.
                val minutes = if (isNext) next.minutes else next.day.minutes[i]
                val time = PrayerTimeEngine.format12h(text, minutes)
                val ink = if (isNext) WidgetLook.GOLD_INK else Color.WHITE
                views.setTextViewText(labelIds[i], names[i])
                // All five fit side by side without AM and PM.
                views.setTextViewText(timeIds[i], time.substringBefore(' '))
                views.setContentDescription(timeIds[i], time)
                views.setTextColor(labelIds[i], ink)
                views.setTextColor(timeIds[i], ink)
                views.setInt(iconIds[i], "setColorFilter", ink)
                views.setViewVisibility(iconIds[i], if (low) View.GONE else View.VISIBLE)
                views.setInt(
                    cellIds[i],
                    "setBackgroundResource",
                    if (isNext) R.drawable.widget_gold else 0,
                )
            }

            views.setOnClickPendingIntent(R.id.prayer_widget_root, openApp(context))
            return views
        }

        fun openApp(context: Context): PendingIntent = PendingIntent.getActivity(
            context,
            10,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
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

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH_PRAYERS ||
            intent.action == Intent.ACTION_TIME_CHANGED ||
            intent.action == Intent.ACTION_TIMEZONE_CHANGED ||
            intent.action == Intent.ACTION_DATE_CHANGED
        ) {
            refreshAllWidgets(context)
            PrayerAlarmReceiver.reschedulePrayers(context)
        }
    }
}
