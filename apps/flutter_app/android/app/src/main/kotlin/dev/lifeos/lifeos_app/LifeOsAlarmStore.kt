package dev.lifeos.lifeos_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject

data class StoredAlarm(
    val notificationId: Int,
    val stateId: String,
    val entityType: String,
    val entityId: String,
    val title: String,
    val body: String,
    val fireAtUtc: Long,
    val channelId: String,
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("notificationId", notificationId)
        put("stateId", stateId)
        put("entityType", entityType)
        put("entityId", entityId)
        put("title", title)
        put("body", body)
        put("fireAtUtc", fireAtUtc)
        put("channelId", channelId)
    }

    companion object {
        fun fromJson(obj: JSONObject): StoredAlarm = StoredAlarm(
            notificationId = obj.getInt("notificationId"),
            stateId = obj.getString("stateId"),
            entityType = obj.getString("entityType"),
            entityId = obj.getString("entityId"),
            title = obj.optString("title", "LifeOS reminder"),
            body = obj.optString("body", ""),
            fireAtUtc = obj.getLong("fireAtUtc"),
            channelId = obj.optString("channelId", LifeOsAlarmStore.CHANNEL_REMINDERS),
        )
    }
}

object LifeOsAlarmStore {
    private const val PREFS_NAME = "lifeos_alarm_store"
    private const val KEY_ALARMS = "scheduled_alarms"
    private const val KEY_PENDING_ACTIONS = "pending_actions"

    const val CHANNEL_REMINDERS = "lifeos_reminders"
    const val CHANNEL_RHYTHM = "lifeos_rhythm"

    const val EXTRA_NOTIFICATION_ID = "notificationId"
    const val EXTRA_STATE_ID = "stateId"
    const val EXTRA_ENTITY_TYPE = "entityType"
    const val EXTRA_ENTITY_ID = "entityId"
    const val EXTRA_TITLE = "title"
    const val EXTRA_BODY = "body"
    const val EXTRA_CHANNEL_ID = "channelId"

    const val ACTION_COMPLETE = "dev.lifeos.lifeos_app.ACTION_COMPLETE"
    const val ACTION_SNOOZE_15 = "dev.lifeos.lifeos_app.ACTION_SNOOZE_15"
    const val ACTION_SNOOZE_60 = "dev.lifeos.lifeos_app.ACTION_SNOOZE_60"
    const val ACTION_DISMISS = "dev.lifeos.lifeos_app.ACTION_DISMISS"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    @Synchronized
    fun saveAlarm(context: Context, alarm: StoredAlarm) {
        val raw = prefs(context).getString(KEY_ALARMS, "{}") ?: "{}"
        val map = try {
            JSONObject(raw)
        } catch (_: Exception) {
            JSONObject()
        }
        map.put(alarm.notificationId.toString(), alarm.toJson())
        prefs(context).edit().putString(KEY_ALARMS, map.toString()).apply()
    }

    @Synchronized
    fun removeAlarm(context: Context, notificationId: Int) {
        val raw = prefs(context).getString(KEY_ALARMS, "{}") ?: "{}"
        val map = try {
            JSONObject(raw)
        } catch (_: Exception) {
            JSONObject()
        }
        map.remove(notificationId.toString())
        prefs(context).edit().putString(KEY_ALARMS, map.toString()).apply()
    }

    @Synchronized
    fun getAllAlarms(context: Context): List<StoredAlarm> {
        val raw = prefs(context).getString(KEY_ALARMS, "{}") ?: "{}"
        val map = try {
            JSONObject(raw)
        } catch (_: Exception) {
            JSONObject()
        }
        val list = mutableListOf<StoredAlarm>()
        val keys = map.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            try {
                list.add(StoredAlarm.fromJson(map.getJSONObject(key)))
            } catch (_: Exception) {
                // Skip corrupted entries safely.
            }
        }
        return list
    }

    @Synchronized
    fun getAlarm(context: Context, notificationId: Int): StoredAlarm? {
        val raw = prefs(context).getString(KEY_ALARMS, "{}") ?: "{}"
        return try {
            val map = JSONObject(raw)
            if (!map.has(notificationId.toString())) return null
            StoredAlarm.fromJson(map.getJSONObject(notificationId.toString()))
        } catch (_: Exception) {
            null
        }
    }

    @Synchronized
    fun enqueuePendingAction(
        context: Context,
        stateId: String,
        action: String,
        snoozeMinutes: Int? = null,
    ) {
        val raw = prefs(context).getString(KEY_PENDING_ACTIONS, "[]") ?: "[]"
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
        val item = JSONObject().apply {
            put("stateId", stateId)
            put("action", action)
            if (snoozeMinutes != null) {
                put("snoozeMinutes", snoozeMinutes)
            }
        }
        arr.put(item)
        prefs(context).edit().putString(KEY_PENDING_ACTIONS, arr.toString()).apply()
    }

    @Synchronized
    fun consumePendingActions(context: Context): List<Map<String, Any?>> {
        val raw = prefs(context).getString(KEY_PENDING_ACTIONS, "[]") ?: "[]"
        prefs(context).edit().putString(KEY_PENDING_ACTIONS, "[]").apply()
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
        val list = mutableListOf<Map<String, Any?>>()
        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            val stateId = obj.optString("stateId")
            val action = obj.optString("action")
            if (stateId.isNotEmpty() && action.isNotEmpty()) {
                val map = mutableMapOf<String, Any?>(
                    "stateId" to stateId,
                    "action" to action,
                )
                if (obj.has("snoozeMinutes")) {
                    map["snoozeMinutes"] = obj.optInt("snoozeMinutes")
                }
                list.add(map)
            }
        }
        return list
    }

    fun canScheduleExactAlarms(context: Context): Boolean {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }
    }

    fun scheduleExactAlarm(context: Context, alarm: StoredAlarm): Boolean {
        saveAlarm(context, alarm)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, NotificationAlarmReceiver::class.java).apply {
            putExtra(EXTRA_NOTIFICATION_ID, alarm.notificationId)
            putExtra(EXTRA_STATE_ID, alarm.stateId)
            putExtra(EXTRA_ENTITY_TYPE, alarm.entityType)
            putExtra(EXTRA_ENTITY_ID, alarm.entityId)
            putExtra(EXTRA_TITLE, alarm.title)
            putExtra(EXTRA_BODY, alarm.body)
            putExtra(EXTRA_CHANNEL_ID, alarm.channelId)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            alarm.notificationId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                !alarmManager.canScheduleExactAlarms()
            ) {
                alarmManager.setAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    alarm.fireAtUtc,
                    pendingIntent,
                )
            } else {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    alarm.fireAtUtc,
                    pendingIntent,
                )
            }
            true
        } catch (_: SecurityException) {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                alarm.fireAtUtc,
                pendingIntent,
            )
            true
        }
    }

    fun cancelAlarm(context: Context, notificationId: Int) {
        removeAlarm(context, notificationId)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, NotificationAlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            notificationId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarmManager.cancel(pendingIntent)
    }
}
