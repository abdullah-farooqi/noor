package com.example.noor

import android.app.AlarmManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.media.AudioManager
import android.media.RingtoneManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private companion object {
        const val PICK_SOUND = 4201
    }

    private val channelName = "noor/battery"
    private val prayerGateChannelName = "com.noor.app/prayer_gate_overlay"
    private val prayerGateEventsName = "com.noor.app/prayer_gate_overlay_events"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isIgnoringBatteryOptimizations" -> {
                        result.success(isIgnoringBatteryOptimizations())
                    }
                    "openBatteryOptimizationSettings" -> {
                        result.success(openBatteryOptimizationSettings())
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noor/adhan")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickSound" -> pickAlarmSound(call.argument("current"), result)
                    "showVolume" -> {
                        (getSystemService(AUDIO_SERVICE) as AudioManager).adjustStreamVolume(
                            AudioManager.STREAM_ALARM,
                            AudioManager.ADJUST_SAME,
                            AudioManager.FLAG_SHOW_UI,
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            prayerGateEventsName,
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                PrayerGateEventBridge.attach(events)
            }

            override fun onCancel(arguments: Any?) {
                PrayerGateEventBridge.eventSink = null
            }
        })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, prayerGateChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkOverlayPermission" -> {
                        result.success(canDrawOverlays())
                    }
                    "requestOverlayPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName"),
                            )
                            startActivity(intent)
                        }
                        result.success(null)
                    }
                    "checkUsageStatsPermission" -> {
                        result.success(
                            PrayerGateMonitorService.hasUsageStatsPermission(this),
                        )
                    }
                    "requestUsageStatsPermission" -> {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                        startActivity(intent)
                        result.success(null)
                    }
                    "getInstalledApps" -> {
                        // Run on IO thread — loading icons for every installed app
                        // is slow and must not block the main/platform thread.
                        CoroutineScope(Dispatchers.IO).launch {
                            val apps = getLaunchableApps()
                            withContext(Dispatchers.Main) {
                                result.success(apps)
                            }
                        }
                    }
                    "startMonitoring" -> {
                        val blocked =
                            call.argument<List<String>>("blockedPackages") ?: emptyList()
                        val prayerName = call.argument<String>("prayerName") ?: ""
                        val graceBypass =
                            call.argument<Boolean>("graceBypassAvailable") ?: false
                        PrayerGateMonitorService.start(
                            this,
                            blocked,
                            prayerName,
                            graceBypass,
                        )
                        result.success(null)
                    }
                    "stopMonitoring" -> {
                        PrayerGateAlarms.markReleased(this)
                        PrayerGateMonitorService.stop(this)
                        result.success(null)
                    }
                    "scheduleGateWindow" -> {
                        val startMs = call.argument<Long>("startMs") ?: run {
                            result.error("INVALID_ARG", "startMs missing", null)
                            return@setMethodCallHandler
                        }
                        val endMs = call.argument<Long>("endMs") ?: run {
                            result.error("INVALID_ARG", "endMs missing", null)
                            return@setMethodCallHandler
                        }
                        val prayerName =
                            call.argument<String>("prayerName") ?: ""
                        val dayOffset =
                            call.argument<Int>("dayOffset") ?: 0
                        val blockedPackages =
                            call.argument<List<String>>("blockedPackages")
                                ?: emptyList()
                        val graceBypass =
                            call.argument<Boolean>("graceBypassAvailable") ?: false

                        // Bug 7: Guard against revoked SCHEDULE_EXACT_ALARM on API 31+.
                        val alarmMgr = getSystemService(ALARM_SERVICE) as AlarmManager
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                            !alarmMgr.canScheduleExactAlarms()) {
                            result.error(
                                "PERMISSION_DENIED",
                                "SCHEDULE_EXACT_ALARM permission not granted",
                                null,
                            )
                            return@setMethodCallHandler
                        }

                        PrayerGateAlarms.schedule(
                            this, startMs, endMs, prayerName, dayOffset, blockedPackages, graceBypass,
                        )
                        result.success(null)
                    }
                    "cancelGateWindow" -> {
                        val prayerName =
                            call.argument<String>("prayerName") ?: ""
                        val dayOffset =
                            call.argument<Int>("dayOffset") ?: 0
                        PrayerGateAlarms.cancel(this, prayerName, dayOffset)
                        result.success(null)
                    }
                    "cancelAllGateWindows" -> {
                        PrayerGateAlarms.cancelAll(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        // Deliver any pending gate action that was stored in the launch Intent
        // (set by PrayerGateMonitorService.sendAndHide when engine was not running).
        deliverPendingGateAction(intent)
    }

    private var soundResult: MethodChannel.Result? = null

    /** The system alarm picker, which also lists files in the Alarms folder. */
    private fun pickAlarmSound(current: String?, result: MethodChannel.Result) {
        soundResult?.success(null)
        soundResult = result
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
            .putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
        if (!current.isNullOrEmpty()) {
            intent.putExtra(
                RingtoneManager.EXTRA_RINGTONE_EXISTING_URI,
                Uri.parse(current),
            )
        }
        try {
            startActivityForResult(intent, PICK_SOUND)
        } catch (e: ActivityNotFoundException) {
            soundResult = null
            result.error("NO_PICKER", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_SOUND) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        @Suppress("DEPRECATION")
        val uri = data?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
        soundResult?.success(
            when {
                resultCode != RESULT_OK || uri == null -> null
                RingtoneManager.isDefault(uri) -> ""
                else -> uri.toString()
            },
        )
        soundResult = null
    }

    // The service keeps the process alive; a sink from a dead engine would
    // swallow overlay button presses.
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        PrayerGateEventBridge.eventSink = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Called when MainActivity is already running (singleTop) and receives a
     * new Intent — e.g. user taps Prayed on the native overlay while Noor is
     * in the background.
     */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        deliverPendingGateAction(intent)
    }

    /** Forwards an overlay button press that arrived through the launch Intent. */
    private fun deliverPendingGateAction(intent: Intent?) {
        val action = intent?.getStringExtra(
            PrayerGateMonitorService.EXTRA_PENDING_GATE_ACTION,
        ) ?: return
        val prayerName = intent.getStringExtra(
            PrayerGateMonitorService.EXTRA_PENDING_PRAYER_NAME,
        ).orEmpty()
        // Clear the extra so it isn't re-delivered on configuration changes.
        intent.removeExtra(PrayerGateMonitorService.EXTRA_PENDING_GATE_ACTION)
        PrayerGateEventBridge.sendAction(action, prayerName)
    }

    private fun getLaunchableApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PackageManager.MATCH_ALL
        } else {
            0
        }

        val activities = pm.queryIntentActivities(intent, flags)
        val seen = linkedSetOf<String>()
        val apps = mutableListOf<Map<String, Any?>>()

        for (resolveInfo in activities) {
            val packageName = resolveInfo.activityInfo.packageName
            if (packageName == this.packageName || !seen.add(packageName)) continue
            val label = resolveInfo.loadLabel(pm)?.toString() ?: packageName

            val icon = resolveInfo.loadIcon(pm)
            val iconBytes = drawableToByteArray(icon)

            apps.add(
                mapOf(
                    "packageName" to packageName,
                    "displayName" to label,
                    "icon" to iconBytes
                ),
            )
        }

        return apps.sortedBy { (it["displayName"] as? String)?.lowercase() }
    }

    private fun drawableToByteArray(drawable: Drawable): ByteArray {
        val bitmap = if (drawable is BitmapDrawable) {
            drawable.bitmap
        } else {
            val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else 1
            val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else 1
            val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bitmap)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bitmap
        }
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        return stream.toByteArray()
    }

    private fun canDrawOverlays(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(this)
        } else {
            true
        }
    }


    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val powerManager = getSystemService(POWER_SERVICE) as PowerManager
        return powerManager.isIgnoringBatteryOptimizations(packageName)
    }

    private fun openBatteryOptimizationSettings(): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
            } else {
                val intent = Intent(Settings.ACTION_SETTINGS)
                startActivity(intent)
            }
            true
        } catch (_: Exception) {
            try {
                val intent = Intent(Settings.ACTION_SETTINGS)
                startActivity(intent)
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}
