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

class AdhkarReminderReceiver : BroadcastReceiver() {

    companion object {
        const val CHANNEL_ID = "umrah_adhkar_reminders"
        const val EXTRA_TYPE = "reminder_type"
        const val TYPE_MORNING = "morning"
        const val TYPE_EVENING = "evening"
        const val TYPE_FRIDAY = "friday"
        const val TYPE_TEST = "test"

        private const val PREFS_NAME = "umrah_reminders_prefs"
        private const val REQ_MORNING = 101
        private const val REQ_EVENING = 102
        private const val REQ_FRIDAY = 103

        fun ensureChannel(context: Context) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                val text = AppLanguage.localized(context)
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    text.getString(R.string.reminder_channel_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description = text.getString(R.string.reminder_channel_description)
                }
                manager.createNotificationChannel(channel)
            }
        }

        /** Rename an existing channel after the app's language changes. */
        fun refreshChannelText(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) != null) ensureChannel(context)
        }

        fun saveAndScheduleAll(
            context: Context,
            morningEnabled: Boolean,
            morningHour: Int,
            morningMinute: Int,
            eveningEnabled: Boolean,
            eveningHour: Int,
            eveningMinute: Int,
            fridayEnabled: Boolean,
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putBoolean("morning_enabled", morningEnabled)
                .putInt("morning_hour", morningHour)
                .putInt("morning_minute", morningMinute)
                .putBoolean("evening_enabled", eveningEnabled)
                .putInt("evening_hour", eveningHour)
                .putInt("evening_minute", eveningMinute)
                .putBoolean("friday_enabled", fridayEnabled)
                .apply()

            rescheduleFromPrefs(context)
        }

        fun rescheduleFromPrefs(context: Context) {
            ensureChannel(context)
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val morningEnabled = prefs.getBoolean("morning_enabled", false)
            val morningHour = prefs.getInt("morning_hour", 6)
            val morningMinute = prefs.getInt("morning_minute", 0)
            val eveningEnabled = prefs.getBoolean("evening_enabled", false)
            val eveningHour = prefs.getInt("evening_hour", 17)
            val eveningMinute = prefs.getInt("evening_minute", 0)
            val fridayEnabled = prefs.getBoolean("friday_enabled", false)

            if (morningEnabled) {
                scheduleNextDaily(context, TYPE_MORNING, REQ_MORNING, morningHour, morningMinute)
            } else {
                cancelAlarm(context, TYPE_MORNING, REQ_MORNING)
            }

            if (eveningEnabled) {
                scheduleNextDaily(context, TYPE_EVENING, REQ_EVENING, eveningHour, eveningMinute)
            } else {
                cancelAlarm(context, TYPE_EVENING, REQ_EVENING)
            }

            if (fridayEnabled) {
                scheduleNextFriday(context, REQ_FRIDAY, 10, 0)
            } else {
                cancelAlarm(context, TYPE_FRIDAY, REQ_FRIDAY)
            }
        }

        private fun scheduleNextDaily(
            context: Context,
            type: String,
            reqCode: Int,
            hour: Int,
            minute: Int,
        ) {
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            setAlarm(context, type, reqCode, cal.timeInMillis)
        }

        private fun scheduleNextFriday(
            context: Context,
            reqCode: Int,
            hour: Int,
            minute: Int,
        ) {
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                while (get(Calendar.DAY_OF_WEEK) != Calendar.FRIDAY ||
                    timeInMillis <= System.currentTimeMillis()
                ) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            setAlarm(context, TYPE_FRIDAY, reqCode, cal.timeInMillis)
        }

        private fun setAlarm(context: Context, type: String, reqCode: Int, triggerAtMillis: Long) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, AdhkarReminderReceiver::class.java).apply {
                putExtra(EXTRA_TYPE, type)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pending)
            } else {
                alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAtMillis, pending)
            }
        }

        private fun cancelAlarm(context: Context, type: String, reqCode: Int) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, AdhkarReminderReceiver::class.java).apply {
                putExtra(EXTRA_TYPE, type)
            }
            val pending = PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            alarmManager.cancel(pending)
        }

        fun showNotification(context: Context, type: String) {
            ensureChannel(context)
            val text = AppLanguage.localized(context)
            val (id, titleRes, bodyRes) = when (type) {
                TYPE_MORNING -> Triple(
                    REQ_MORNING,
                    R.string.morning_title,
                    R.string.reminder_morning_body,
                )
                TYPE_EVENING -> Triple(
                    REQ_EVENING,
                    R.string.evening_title,
                    R.string.reminder_evening_body,
                )
                TYPE_FRIDAY -> Triple(
                    REQ_FRIDAY,
                    R.string.reminder_friday_title,
                    R.string.reminder_friday_body,
                )
                else -> Triple(
                    199,
                    R.string.reminder_test_title,
                    R.string.reminder_test_body,
                )
            }
            val title = text.getString(titleRes)
            val body = text.getString(bodyRes)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(
                    PrayerAlarmReceiver.EXTRA_OPEN_TAB,
                    when (type) {
                        TYPE_MORNING -> "adhkar_morning"
                        TYPE_EVENING -> "adhkar_evening"
                        else -> "duas"
                    },
                )
            }
            val contentIntent = PendingIntent.getActivity(
                context,
                id,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .setAutoCancel(true)
                .setContentIntent(contentIntent)
                .build()

            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(id, notification)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            rescheduleFromPrefs(context)
            return
        }

        val type = intent.getStringExtra(EXTRA_TYPE) ?: return
        showNotification(context, type)
        // Re-arm for tomorrow / next Friday
        rescheduleFromPrefs(context)
        // Also refresh home widget so it stays in sync with Morning/Evening time
        DuaHomeWidgetProvider.refreshAllWidgets(context)
    }
}
