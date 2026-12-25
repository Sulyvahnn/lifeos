package dev.lifeos.lifeos_app

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val UPDATER_CHANNEL = "dev.lifeos.lifeos_app/app_updater"
        private const val QUICK_ADD_CHANNEL = "dev.lifeos.lifeos_app/quick_add_deeplink"
        private const val NOTIFICATIONS_CHANNEL = "dev.lifeos.lifeos_app/notifications"
        private const val PHOTO_LINKS_CHANNEL = "dev.lifeos.lifeos_app/photo_links"
        private const val REQUEST_CODE_NOTIFICATIONS = 4103

        private val mainHandler = Handler(Looper.getMainLooper())

        @Volatile
        private var notificationChannel: MethodChannel? = null

        fun dispatchNotificationAction(
            stateId: String,
            action: String,
            snoozeMinutes: Int?,
        ): Boolean {
            val channel = notificationChannel ?: return false
            val payload = mutableMapOf<String, Any?>(
                "stateId" to stateId,
                "action" to action,
            )
            if (snoozeMinutes != null) {
                payload["snoozeMinutes"] = snoozeMinutes
            }
            mainHandler.post {
                channel.invokeMethod("onNotificationAction", payload)
            }
            return true
        }
    }

    private var quickAddChannel: MethodChannel? = null
    private var pendingQuickAddUri: String? = null
    private var photoHandler: MediaStorePhotoHandler? = null
    private var pendingNotificationPermissionResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isNavigationBarContrastEnforced = false
            window.isStatusBarContrastEnforced = false
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val uriString = extractQuickAddUri(intent)
        if (uriString != null) {
            val channel = quickAddChannel
            if (channel != null) {
                channel.invokeMethod("onQuickAddUri", uriString)
            } else {
                pendingQuickAddUri = uriString
            }
        }
    }

    override fun onDestroy() {
        notificationChannel = null
        quickAddChannel = null
        photoHandler = null
        pendingNotificationPermissionResult = null
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (photoHandler?.onRequestPermissionsResult(requestCode, grantResults) == true) {
            return
        }
        if (requestCode == REQUEST_CODE_NOTIFICATIONS) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingNotificationPermissionResult?.success(granted)
            pendingNotificationPermissionResult = null
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun extractQuickAddUri(intent: Intent?): String? {
        val data = intent?.data ?: return null
        return if (data.scheme == "lifeos" && data.host == "quick-add") {
            data.toString()
        } else {
            null
        }
    }

    private fun hasNotificationPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingQuickAddUri = pendingQuickAddUri ?: extractQuickAddUri(intent)
        quickAddChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            QUICK_ADD_CHANNEL,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumeInitialUri" -> {
                        val value = pendingQuickAddUri
                        pendingQuickAddUri = null
                        result.success(value)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        val handler = MediaStorePhotoHandler(this)
        photoHandler = handler
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PHOTO_LINKS_CHANNEL,
        ).setMethodCallHandler(handler)

        notificationChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            NOTIFICATIONS_CHANNEL,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasNotificationPermission" -> {
                        result.success(hasNotificationPermission())
                    }

                    "requestNotificationPermission" -> {
                        if (hasNotificationPermission() ||
                            Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU
                        ) {
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        pendingNotificationPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            REQUEST_CODE_NOTIFICATIONS,
                        )
                    }

                    "canScheduleExactAlarms" -> {
                        result.success(LifeOsAlarmStore.canScheduleExactAlarms(this))
                    }

                    "openExactAlarmSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                                val intent = Intent(
                                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                    Uri.parse("package:$packageName"),
                                ).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("EXACT_ALARM_SETTINGS_ERROR", e.message, null)
                        }
                    }

                    "scheduleAlarm" -> {
                        try {
                            val notificationId = call.argument<Number>("notificationId")?.toInt()
                                ?: return@setMethodCallHandler result.error(
                                    "INVALID_ARGS",
                                    "Missing notificationId",
                                    null,
                                )
                            val stateId = call.argument<String>("stateId")
                                ?: return@setMethodCallHandler result.error(
                                    "INVALID_ARGS",
                                    "Missing stateId",
                                    null,
                                )
                            val entityType = call.argument<String>("entityType") ?: "task"
                            val entityId = call.argument<String>("entityId") ?: ""
                            val title = call.argument<String>("title") ?: "LifeOS reminder"
                            val body = call.argument<String>("body") ?: ""
                            val fireAtUtc = call.argument<Number>("fireAtUtc")?.toLong()
                                ?: return@setMethodCallHandler result.error(
                                    "INVALID_ARGS",
                                    "Missing fireAtUtc",
                                    null,
                                )
                            val channelId = call.argument<String>("channelId")
                                ?: LifeOsAlarmStore.CHANNEL_REMINDERS
                            val alarm = StoredAlarm(
                                notificationId = notificationId,
                                stateId = stateId,
                                entityType = entityType,
                                entityId = entityId,
                                title = title,
                                body = body,
                                fireAtUtc = fireAtUtc,
                                channelId = channelId,
                            )
                            result.success(LifeOsAlarmStore.scheduleExactAlarm(this, alarm))
                        } catch (e: Exception) {
                            result.error("SCHEDULE_ALARM_ERROR", e.message, null)
                        }
                    }

                    "cancelAlarm" -> {
                        val notificationId = call.argument<Number>("notificationId")?.toInt()
                        if (notificationId != null) {
                            LifeOsAlarmStore.cancelAlarm(this, notificationId)
                        }
                        result.success(true)
                    }

                    "consumePendingActions" -> {
                        result.success(LifeOsAlarmStore.consumePendingActions(this))
                    }

                    else -> result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppVersion" -> {
                        try {
                            val packageInfo = packageManager.getPackageInfo(packageName, 0)
                            val versionName = packageInfo.versionName ?: "0.0.0"
                            val buildNumber = PackageInfoCompat.getLongVersionCode(packageInfo).toInt()
                            result.success(
                                mapOf(
                                    "versionName" to versionName,
                                    "buildNumber" to buildNumber,
                                ),
                            )
                        } catch (e: Exception) {
                            result.error("VERSION_ERROR", e.message, null)
                        }
                    }

                    "canInstallPackages" -> {
                        val allowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            packageManager.canRequestPackageInstalls()
                        } else {
                            true
                        }
                        result.success(allowed)
                    }

                    "openInstallPermissionSettings" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                val intent = Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName"),
                                ).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(intent)
                            }
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("PERMISSION_SETTINGS_ERROR", e.message, null)
                        }
                    }

                    "installApk" -> {
                        val filePath = call.argument<String>("filePath")
                        if (filePath.isNullOrBlank()) {
                            result.error("INVALID_PATH", "APK filePath is missing.", null)
                            return@setMethodCallHandler
                        }
                        val apkFile = File(filePath)
                        if (!apkFile.exists() || !apkFile.isFile) {
                            result.error("FILE_NOT_FOUND", "APK file does not exist.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = FileProvider.getUriForFile(
                                this,
                                "${applicationContext.packageName}.fileprovider",
                                apkFile,
                            )
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(uri, "application/vnd.android.package-archive")
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("INSTALL_ERROR", e.message, null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
