package com.example.time_tracker

import android.app.Notification
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.net.HttpURLConnection
import java.net.URL
import com.istornz.live_activities.LiveActivityManager

class CustomLiveActivityManager(context: Context) :
    LiveActivityManager(context) {
    private val context: Context = context.applicationContext
    private val pendingIntent = PendingIntent.getActivity(
        context, 200, Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
        }, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )

    private val remoteViews = RemoteViews(
        context.packageName, R.layout.live_activity
    )

    // This function will update the RemoteViews with the data
    private suspend fun updateRemoteViews(
        hours: String,
        minutes: String,
        seconds: String,
    ) {
        remoteViews.setTextViewText(R.id.time, "$hours:$minutes:$seconds")
    }


    // This function will be called by the plugin to build the notification
    // [notification] is the Notification.Builder instance used by the plugin
    // [event] is the event type ("create" or "update")
    // [data] is the data passed to the plugin
    override suspend fun buildNotification(
        notification: Notification.Builder,
        event: String,
        data: Map<String, Any>
    ): Notification {
        val hours = data["hours"] as String
        val minutes = data["minutes"] as String
        val seconds = data["seconds"] as String

        updateRemoteViews(
            hours,
            minutes,
            seconds,
        )

        return notification
            .setSmallIcon(R.drawable.ic_notification)
            .setOngoing(true)
            .setContentTitle("Stopwatch")
            .setContentIntent(pendingIntent)
            .setContentText("$hours:$minutes:$seconds")
            .setStyle(Notification.DecoratedCustomViewStyle())
            .setCustomContentView(remoteViews) // Collapsed view
            .setCustomBigContentView(remoteViews) // Expanded view
            .setPriority(Notification.PRIORITY_LOW)
            .setCategory(Notification.CATEGORY_EVENT)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .build()
    }
}