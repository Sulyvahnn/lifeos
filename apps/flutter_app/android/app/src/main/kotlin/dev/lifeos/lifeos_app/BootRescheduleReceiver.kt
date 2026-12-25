package dev.lifeos.lifeos_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootRescheduleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            val now = System.currentTimeMillis()
            val alarms = LifeOsAlarmStore.getAllAlarms(context)
            for (alarm in alarms) {
                if (alarm.fireAtUtc > now) {
                    LifeOsAlarmStore.scheduleExactAlarm(context, alarm)
                } else {
                    LifeOsAlarmStore.removeAlarm(context, alarm.notificationId)
                }
            }
        }
    }
}
