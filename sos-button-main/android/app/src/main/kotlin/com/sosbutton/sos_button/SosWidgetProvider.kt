package com.sosbutton.sos_button

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * App widget that shows a single big "SOS" button on the user's home screen.
 * Tapping launches MainActivity with the extra `trigger_sos = true`, which the
 * Flutter side reads to fire the SOS flow.
 */
class SosWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray
    ) {
        for (id in ids) {
            val intent = Intent(context, MainActivity::class.java).apply {
                action = ACTION_TRIGGER_SOS
                putExtra("trigger_sos", true)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP
            }
            val pi = PendingIntent.getActivity(
                context,
                id,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val views = RemoteViews(context.packageName, R.layout.sos_widget_layout)
            views.setOnClickPendingIntent(R.id.sos_widget_root, pi)
            manager.updateAppWidget(id, views)
        }
    }

    companion object {
        const val ACTION_TRIGGER_SOS = "com.sosbutton.sos_button.TRIGGER_SOS"
    }
}
