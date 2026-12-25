package dev.lifeos.lifeos_app

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class NotificationActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val notificationId = intent.getIntExtra(LifeOsAlarmStore.EXTRA_NOTIFICATION_ID, 0)
        val stateId = intent.getStringExtra(LifeOsAlarmStore.EXTRA_STATE_ID) ?: return
        val entityType = intent.getStringExtra(LifeOsAlarmStore.EXTRA_ENTITY_TYPE) ?: "task"
        val entityId = intent.getStringExtra(LifeOsAlarmStore.EXTRA_ENTITY_ID) ?: ""

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(notificationId)

        when (action) {
            LifeOsAlarmStore.ACTION_COMPLETE -> {
                LifeOsAlarmStore.removeAlarm(context, notificationId)
                if (!MainActivity.dispatchNotificationAction(stateId, "complete", null)) {
                    LifeOsAlarmStore.enqueuePendingAction(context, stateId, "complete")
                }
            }

            LifeOsAlarmStore.ACTION_SNOOZE_15,
            LifeOsAlarmStore.ACTION_SNOOZE_60 -> {
                val minutes = if (action == LifeOsAlarmStore.ACTION_SNOOZE_15) 15 else 60
                val nextFireAt = System.currentTimeMillis() + minutes * 60_000L
                val existing = LifeOsAlarmStore.getAlarm(context, notificationId)
                val rescheduled = (existing ?: StoredAlarm(
                    notificationId = notificationId,
                    stateId = stateId,
                    entityType = entityType,
                    entityId = entityId,
                    title = "LifeOS reminder",
                    body = "Snoozed reminder",
                    fireAtUtc = nextFireAt,
                    channelId = LifeOsAlarmStore.CHANNEL_REMINDERS,
                )).copy(
                    fireAtUtc = nextFireAt,
                    body = "Snoozed ${minutes}m",
                )
                LifeOsAlarmStore.scheduleExactAlarm(context, rescheduled)
                if (!MainActivity.dispatchNotificationAction(stateId, "snooze", minutes)) {
                    LifeOsAlarmStore.enqueuePendingAction(context, stateId, "snooze", minutes)
                }
            }

            LifeOsAlarmStore.ACTION_DISMISS -> {
                LifeOsAlarmStore.removeAlarm(context, notificationId)
                if (!MainActivity.dispatchNotificationAction(stateId, "dismiss", null)) {
                    LifeOsAlarmStore.enqueuePendingAction(context, stateId, "dismiss")
                }
            }
        }
    }
}
