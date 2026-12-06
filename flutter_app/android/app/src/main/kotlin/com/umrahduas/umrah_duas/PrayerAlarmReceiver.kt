package com.umrahduas.umrah_duas

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import java.util.Calendar

/**
 * Schedules and handles:
 *  1. Prayer-time Azan alarms (for each enabled prayer of the 5 daily prayers)
 *  2. Pre-prayer lead-time alerts (configurable 5/10/15/20/30 min prior)
 *  3. Daily Khatma progress reminder (when a Khatma plan is active and today's target isn't finished)
 *  4. Widget refresh triggers when prayer times arrive (so Prayer & Adhkar widgets stay synced)
 */
class PrayerAlarmReceiver : BroadcastReceiver() {

    companion object {
        const val PREFS_AZAN = "rafik_azan_prefs"
        const val PREFS_KHATMA = "rafik_khatma_prefs"

        const val EXTRA_KIND = "alarm_kind"
        const val EXTRA_PRAYER_INDEX = "prayer_index"
        const val EXTRA_PRE_MINUTES = "pre_minutes"
        const val EXTRA_OPEN_TAB = "open_tab"

        const val KIND_AZAN = "azan"
        const val KIND_PRE_PRAYER = "pre_prayer"
        const val KIND_KHATMA = "khatma"
        const val KIND_WIDGET_SYNC = "widget_sync"

        private const val CHANNEL_PRE_PRAYER = "rafik_pre_prayer_alerts"
        private const val CHANNEL_KHATMA = "rafik_khatma_reminders"

        private const val REQ_AZAN_BASE = 300       // 300..304
        private const val REQ_PRE_BASE = 310        // 310..314
        private const val REQ_KHATMA = 320
        private const val REQ_WIDGET_SYNC_BASE = 330 // 330..334

        fun ensureChannels(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val text = AppLanguage.localized(context)

            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_PRE_PRAYER,
                    text.getString(R.string.pre_prayer_channel_name),
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = text.getString(R.string.pre_prayer_channel_description)
                },
            )
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_KHATMA,
                    text.getString(R.string.khatma_channel_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description = text.getString(R.string.khatma_channel_description)
                },
            )
        }

        fun refreshChannelText(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (nm.getNotificationChannel(CHANNEL_PRE_PRAYER) != null ||
                nm.getNotificationChannel(CHANNEL_KHATMA) != null
            ) {
                ensureChannels(context)
            }
        }

        fun saveAzanConfigAndSchedule(
            context: Context,
            enabled: Boolean,
            prayersEnabled: BooleanArray,
            preMinutes: Int,
            muadhinId: String,
        ) {
            val prefs = context.getSharedPreferences(PREFS_AZAN, Context.MODE_PRIVATE)
            val ed = prefs.edit()
                .putBoolean("azan_enabled", enabled)
                .putInt("pre_minutes", preMinutes.coerceIn(0, 60))
                .putString("muadhin_id", muadhinId)
            for (i in 0..4) {
                ed.putBoolean("prayer_$i", if (i < prayersEnabled.size) prayersEnabled[i] else true)
            }
            ed.apply()
            rescheduleAll(context)
        }

        fun saveKhatmaConfigAndSchedule(
            context: Context,
            khatmaActive: Boolean,
            reminderEnabled: Boolean,
            hour: Int,
            minute: Int,
            dayNumber: Int,
            totalDays: Int,
            targetPlace: String,
            remainingJuzText: String,
            todayDone: Boolean,
        ) {
            val prefs = context.getSharedPreferences(PREFS_KHATMA, Context.MODE_PRIVATE)
            prefs.edit()
                .putBoolean("khatma_active", khatmaActive)
                .putBoolean("reminder_enabled", reminderEnabled)
                .putInt("reminder_hour", hour.coerceIn(0, 23))
                .putInt("reminder_minute", minute.coerceIn(0, 59))
                .putInt("day_number", dayNumber.coerceAtLeast(1))
                .putInt("total_days", totalDays.coerceAtLeast(1))
                .putString("target_place", targetPlace)
                .putString("remaining_juz_text", remainingJuzText)
                .putBoolean("today_done", todayDone)
                .apply()
            rescheduleKhatma(context)
        }

        fun rescheduleAll(context: Context) {
            ensureChannels(context)
            reschedulePrayers(context)
            rescheduleKhatma(context)
        }

        fun reschedulePrayers(context: Context) {
            val azanPrefs = context.getSharedPreferences(PREFS_AZAN, Context.MODE_PRIVATE)
            val azanEnabled = azanPrefs.getBoolean("azan_enabled", false)
            val preMinutes = azanPrefs.getInt("pre_minutes", 0).coerceIn(0, 60)

            val config = PrayerTimeEngine.loadConfig(context)
            val nowMs = System.currentTimeMillis()
            val today = PrayerTimeEngine.computeDay(config, dayOffset = 0, utcNowMs = nowMs)
            val tomorrow = PrayerTimeEngine.computeDay(config, dayOffset = 1, utcNowMs = nowMs)

            for (i in 0..4) {
                val prayerOn = azanPrefs.getBoolean("prayer_$i", true)
                val nextAzanMs = if (today.epochMillis[i] > nowMs + 10_000L) {
                    today.epochMillis[i]
                } else {
                    tomorrow.epochMillis[i]
                }

                // 1. Azan alarm
                if (azanEnabled && prayerOn) {
                    scheduleAlarm(
                        context,
                        reqCode = REQ_AZAN_BASE + i,
                        triggerMs = nextAzanMs,
                        kind = KIND_AZAN,
                        prayerIndex = i,
                    )
                } else {
                    cancelAlarm(context, REQ_AZAN_BASE + i, KIND_AZAN)
                }

                // 2. Pre-prayer alert
                if (preMinutes > 0 && prayerOn && (azanEnabled || preMinutes > 0)) {
                    val preOffsetMs = preMinutes * 60_000L
                    val todayPreMs = today.epochMillis[i] - preOffsetMs
                    val nextPreMs = if (todayPreMs > nowMs + 10_000L) {
                        todayPreMs
                    } else {
                        tomorrow.epochMillis[i] - preOffsetMs
                    }
                    scheduleAlarm(
                        context,
                        reqCode = REQ_PRE_BASE + i,
                        triggerMs = nextPreMs,
                        kind = KIND_PRE_PRAYER,
                        prayerIndex = i,
                        preMinutes = preMinutes,
                    )
                } else {
                    cancelAlarm(context, REQ_PRE_BASE + i, KIND_PRE_PRAYER)
                }

                // 3. Lightweight prayer-time widget sync (keeps Prayer & Adhkar widgets aligned)
                scheduleAlarm(
                    context,
                    reqCode = REQ_WIDGET_SYNC_BASE + i,
                    triggerMs = nextAzanMs,
                    kind = KIND_WIDGET_SYNC,
                    prayerIndex = i,
                    exact = false,
                )
            }
        }

        fun rescheduleKhatma(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_KHATMA, Context.MODE_PRIVATE)
            val active = prefs.getBoolean("khatma_active", false)
            val enabled = prefs.getBoolean("reminder_enabled", false)
            if (!active || !enabled) {
                cancelAlarm(context, REQ_KHATMA, KIND_KHATMA)
                return
            }
            val hour = prefs.getInt("reminder_hour", 20)
            val minute = prefs.getInt("reminder_minute", 0)
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis() + 5_000L) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            scheduleAlarm(
                context,
                reqCode = REQ_KHATMA,
                triggerMs = cal.timeInMillis,
                kind = KIND_KHATMA,
                exact = false,
            )
        }

        private fun scheduleAlarm(
            context: Context,
            reqCode: Int,
            triggerMs: Long,
            kind: String,
            prayerIndex: Int = 0,
            preMinutes: Int = 0,
            exact: Boolean = true,
        ) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
                putExtra(EXTRA_KIND, kind)
                putExtra(EXTRA_PRAYER_INDEX, prayerIndex)
                putExtra(EXTRA_PRE_MINUTES, preMinutes)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                am.canScheduleExactAlarms()
            } else {
                true
            }

            try {
                if (exact && canExact && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pending)
                } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pending)
                } else {
                    am.set(AlarmManager.RTC_WAKEUP, triggerMs, pending)
                }
            } catch (_: SecurityException) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerMs, pending)
                } else {
                    am.set(AlarmManager.RTC_WAKEUP, triggerMs, pending)
                }
            }
        }

        private fun cancelAlarm(context: Context, reqCode: Int, kind: String) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
                putExtra(EXTRA_KIND, kind)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            am.cancel(pending)
        }

        private fun showPrePrayerNotification(context: Context, prayerIndex: Int, preMinutes: Int) {
            ensureChannels(context)
            val text = AppLanguage.localized(context)
            val prayerNames = text.resources.getStringArray(R.array.prayer_names)
            val prayerName = prayerNames[prayerIndex.coerceIn(0, prayerNames.lastIndex)]
            val title = text.getString(R.string.pre_prayer_notif_title, prayerName)
            val body = text.getString(R.string.pre_prayer_notif_body, preMinutes, prayerName)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_OPEN_TAB, "qibla")
            }
            val contentIntent = PendingIntent.getActivity(
                context,
                REQ_PRE_BASE + prayerIndex,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            val notif = NotificationCompat.Builder(context, CHANNEL_PRE_PRAYER)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
                .build()

            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(REQ_PRE_BASE + prayerIndex, notif)
        }

        private fun showKhatmaNotification(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_KHATMA, Context.MODE_PRIVATE)
            if (!prefs.getBoolean("khatma_active", false)) return
            if (!prefs.getBoolean("reminder_enabled", false)) return
            // Skip silently if the user already completed today's portion!
            if (prefs.getBoolean("today_done", false)) return

            ensureChannels(context)
            val text = AppLanguage.localized(context)
            val dayNumber = prefs.getInt("day_number", 1)
            val totalDays = prefs.getInt("total_days", 30)
            val targetPlace = prefs.getString("target_place", "") ?: ""
            val remainingJuz = prefs.getString("remaining_juz_text", "") ?: ""

            val title = text.getString(R.string.khatma_notif_title, dayNumber, totalDays)
            val body = if (remainingJuz.isNotEmpty() && targetPlace.isNotEmpty()) {
                text.getString(R.string.khatma_notif_body_full, targetPlace, remainingJuz)
            } else if (targetPlace.isNotEmpty()) {
                text.getString(R.string.khatma_notif_body_target, targetPlace)
            } else {
                text.getString(R.string.khatma_notif_body_generic)
            }

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(EXTRA_OPEN_TAB, "quran")
            }
            val contentIntent = PendingIntent.getActivity(
                context,
                REQ_KHATMA,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            val notif = NotificationCompat.Builder(context, CHANNEL_KHATMA)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
                .build()

            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(REQ_KHATMA, notif)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED
        ) {
            rescheduleAll(context)
            PrayerTimesWidgetProvider.refreshAllWidgets(context)
            DuaHomeWidgetProvider.refreshAllWidgets(context)
            return
        }

        val kind = intent.getStringExtra(EXTRA_KIND) ?: return
        val prayerIndex = intent.getIntExtra(EXTRA_PRAYER_INDEX, 0).coerceIn(0, 4)

        when (kind) {
            KIND_AZAN -> {
                val prefs = context.getSharedPreferences(PREFS_AZAN, Context.MODE_PRIVATE)
                val muadhin = prefs.getString("muadhin_id", "makkah") ?: "makkah"
                AzanPlaybackService.startAzan(context, prayerIndex, muadhin, isTest = false)
                PrayerTimesWidgetProvider.refreshAllWidgets(context)
                DuaHomeWidgetProvider.clearManualMode(context)
                DuaHomeWidgetProvider.refreshAllWidgets(context)
                reschedulePrayers(context)
            }

            KIND_PRE_PRAYER -> {
                val preMin = intent.getIntExtra(EXTRA_PRE_MINUTES, 10)
                showPrePrayerNotification(context, prayerIndex, preMin)
                reschedulePrayers(context)
            }

            KIND_KHATMA -> {
                showKhatmaNotification(context)
                rescheduleKhatma(context)
            }

            KIND_WIDGET_SYNC -> {
                PrayerTimesWidgetProvider.refreshAllWidgets(context)
                DuaHomeWidgetProvider.clearManualMode(context)
                DuaHomeWidgetProvider.refreshAllWidgets(context)
                reschedulePrayers(context)
            }
        }
    }
}
