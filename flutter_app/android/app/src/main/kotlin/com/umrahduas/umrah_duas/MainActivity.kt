package com.umrahduas.umrah_duas

import android.Manifest
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.umrahduas/native_android"
    private val notifPermRequestCode = 9001
    private var nativeChannel: MethodChannel? = null
    private var pendingWidgetHandoff: Map<String, Any>? = null
    private var pendingOpenTab: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIncomingIntent(intent, notifyFlutterNow = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent, notifyFlutterNow = true)
    }

    private fun handleIncomingIntent(intent: Intent?, notifyFlutterNow: Boolean) {
        if (intent == null) return

        // 1. Deep-link tab navigation (e.g. Khatma notification -> "quran", Pre-Prayer -> "qibla")
        val openTab = intent.getStringExtra(PrayerAlarmReceiver.EXTRA_OPEN_TAB)
        if (!openTab.isNullOrBlank()) {
            intent.removeExtra(PrayerAlarmReceiver.EXTRA_OPEN_TAB)
            val ch = nativeChannel
            if (notifyFlutterNow && ch != null) {
                pendingOpenTab = null
                runOnUiThread { ch.invokeMethod("onOpenTab", openTab) }
            } else {
                pendingOpenTab = openTab
            }
        }

        // 2. Adhkar widget audio handoff
        val fromWidget = intent.getBooleanExtra(DuaHomeWidgetProvider.EXTRA_FROM_ADHKAR_WIDGET, false)
        if (!fromWidget) return
        intent.removeExtra(DuaHomeWidgetProvider.EXTRA_FROM_ADHKAR_WIDGET)

        val snapshot = DuaHomeWidgetProvider.getPlaybackSnapshot(applicationContext)
        if (snapshot.wasPlaying) {
            AdhkarAutoplayService.stopImmediatelyIfRunning(applicationContext)
        }

        val payload = mapOf<String, Any>(
            "wasPlaying" to snapshot.wasPlaying,
            "isMorning" to snapshot.isMorning,
            "mode" to snapshot.mode.key,
            "index" to snapshot.index,
            "currentRep" to snapshot.currentRep,
        )

        val ch = nativeChannel
        if (notifyFlutterNow && ch != null) {
            pendingWidgetHandoff = null
            runOnUiThread {
                ch.invokeMethod("onWidgetHandoff", payload)
            }
        } else {
            pendingWidgetHandoff = payload
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        nativeChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "consumePendingWidgetHandoff" -> {
                    val data = pendingWidgetHandoff
                    pendingWidgetHandoff = null
                    result.success(data)
                }

                "consumePendingOpenTab" -> {
                    val tab = pendingOpenTab
                    pendingOpenTab = null
                    result.success(tab)
                }

                "stopWidgetAutoplay" -> {
                    AdhkarAutoplayService.stopImmediatelyIfRunning(applicationContext)
                    result.success(true)
                }

                "setLanguage" -> {
                    AppLanguage.save(applicationContext, call.argument<String>("code") ?: "ar")
                    DuaHomeWidgetProvider.refreshAllWidgets(applicationContext)
                    PrayerTimesWidgetProvider.refreshAllWidgets(applicationContext)
                    AdhkarReminderReceiver.refreshChannelText(applicationContext)
                    AdhkarAutoplayService.refreshChannelText(applicationContext)
                    AzanPlaybackService.refreshChannelText(applicationContext)
                    PrayerAlarmReceiver.refreshChannelText(applicationContext)
                    result.success(true)
                }

                // Dialler for tel: (the user still presses call, so no
                // permission is needed) and the browser or store for https:.
                "openLink" -> {
                    val uri = Uri.parse(call.argument<String>("uri") ?: "")
                    val action = when (uri.scheme) {
                        "tel" -> Intent.ACTION_DIAL
                        "https" -> Intent.ACTION_VIEW
                        else -> null
                    }
                    val opened = action != null && try {
                        startActivity(Intent(action, uri))
                        true
                    } catch (_: ActivityNotFoundException) {
                        false
                    }
                    result.success(opened)
                }

                "shareText" -> {
                    val text = call.argument<String>("text") ?: ""
                    val subject = call.argument<String>("subject") ?: ""
                    val shared = if (text.isNotBlank()) {
                        try {
                            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_TEXT, text)
                                if (subject.isNotBlank()) putExtra(Intent.EXTRA_SUBJECT, subject)
                            }
                            startActivity(Intent.createChooser(sendIntent, subject.ifBlank { null }))
                            true
                        } catch (_: Exception) {
                            false
                        }
                    } else {
                        false
                    }
                    result.success(shared)
                }

                "shareImage" -> {
                    val png = call.argument<ByteArray>("png")
                    val filename = call.argument<String>("filename") ?: "rafik.png"
                    result.success(png != null && shareImage(png, filename))
                }

                "updateHomeWidget" -> {
                    DuaHomeWidgetProvider.refreshAllWidgets(applicationContext)
                    result.success(true)
                }

                "setWidgetFontSize" -> {
                    val fontSize = (call.argument<Double>("fontSize") ?: 26.0).toFloat()
                    DuaHomeWidgetProvider.saveFontSizeAndRefresh(applicationContext, fontSize)
                    result.success(true)
                }

                "updatePrayerWidget" -> {
                    val lat = call.argument<Double>("lat") ?: 21.4225
                    val lng = call.argument<Double>("lng") ?: 39.8262
                    val utcOffset = call.argument<Double>("utcOffset") ?: 3.0
                    val useDeviceTz = call.argument<Boolean>("useDeviceTz") ?: false
                    val cityLabel = call.argument<String>("cityLabel")
                        ?: AppLanguage.localized(applicationContext)
                            .getString(R.string.default_city)
                    val methodKey = call.argument<String>("methodKey") ?: "ummAlQura"
                    val madhabKey = call.argument<String>("madhabKey") ?: "shafi"
                    val adjustments = call.argument<List<Int>>("adjustments") ?: emptyList()

                    // First, so that the refresh below already uses it.
                    PrayerTimeEngine.saveHijriAdjustment(
                        applicationContext,
                        call.argument<Int>("hijriAdjustment") ?: 0,
                    )
                    PrayerTimesWidgetProvider.saveLocationAndRefresh(
                        applicationContext,
                        lat,
                        lng,
                        utcOffset,
                        useDeviceTz,
                        cityLabel,
                        methodKey,
                        madhabKey,
                        adjustments,
                    )
                    result.success(true)
                }

                "scheduleReminders" -> {
                    requestNotificationPermissionIfNeeded()
                    val morningEnabled = call.argument<Boolean>("morningEnabled") ?: false
                    val morningHour = call.argument<Int>("morningHour") ?: 6
                    val morningMinute = call.argument<Int>("morningMinute") ?: 0
                    val eveningEnabled = call.argument<Boolean>("eveningEnabled") ?: false
                    val eveningHour = call.argument<Int>("eveningHour") ?: 17
                    val eveningMinute = call.argument<Int>("eveningMinute") ?: 0
                    val fridayEnabled = call.argument<Boolean>("fridayEnabled") ?: false

                    AdhkarReminderReceiver.saveAndScheduleAll(
                        applicationContext,
                        morningEnabled,
                        morningHour,
                        morningMinute,
                        eveningEnabled,
                        eveningHour,
                        eveningMinute,
                        fridayEnabled,
                    )
                    result.success(true)
                }

                "scheduleAzanReminders" -> {
                    requestNotificationPermissionIfNeeded()
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    val rawPrayers = call.argument<List<Boolean>>("prayers")
                    val prayers = BooleanArray(5) { idx ->
                        if (rawPrayers != null && idx < rawPrayers.size) rawPrayers[idx] else true
                    }
                    val preMinutes = call.argument<Int>("preMinutes") ?: 0
                    val muadhinId = call.argument<String>("muadhinId") ?: "makkah"

                    PrayerAlarmReceiver.saveAzanConfigAndSchedule(
                        applicationContext,
                        enabled,
                        prayers,
                        preMinutes,
                        muadhinId,
                    )
                    result.success(true)
                }

                "testAzan" -> {
                    requestNotificationPermissionIfNeeded()
                    val muadhinId = call.argument<String>("muadhinId") ?: "makkah"
                    AzanPlaybackService.startAzan(applicationContext, 0, muadhinId, isTest = true)
                    result.success(true)
                }

                "stopAzan" -> {
                    AzanPlaybackService.stopIfRunning(applicationContext)
                    result.success(true)
                }

                "scheduleKhatmaReminder" -> {
                    val active = call.argument<Boolean>("active") ?: false
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    if (active && enabled) {
                        requestNotificationPermissionIfNeeded()
                    }
                    val hour = call.argument<Int>("hour") ?: 20
                    val minute = call.argument<Int>("minute") ?: 0
                    val dayNumber = call.argument<Int>("dayNumber") ?: 1
                    val totalDays = call.argument<Int>("totalDays") ?: 30
                    val targetPlace = call.argument<String>("targetPlace") ?: ""
                    val remainingJuzText = call.argument<String>("remainingJuzText") ?: ""
                    val todayDone = call.argument<Boolean>("todayDone") ?: false

                    PrayerAlarmReceiver.saveKhatmaConfigAndSchedule(
                        applicationContext,
                        active,
                        enabled,
                        hour,
                        minute,
                        dayNumber,
                        totalDays,
                        targetPlace,
                        remainingJuzText,
                        todayDone,
                    )
                    result.success(true)
                }

                "sendTestNotification" -> {
                    requestNotificationPermissionIfNeeded()
                    AdhkarReminderReceiver.showNotification(
                        applicationContext,
                        AdhkarReminderReceiver.TYPE_TEST,
                    )
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }

    /**
     * Saves the image to Pictures/Rafik, where the gallery shows it, and offers
     * it to other apps. Before Android 10 this would need a storage permission.
     */
    private fun shareImage(png: ByteArray, filename: String): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        return try {
            val values = ContentValues().apply {
                put(MediaStore.Images.Media.DISPLAY_NAME, filename)
                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                put(
                    MediaStore.Images.Media.RELATIVE_PATH,
                    Environment.DIRECTORY_PICTURES + "/Rafik",
                )
            }
            val uri = contentResolver.insert(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                values,
            ) ?: return false
            val out = contentResolver.openOutputStream(uri) ?: return false
            out.use { it.write(png) }
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(send, null))
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    notifPermRequestCode,
                )
            }
        }
    }
}
