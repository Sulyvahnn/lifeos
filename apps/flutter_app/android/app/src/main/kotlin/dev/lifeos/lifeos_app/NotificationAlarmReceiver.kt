package dev.lifeos.lifeos_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat

class NotificationAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val notificationId = intent.getIntExtra(LifeOsAlarmStore.EXTRA_NOTIFICATION_ID, 0)
        val stateId = intent.getStringExtra(LifeOsAlarmStore.EXTRA_STATE_ID) ?: return
        val entityType = intent.getStringExtra(LifeOsAlarmStore.EXTRA_ENTITY_TYPE) ?: "task"
        val entityId = intent.getStringExtra(LifeOsAlarmStore.EXTRA_ENTITY_ID) ?: ""
        val title = intent.getStringExtra(LifeOsAlarmStore.EXTRA_TITLE) ?: "LifeOS reminder"
        val body = intent.getStringExtra(LifeOsAlarmStore.EXTRA_BODY) ?: ""
        val channelId = intent.getStringExtra(LifeOsAlarmStore.EXTRA_CHANNEL_ID)
            ?: LifeOsAlarmStore.CHANNEL_REMINDERS

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannels(manager)

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val openPending = PendingIntent.getActivity(
            context,
            notificationId,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_popup_reminder)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(openPending)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setDeleteIntent(
                buildActionIntent(
                    context = context,
                    action = LifeOsAlarmStore.ACTION_DISMISS,
                    notificationId = notificationId,
                    stateId = stateId,
                    entityType = entityType,
                    entityId = entityId,
                    requestCode = notificationId + 4,
                ),
            )

        if (entityType == "task" || entityType == "log_node") {
            builder.addAction(
                android.R.drawable.ic_menu_send,
                "Complete",
                buildActionIntent(
                    context = context,
                    action = LifeOsAlarmStore.ACTION_COMPLETE,
                    notificationId = notificationId,
                    stateId = stateId,
                    entityType = entityType,
                    entityId = entityId,
                    requestCode = notificationId + 1,
                ),
            )
        }
        builder.addAction(
            android.R.drawable.ic_lock_idle_alarm,
            "Snooze 15m",
            buildActionIntent(
                context = context,
                action = LifeOsAlarmStore.ACTION_SNOOZE_15,
                notificationId = notificationId,
                stateId = stateId,
                entityType = entityType,
                entityId = entityId,
                requestCode = notificationId + 2,
            ),
        )
        builder.addAction(
            android.R.drawable.ic_lock_idle_alarm,
            "Snooze 1h",
            buildActionIntent(
                context = context,
                action = LifeOsAlarmStore.ACTION_SNOOZE_60,
                notificationId = notificationId,
                stateId = stateId,
                entityType = entityType,
                entityId = entityId,
                requestCode = notificationId + 3,
            ),
        )

        manager.notify(notificationId, builder.build())
    }

    private fun buildActionIntent(
        context: Context,
        action: String,
        notificationId: Int,
        stateId: String,
        entityType: String,
        entityId: String,
        requestCode: Int,
    ): PendingIntent {
        val intent = Intent(context, NotificationActionReceiver::class.java).apply {
            this.action = action
            putExtra(LifeOsAlarmStore.EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(LifeOsAlarmStore.EXTRA_STATE_ID, stateId)
            putExtra(LifeOsAlarmStore.EXTRA_ENTITY_TYPE, entityType)
            putExtra(LifeOsAlarmStore.EXTRA_ENTITY_ID, entityId)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun ensureChannels(manager: NotificationManager) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        if (manager.getNotificationChannel(LifeOsAlarmStore.CHANNEL_REMINDERS) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    LifeOsAlarmStore.CHANNEL_REMINDERS,
                    "Tasks & Appointments",
                    NotificationManager.IMPORTANCE_HIGH,
                ).apply {
                    description = "Exact local reminders for scheduled tasks and appointments."
                },
            )
        }
        if (manager.getNotificationChannel(LifeOsAlarmStore.CHANNEL_RHYTHM) == null) {
            manager.createNotificationChannel(
                NotificationChannel(
                    LifeOsAlarmStore.CHANNEL_RHYTHM,
                    "Daily Rhythm",
                    NotificationManager.IMPORTANCE_DEFAULT,
                ).apply {
                    description = "Optional morning check-in and evening journal nudges."
                },
            )
        }
    }
}
