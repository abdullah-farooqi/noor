package com.example.noor

import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Process
import android.provider.Settings
import android.view.ContextThemeWrapper
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView

class PrayerGateMonitorService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var blockedPackages: Set<String> = emptySet()
    private var prayerName: String = ""
    private var graceBypassAvailable: Boolean = false
    private var overlayVisible: Boolean = false
    private var lastForegroundPackage: String? = null

    private val pollRunnable = object : Runnable {
        override fun run() {
            pollForegroundApp()
            handler.postDelayed(this, POLL_INTERVAL_MS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        blockedPackages =
            intent?.getStringArrayListExtra(EXTRA_BLOCKED_PACKAGES)?.toSet() ?: emptySet()
        prayerName = intent?.getStringExtra(EXTRA_PRAYER_NAME).orEmpty()
        graceBypassAvailable = intent?.getBooleanExtra(EXTRA_GRACE_BYPASS, false) ?: false

        activePrayer = prayerName
        startForeground(NOTIFICATION_ID, buildNotification())
        startPending = false
        if (stopWhenStarted) {
            stopWhenStarted = false
            activePrayer = null
            stopSelf()
            return START_NOT_STICKY
        }
        handler.removeCallbacks(pollRunnable)
        handler.post(pollRunnable)
        // Redeliver so a system restart does not come back with an empty block list.
        return START_REDELIVER_INTENT
    }

    override fun onDestroy() {
        handler.removeCallbacks(pollRunnable)
        hideOverlay()
        activePrayer = null
        super.onDestroy()
    }

    private fun pollForegroundApp() {
        if (!canDrawOverlays()) {
            hideOverlay()
            return
        }

        val foreground = getForegroundPackage() ?: return
        lastForegroundPackage = foreground

        if (foreground == packageName) {
            hideOverlay()
            return
        }

        if (blockedPackages.contains(foreground)) {
            if (!overlayVisible) {
                showOverlay()
            }
        } else {
            hideOverlay()
        }
    }

    private fun showOverlay() {
        if (overlayVisible || !canDrawOverlays()) return

        hideOverlay()

        val inflater = LayoutInflater.from(
            ContextThemeWrapper(
                this,
                com.google.android.material.R.style.Theme_Material3_Light_NoActionBar,
            ),
        )
        val view = inflater.inflate(R.layout.prayer_gate_overlay, null)
        overlayView = view

        // ── Populate text ──────────────────────────────────────────────────
        val titleFormatted = formatPrayerTitle(prayerName)
        view.findViewById<TextView>(R.id.prayerTitleText).text = titleFormatted
        // Arabic name (new field in updated overlay XML)
        view.findViewById<TextView>(R.id.prayerArabicText)?.text =
            arabicPrayerName(prayerName)
        // Compassionate subtitle copy per prayer
        view.findViewById<TextView>(R.id.prayerSubtitleText).text =
            compassionateSubtitle(prayerName)

        // ── Button listeners ───────────────────────────────────────────────
        view.findViewById<Button>(R.id.btnPrayed).setOnClickListener {
            sendAndHide("prayed")
        }
        view.findViewById<Button>(R.id.btnQaza).setOnClickListener {
            sendAndHide("qaza")
        }
        view.findViewById<Button>(R.id.btnMissed).setOnClickListener {
            sendAndHide("missed")
        }

        val dismissButton = view.findViewById<Button>(R.id.btnDismiss)
        val graceDivider = view.findViewById<View>(R.id.graceDivider)
        if (graceBypassAvailable) {
            dismissButton.visibility = View.VISIBLE
            graceDivider?.visibility = View.VISIBLE
            dismissButton.setOnClickListener { sendAndHide("dismiss") }
        } else {
            dismissButton.visibility = View.GONE
            graceDivider?.visibility = View.GONE
        }

        // ── Window params ──────────────────────────────────────────────────
        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.CENTER
        }

        windowManager?.addView(view, params)
        overlayVisible = true

        // ── Entry animation: card slides up + scrim fades in ───────────────
        handler.post {
            val card = view.findViewById<View>(R.id.overlayCard)
            val scrim = view.findViewById<View>(R.id.scrim)

            // Scrim fade in
            scrim?.animate()
                ?.alpha(1f)
                ?.setDuration(250)
                ?.start()

            // Card slide up from bottom
            card?.animate()
                ?.translationY(0f)
                ?.alpha(1f)
                ?.setDuration(350)
                ?.setInterpolator(android.view.animation.DecelerateInterpolator(2f))
                ?.start()
        }
    }

    private fun hideOverlay() {
        if (!overlayVisible) return
        overlayView?.let { view ->
            runCatching { windowManager?.removeView(view) }
        }
        overlayView = null
        overlayVisible = false
    }

    private fun sendAndHide(action: String) {
        hideOverlay()
        // Queued in the bridge when no engine is listening. Never passed in the
        // launch intent: MainActivity is exported, so any app could send one.
        val listening = PrayerGateEventBridge.eventSink != null
        PrayerGateEventBridge.sendAction(action, prayerName)
        if (listening) return
        val intent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        } ?: return
        startActivity(intent)
    }

    private fun canDrawOverlays(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(this)
        } else {
            true
        }
    }

    private fun getForegroundPackage(): String? {
        if (!hasUsageStatsPermission(this)) return null

        val usageStatsManager =
            getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val end = System.currentTimeMillis()
        // First poll looks far back so an app already open when the window starts is caught.
        val begin = end - if (lastForegroundPackage == null) FIRST_POLL_LOOKBACK_MS else 10_000L

        // BUG FIX: queryUsageStats with INTERVAL_DAILY is slow and inaccurate for polling.
        // Use queryEvents to get the most recent MOVE_TO_FOREGROUND event.
        val events = usageStatsManager.queryEvents(begin, end)
        val event = UsageEvents.Event()
        var lastPackage: String? = null

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) {
                lastPackage = event.packageName
            }
        }
        
        return lastPackage
    }

    private fun formatPrayerTitle(raw: String): String {
        return raw.lowercase().replaceFirstChar { it.titlecase() }
    }

    private fun arabicPrayerName(raw: String): String {
        return when (raw.uppercase()) {
            "FAJR"    -> "صَلَاةُ الْفَجْر"
            "DHUHR"   -> "صَلَاةُ الظُّهْر"
            "ASR"     -> "صَلَاةُ الْعَصْر"
            "MAGHRIB" -> "صَلَاةُ الْمَغْرِب"
            "ISHA"    -> "صَلَاةُ الْعِشَاء"
            else      -> "الصَّلَاة"
        }
    }

    private fun compassionateSubtitle(raw: String): String {
        return when (raw.uppercase()) {
            "FAJR"    -> "Begin your day with Fajr."
            "DHUHR"   -> "Pause your work. Connect with Dhuhr."
            "ASR"     -> "Afternoon light — time for Asr."
            "MAGHRIB" -> "The sun has set. Maghrib is calling."
            "ISHA"    -> "End your day in peace. Isha awaits."
            else      -> "Take a moment to pray."
        }
    }

    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        return builder
            .setContentTitle("Prayer Gate active")
            .setContentText("Monitoring selected apps during prayer time.")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setOngoing(true)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Prayer Gate",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Shows when Prayer Gate is monitoring blocked apps."
        }
        val manager = getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(channel)
    }

    companion object {
        var activePrayer: String? = null
            private set

        const val EXTRA_BLOCKED_PACKAGES = "blockedPackages"
        const val EXTRA_PRAYER_NAME = "prayerName"
        const val EXTRA_GRACE_BYPASS = "graceBypassAvailable"
        // Held alarms can arrive as start then stop with no gap, and Android
        // crashes an app that stops a foreground service before it is one.
        private var startPending = false
        private var stopWhenStarted = false

        private const val CHANNEL_ID = "prayer_gate_monitor"
        private const val NOTIFICATION_ID = 61001
        private const val POLL_INTERVAL_MS = 1000L
        private const val FIRST_POLL_LOOKBACK_MS = 6 * 60 * 60 * 1000L

        fun start(
            context: Context,
            blockedPackages: List<String>,
            prayerName: String,
            graceBypassAvailable: Boolean,
        ) {
            val intent = Intent(context, PrayerGateMonitorService::class.java).apply {
                putStringArrayListExtra(
                    EXTRA_BLOCKED_PACKAGES,
                    ArrayList(blockedPackages),
                )
                putExtra(EXTRA_PRAYER_NAME, prayerName)
                putExtra(EXTRA_GRACE_BYPASS, graceBypassAvailable)
            }
            stopWhenStarted = false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startPending = true
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        // stopService, not startForegroundService: a stop must never create the service.
        fun stop(context: Context) {
            if (startPending) {
                stopWhenStarted = true
                return
            }
            context.stopService(Intent(context, PrayerGateMonitorService::class.java))
        }

        fun hasUsageStatsPermission(context: Context): Boolean {
            val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            } else {
                @Suppress("DEPRECATION")
                appOps.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName,
                )
            }
            return mode == AppOpsManager.MODE_ALLOWED
        }
    }
}
