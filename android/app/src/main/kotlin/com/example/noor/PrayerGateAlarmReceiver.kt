package com.example.noor

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Fires at the exact wall-clock times scheduled by PrayerGateAlarmScheduler (Dart).
 *
 * Two actions are handled:
 *  • ACTION_START — received at prayer window open time; starts PrayerGateMonitorService.
 *  • ACTION_STOP  — received at prayer window close time; stops PrayerGateMonitorService.
 *
 * Both alarms are scheduled via AlarmManager.setExactAndAllowWhileIdle(), so they fire even
 * when the device is in Doze mode and the Flutter engine is not running.
 */
@Suppress("MISSING_DEPENDENCY_SUPERCLASS_IN_TYPE_ARGUMENT")
class PrayerGateAlarmReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_START -> {
                val blockedPackages =
                    intent.getStringArrayListExtra(EXTRA_BLOCKED_PACKAGES) ?: return
                val prayerName = intent.getStringExtra(EXTRA_PRAYER_NAME).orEmpty()
                val graceBypass = intent.getBooleanExtra(EXTRA_GRACE_BYPASS, false)

                PrayerGateMonitorService.start(
                    context,
                    blockedPackages,
                    prayerName,
                    graceBypass,
                )
            }

            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                PrayerGateAlarms.restore(context)
                KeepAliveService.ensureRunning(context)
            }

            ACTION_STOP -> {
                // One window ends as the next starts; a late STOP must not kill the new one.
                val ending = intent.getStringExtra(EXTRA_PRAYER_NAME)
                val running = PrayerGateMonitorService.activePrayer
                if (running == null || running == ending) {
                    PrayerGateMonitorService.stop(context)
                }
            }
        }
    }

    companion object {
        const val ACTION_START = "com.example.noor.PRAYER_GATE_START"
        const val ACTION_STOP  = "com.example.noor.PRAYER_GATE_STOP"

        const val EXTRA_BLOCKED_PACKAGES = "blockedPackages"
        const val EXTRA_PRAYER_NAME      = "prayerName"
        const val EXTRA_GRACE_BYPASS     = "graceBypassAvailable"

        /**
         * Stable request-code base for each prayer, used to identify AlarmManager PendingIntents
         * so they can be cancelled or replaced individually.
         *
         * Encoding: base + dayOffset * 10 + 0 (start) / + 1 (stop)
         * dayOffset=0 → today, dayOffset=1 → tomorrow
         * Spacing of 10 per offset ensures no collision across the 5 prayers (×2 intents each).
         */
        fun requestCodeStart(prayerName: String, dayOffset: Int = 0): Int =
            prayerBaseCode(prayerName) + dayOffset * 10

        fun requestCodeStop(prayerName: String, dayOffset: Int = 0): Int =
            prayerBaseCode(prayerName) + dayOffset * 10 + 1

        private fun prayerBaseCode(prayerName: String): Int {
            return when (prayerName.uppercase()) {
                "FAJR"    -> 70100
                "DHUHR"   -> 70200
                "ASR"     -> 70300
                "MAGHRIB" -> 70400
                "ISHA"    -> 70500
                else      -> 70000
            }
        }
    }
}
