package com.example.noor

import io.flutter.plugin.common.EventChannel

object PrayerGateEventBridge {
    var eventSink: EventChannel.EventSink? = null

    // Held until Dart listens, so a cold start does not lose the button press.
    private var pending: Map<String, String>? = null

    fun attach(sink: EventChannel.EventSink?) {
        eventSink = sink
        val event = pending ?: return
        if (sink != null) {
            pending = null
            sink.success(event)
        }
    }

    fun sendAction(action: String, prayerName: String) {
        val event = mapOf("action" to action, "prayerName" to prayerName)
        val sink = eventSink
        if (sink != null) sink.success(event) else pending = event
    }
}
