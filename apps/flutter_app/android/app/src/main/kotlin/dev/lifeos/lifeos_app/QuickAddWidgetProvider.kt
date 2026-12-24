package dev.lifeos.lifeos_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

class QuickAddWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.lifeos_quick_add_widget)
            views.setOnClickPendingIntent(
                R.id.widget_btn_quick_add,
                buildDeepLinkIntent(context, "lifeos://quick-add", 1001 + widgetId * 10),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_sleep,
                buildDeepLinkIntent(context, "lifeos://quick-add?schema=sleep", 1002 + widgetId * 10),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_workout,
                buildDeepLinkIntent(context, "lifeos://quick-add?schema=workout", 1003 + widgetId * 10),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_appt,
                buildDeepLinkIntent(context, "lifeos://quick-add?schema=appointment", 1004 + widgetId * 10),
            )
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun buildDeepLinkIntent(
        context: Context,
        uriString: String,
        requestCode: Int,
    ): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uriString), context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
