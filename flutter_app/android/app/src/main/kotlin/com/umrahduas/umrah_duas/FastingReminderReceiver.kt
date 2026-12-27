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
 * A notification on the evening before a recommended fast.
 *
 * The app works out which days those are, more than a year ahead, and sends the
 * list each time it opens; the rules live only there (FastKind in
 * islamic_days.dart). One alarm is set at a time, for the next day on the list.
 */
class FastingReminderReceiver : BroadcastReceiver() {

    companion object {
        private const val PREFS_NAME = "rafik_fasting_prefs"
        private const val CHANNEL_ID = "rafik_fasting_reminders"
        private const val EXTRA_KIND = "fast_kind"
        private const val REQUEST = 340

        /** [fasts] are lines such as "2027-02-08 weekly". */
        fun saveAndSchedule(context: Context, hour: Int, minute: Int, fasts: List<String>) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
                .putInt("hour", hour.coerceIn(0, 23))
                .putInt("minute", minute.coerceIn(0, 59))
                .putString("fasts", fasts.joinToString("\n"))
                .apply()
            reschedule(context)
        }

        fun reschedule(context: Context) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val next = nextReminder(
                (prefs.getString("fasts", null) ?: "").lines(),
                prefs.getInt("hour", 20),
                prefs.getInt("minute", 0),
                System.currentTimeMillis(),
            )
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = PendingIntent.getBroadcast(
                context,
                REQUEST,
                Intent(context, FastingReminderReceiver::class.java)
                    .putExtra(EXTRA_KIND, next?.second),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            if (next == null) {
                alarms.cancel(pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next.first, pending)
            }
        }

        /** When the next reminder is due, on the phone's own clock, and its kind. */
        fun nextReminder(
            fasts: List<String>,
            hour: Int,
            minute: Int,
            nowMs: Long,
        ): Pair<Long, String>? {
            for (line in fasts) {
                val parts = line.split("-", " ")
                if (parts.size != 4) continue
                val year = parts[0].toIntOrNull() ?: continue
                val month = parts[1].toIntOrNull() ?: continue
                val day = parts[2].toIntOrNull() ?: continue
                val eveningBefore = Calendar.getInstance().apply {
                    clear()
                    set(year, month - 1, day - 1, hour, minute)
                }.timeInMillis
                if (eveningBefore > nowMs) return eveningBefore to parts[3]
            }
            return null
        }

        private fun ensureChannel(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val text = AppLanguage.localized(context)
            manager(context).createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    text.getString(R.string.fasting_channel_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description = text.getString(R.string.fasting_channel_description)
                },
            )
        }

        /** Rename an existing channel after the app's language changes. */
        fun refreshChannelText(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            if (manager(context).getNotificationChannel(CHANNEL_ID) != null) {
                ensureChannel(context)
            }
        }

        private fun manager(context: Context) =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        private fun show(context: Context, kind: String) {
            ensureChannel(context)
            val text = AppLanguage.localized(context)
            val title = when (kind) {
                "arafah" -> R.string.fasting_title_arafah
                "ashura" -> R.string.fasting_title_ashura
                "tasua" -> R.string.fasting_title_tasua
                "shawwal" -> R.string.fasting_title_shawwal
                "white" -> R.string.fasting_title_white
                "weekly" -> {
                    // The fast is tomorrow.
                    val monday = Calendar.getInstance()
                        .get(Calendar.DAY_OF_WEEK) == Calendar.SUNDAY
                    if (monday) R.string.fasting_title_monday else R.string.fasting_title_thursday
                }
                else -> return
            }
            val body = text.getString(
                if (kind == "arafah") R.string.fasting_body_arafah else R.string.fasting_body,
            )
            val open = PendingIntent.getActivity(
                context,
                REQUEST,
                Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    putExtra(PrayerAlarmReceiver.EXTRA_OPEN_TAB, "hijri")
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(text.getString(title))
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setPriority(NotificationCompat.PRIORITY_DEFAULT)
                .setAutoCancel(true)
                .setContentIntent(open)
                .build()
            manager(context).notify(REQUEST, notification)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        // Without a kind this is a restart, an update or a changed clock.
        intent.getStringExtra(EXTRA_KIND)?.let { show(context, it) }
        reschedule(context)
    }
}
