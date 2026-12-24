package com.example.noor

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.View
import android.view.WindowManager

/**
 * Some phones (Transsion's "Hiber" among them) freeze a closed app and hold its
 * alarms until it is opened. A foreground service alone is frozen too; with a
 * one pixel overlay window the app is left running. Off unless the user asks.
 */
class KeepAliveService : Service() {
    private var view: View? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startForeground(NOTIFICATION_ID, buildNotification())
        running = true
        // Switched off before it finished starting, or the permission was withdrawn.
        if (!isOn(this) || !Settings.canDrawOverlays(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (view == null) {
            view = View(this).also {
                getSystemService(WindowManager::class.java).addView(
                    it,
                    WindowManager.LayoutParams(
                        1,
                        1,
                        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
                        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                            WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
                        PixelFormat.TRANSLUCENT,
                    ),
                )
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        view?.let { getSystemService(WindowManager::class.java).removeView(it) }
        view = null
        running = false
        super.onDestroy()
    }

    private fun buildNotification(): Notification {
        getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(CHANNEL_ID, "Reminders on time", NotificationManager.IMPORTANCE_MIN),
        )
        val open = PendingIntent.getActivity(
            this,
            0,
            packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_IMMUTABLE,
        )
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("Nūr is keeping your reminders on time")
            .setContentText("Turn this off in Nūr's settings.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }

    companion object {
        private const val CHANNEL_ID = "keep_alive"
        private const val NOTIFICATION_ID = 61002
        private const val PREFS = "keep_alive"
        private const val KEY = "on"
        private var running = false

        private fun prefs(context: Context) =
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        /** Transsion phones, the only ones the freezing has been seen and fixed on. */
        fun isNeeded(): Boolean {
            val maker = Build.MANUFACTURER.lowercase()
            return listOf("infinix", "tecno", "itel").any { it in maker }
        }

        fun isOn(context: Context): Boolean = prefs(context).getBoolean(KEY, false)

        /** Returns whether it is now on; it cannot be without the overlay permission. */
        fun set(context: Context, on: Boolean): Boolean {
            val allowed = on &&
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                Settings.canDrawOverlays(context)
            prefs(context).edit().putBoolean(KEY, allowed).apply()
            if (allowed) {
                ensureRunning(context)
            } else if (running) {
                context.stopService(Intent(context, KeepAliveService::class.java))
            }
            return allowed
        }

        fun ensureRunning(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !isOn(context)) return
            if (!Settings.canDrawOverlays(context)) return
            context.startForegroundService(Intent(context, KeepAliveService::class.java))
        }
    }
}
