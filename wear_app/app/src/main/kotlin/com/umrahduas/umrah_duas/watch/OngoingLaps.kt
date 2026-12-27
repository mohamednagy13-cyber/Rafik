package com.umrahduas.umrah_duas.watch

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.wear.ongoing.OngoingActivity
import androidx.wear.ongoing.Status
import com.umrahduas.umrah_duas.R

/** The icon on the watch face that leads back to a count under way. */
object OngoingLaps {
    private const val CHANNEL = "laps"
    private const val ID = 7

    fun update(context: Context, rite: Rite, laps: Laps) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!laps.inProgress) {
            manager.cancel(ID)
            return
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) return

        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                context.getString(R.string.laps_channel),
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, CounterActivity::class.java)
                .putExtra(CounterActivity.EXTRA_RITE, rite.name)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val text = context.getString(R.string.rite_progress, context.riteName(rite), "${laps.done}")
        val notification = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_laps)
            .setContentTitle(text)
            .setContentIntent(open)
            .setCategory(NotificationCompat.CATEGORY_WORKOUT)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setTimeoutAfter(Laps.KEEP_MS)
        OngoingActivity.Builder(context, ID, notification)
            .setStaticIcon(R.drawable.ic_laps)
            .setTouchIntent(open)
            .setStatus(Status.Builder().addTemplate(text).build())
            .build()
            .apply(context)
        manager.notify(ID, notification.build())
    }
}
