package com.umrahduas.umrah_duas

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews

/**
 * Widget 1: Offline Prayer Times + Hijri & Gregorian Date Widget.
 * Uses PrayerTimeEngine to compute today's 5 prayers on-device and highlight the next prayer.
 */
class PrayerTimesWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_REFRESH_PRAYERS = "com.umrahduas.umrah_duas.ACTION_REFRESH_PRAYERS"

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

        fun refreshAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, PrayerTimesWidgetProvider::class.java),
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
            val config = PrayerTimeEngine.loadConfig(context)
            val text = AppLanguage.localized(context)
            val nowMs = System.currentTimeMillis()
            val today = PrayerTimeEngine.computeDay(config, dayOffset = 0, utcNowMs = nowMs)
            // Around midnight the prayers can still belong to yesterday
            val prayers = PrayerTimeEngine.activeDay(config, nowMs)

            val hijriMonths = text.resources.getStringArray(R.array.hijri_months)
            val gregMonths = text.resources.getStringArray(R.array.gregorian_months)
            val hijriStr = text.getString(
                R.string.prayer_hijri_date,
                today.hijriDay.toString(),
                hijriMonths[(today.hijriMonth - 1).coerceIn(0, 11)],
                today.hijriYear.toString(),
            )
            val gregStr =
                "${today.day} ${gregMonths[(today.month - 1).coerceIn(0, 11)]} ${today.year} · ${config.shortCity}"

            val mins = prayers.minutes
            val prayerNames = text.resources.getStringArray(R.array.prayer_names)
            var nextIdx = 0 // defaults to Fajr (tomorrow) if after Isha
            for (i in mins.indices) {
                if (nowMs < prayers.epochMillis[i]) {
                    nextIdx = i
                    break
                }
            }

            val views = RemoteViews(
                context.packageName,
                if (AppLanguage.isRtl(context)) R.layout.prayer_times_widget
                else R.layout.prayer_times_widget_ltr,
            )
            views.setTextViewText(R.id.pw_hijri_date, "۞ $hijriStr")
            views.setTextViewText(R.id.pw_gregorian_city, gregStr)
            views.setTextViewText(
                R.id.pw_next_pill,
                text.getString(R.string.prayer_next, prayerNames[nextIdx]),
            )

            val cellIds = intArrayOf(
                R.id.pw_cell_fajr, R.id.pw_cell_dhuhr, R.id.pw_cell_asr,
                R.id.pw_cell_maghrib, R.id.pw_cell_isha,
            )
            val lblIds = intArrayOf(
                R.id.pw_lbl_fajr, R.id.pw_lbl_dhuhr, R.id.pw_lbl_asr,
                R.id.pw_lbl_maghrib, R.id.pw_lbl_isha,
            )
            val timeIds = intArrayOf(
                R.id.pw_time_fajr, R.id.pw_time_dhuhr, R.id.pw_time_asr,
                R.id.pw_time_maghrib, R.id.pw_time_isha,
            )

            for (i in 0..4) {
                val isNext = (i == nextIdx)
                views.setTextViewText(lblIds[i], prayerNames[i])
                views.setTextViewText(timeIds[i], PrayerTimeEngine.format12h(text, mins[i]))
                views.setInt(
                    cellIds[i],
                    "setBackgroundResource",
                    if (isNext) R.drawable.widget_prayer_cell_islamic_active else R.drawable.widget_prayer_cell_islamic,
                )
                views.setTextColor(
                    lblIds[i],
                    if (isNext) Color.parseColor("#07241C") else Color.parseColor("#B8D4C9"),
                )
                views.setTextColor(
                    timeIds[i],
                    if (isNext) Color.parseColor("#07241C") else Color.WHITE,
                )
            }

            // Tap widget -> launch app
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val launchPending = PendingIntent.getActivity(
                context,
                10,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.prayer_widget_root, launchPending)

            // Tap refresh button -> recalculate immediately
            val refreshIntent = Intent(context, PrayerTimesWidgetProvider::class.java).apply {
                action = ACTION_REFRESH_PRAYERS
            }
            val refreshPending = PendingIntent.getBroadcast(
                context,
                11,
                refreshIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.pw_refresh_btn, refreshPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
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
