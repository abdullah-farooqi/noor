package com.example.noor

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

/**
 * Exact START/STOP alarms for each prayer gate window. Each window is also saved
 * so [PrayerGateAlarmReceiver] can re-arm it after a reboot drops all alarms.
 */
object PrayerGateAlarms {
    private const val PREFS = "prayer_gate_windows"
    private const val STATE_PREFS = "prayer_gate_state"
    private const val RELEASED_AT = "releasedAt"
    private val PRAYERS = listOf("FAJR", "DHUHR", "ASR", "MAGHRIB", "ISHA")

    fun schedule(
        context: Context,
        startMs: Long,
        endMs: Long,
        prayerName: String,
        dayOffset: Int,
        blockedPackages: List<String>,
        graceBypassAvailable: Boolean,
    ) {
        val window = JSONObject()
            .put("startMs", startMs)
            .put("endMs", endMs)
            .put("prayerName", prayerName)
            .put("dayOffset", dayOffset)
            .put("blocked", JSONArray(blockedPackages))
            .put("grace", graceBypassAvailable)
        prefs(context).edit().putString("$prayerName-$dayOffset", window.toString()).apply()
        arm(context, startMs, endMs, prayerName, dayOffset, blockedPackages, graceBypassAvailable)
    }

    /** Remembers that the app let the user go, so reboot does not block again. */
    fun markReleased(context: Context) {
        state(context).edit().putLong(RELEASED_AT, System.currentTimeMillis()).apply()
    }

    /** Re-arms saved windows after boot, and starts the monitor if one is open now. */
    fun restore(context: Context) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            !alarmManager.canScheduleExactAlarms()
        ) return

        val now = System.currentTimeMillis()
        for (value in prefs(context).all.values) {
            val w = JSONObject(value as String)
            val startMs = w.getLong("startMs")
            val endMs = w.getLong("endMs")
            if (endMs <= now) continue
            val json = w.getJSONArray("blocked")
            val blocked = List(json.length()) { json.getString(it) }
            val prayer = w.getString("prayerName")
            val grace = w.getBoolean("grace")
            arm(context, startMs, endMs, prayer, w.getInt("dayOffset"), blocked, grace)
            // BOOT_COMPLETED is allowed to start a specialUse foreground service.
            if (startMs <= now && state(context).getLong(RELEASED_AT, 0L) < startMs) PrayerGateMonitorService.start(context, blocked, prayer, grace)
        }
    }

    fun cancel(context: Context, prayerName: String, dayOffset: Int = 0) {
        prefs(context).edit().remove("$prayerName-$dayOffset").apply()
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pairs = listOf(
            PrayerGateAlarmReceiver.ACTION_START to
                PrayerGateAlarmReceiver.requestCodeStart(prayerName, dayOffset),
            PrayerGateAlarmReceiver.ACTION_STOP to
                PrayerGateAlarmReceiver.requestCodeStop(prayerName, dayOffset),
        )
        for ((action, code) in pairs) {
            val intent = Intent(context, PrayerGateAlarmReceiver::class.java).setAction(action)
            PendingIntent.getBroadcast(
                context,
                code,
                intent,
                PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
            )?.let { alarmManager.cancel(it); it.cancel() }
        }
    }

    /** Cancels gate window alarms for all five daily prayers for yesterday (still open), today and tomorrow. */
    fun cancelAll(context: Context) {
        for (prayer in PRAYERS) {
            cancel(context, prayer, 0)
            cancel(context, prayer, 1)
            cancel(context, prayer, 2)
        }
    }

    private fun arm(
        context: Context,
        startMs: Long,
        endMs: Long,
        prayerName: String,
        dayOffset: Int,
        blockedPackages: List<String>,
        graceBypassAvailable: Boolean,
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()

        // An already-open window is left to PrayerGateBloc, which knows whether
        // the prayer was logged or bypassed.
        if (startMs > now) {
            val start = Intent(context, PrayerGateAlarmReceiver::class.java).apply {
                action = PrayerGateAlarmReceiver.ACTION_START
                putStringArrayListExtra(
                    PrayerGateAlarmReceiver.EXTRA_BLOCKED_PACKAGES,
                    ArrayList(blockedPackages),
                )
                putExtra(PrayerGateAlarmReceiver.EXTRA_PRAYER_NAME, prayerName)
                putExtra(PrayerGateAlarmReceiver.EXTRA_GRACE_BYPASS, graceBypassAvailable)
            }
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                startMs,
                broadcast(context, PrayerGateAlarmReceiver.requestCodeStart(prayerName, dayOffset), start),
            )
        }
        if (endMs > now) {
            val stop = Intent(context, PrayerGateAlarmReceiver::class.java)
                .setAction(PrayerGateAlarmReceiver.ACTION_STOP)
                .putExtra(PrayerGateAlarmReceiver.EXTRA_PRAYER_NAME, prayerName)
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                endMs,
                broadcast(context, PrayerGateAlarmReceiver.requestCodeStop(prayerName, dayOffset), stop),
            )
        }
    }

    private fun broadcast(context: Context, code: Int, intent: Intent): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            code,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun state(context: Context) =
        context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE)

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}
