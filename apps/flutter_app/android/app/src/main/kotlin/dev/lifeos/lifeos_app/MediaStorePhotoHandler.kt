package dev.lifeos.lifeos_app

import android.Manifest
import android.app.Activity
import android.content.ContentUris
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.util.Size
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MediaStorePhotoHandler(private val activity: Activity) : MethodChannel.MethodCallHandler {
    companion object {
        const val REQUEST_CODE_PHOTOS = 4102
    }

    private var pendingPermissionResult: MethodChannel.Result? = null

    private val requiredPermission: String
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_IMAGES
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    fun hasPhotoPermission(): Boolean {
        return ContextCompat.checkSelfPermission(activity, requiredPermission) ==
            PackageManager.PERMISSION_GRANTED
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != REQUEST_CODE_PHOTOS) return false
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        pendingPermissionResult?.success(granted)
        pendingPermissionResult = null
        return true
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openExternalUrl" -> {
                val url = call.argument<String>("url")
                if (url.isNullOrBlank()) {
                    result.success(false)
                    return
                }
                try {
                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    activity.startActivity(intent)
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            }

            "hasPhotoPermission" -> {
                result.success(hasPhotoPermission())
            }

            "requestPhotoPermission" -> {
                if (hasPhotoPermission()) {
                    result.success(true)
                    return
                }
                pendingPermissionResult = result
                ActivityCompat.requestPermissions(
                    activity,
                    arrayOf(requiredPermission),
                    REQUEST_CODE_PHOTOS,
                )
            }

            "queryMediaStoreByDate" -> {
                if (!hasPhotoPermission()) {
                    result.success(emptyList<Map<String, Any?>>())
                    return
                }
                val startMs = call.argument<Number>("startMs")?.toLong() ?: 0L
                val endMs = call.argument<Number>("endMs")?.toLong() ?: 0L
                try {
                    result.success(queryImages(startMs, endMs))
                } catch (e: Exception) {
                    result.error("MEDIASTORE_ERROR", e.message, null)
                }
            }

            "openContentUri" -> {
                val uriStr = call.argument<String>("contentUri")
                if (uriStr.isNullOrBlank()) {
                    result.success(false)
                    return
                }
                try {
                    val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(Uri.parse(uriStr), "image/*")
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    activity.startActivity(intent)
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun queryImages(startMs: Long, endMs: Long): List<Map<String, Any?>> {
        val items = mutableListOf<Map<String, Any?>>()
        val resolver = activity.contentResolver
        val projection = arrayOf(
            MediaStore.Images.Media._ID,
            MediaStore.Images.Media.DISPLAY_NAME,
            MediaStore.Images.Media.DATE_TAKEN,
            MediaStore.Images.Media.DATE_ADDED,
        )
        val startSec = startMs / 1000L
        val endSec = endMs / 1000L
        val selection =
            "(${MediaStore.Images.Media.DATE_TAKEN} >= ? AND ${MediaStore.Images.Media.DATE_TAKEN} < ?) " +
                "OR ((${MediaStore.Images.Media.DATE_TAKEN} IS NULL OR ${MediaStore.Images.Media.DATE_TAKEN} = 0) " +
                "AND ${MediaStore.Images.Media.DATE_ADDED} >= ? AND ${MediaStore.Images.Media.DATE_ADDED} < ?)"
        val selectionArgs = arrayOf(
            startMs.toString(),
            endMs.toString(),
            startSec.toString(),
            endSec.toString(),
        )
        val sortOrder = "${MediaStore.Images.Media.DATE_TAKEN} DESC, ${MediaStore.Images.Media.DATE_ADDED} DESC"

        resolver.query(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            sortOrder,
        )?.use { cursor ->
            val idCol = cursor.getColumnIndexOrThrow(MediaStore.Images.Media._ID)
            val nameCol = cursor.getColumnIndexOrThrow(MediaStore.Images.Media.DISPLAY_NAME)
            val takenCol = cursor.getColumnIndexOrThrow(MediaStore.Images.Media.DATE_TAKEN)
            val addedCol = cursor.getColumnIndexOrThrow(MediaStore.Images.Media.DATE_ADDED)
            var count = 0
            while (cursor.moveToNext() && count < 60) {
                val id = cursor.getLong(idCol)
                val name = cursor.getString(nameCol) ?: "Photo"
                val taken = cursor.getLong(takenCol)
                val added = cursor.getLong(addedCol) * 1000L
                val contentUri = ContentUris.withAppendedId(
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                    id,
                )
                val thumbBytes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    try {
                        val bmp = resolver.loadThumbnail(contentUri, Size(240, 240), null)
                        val stream = ByteArrayOutputStream()
                        bmp.compress(Bitmap.CompressFormat.JPEG, 72, stream)
                        bmp.recycle()
                        stream.toByteArray()
                    } catch (_: Exception) {
                        null
                    }
                } else {
                    null
                }
                items.add(
                    mapOf(
                        "contentUri" to contentUri.toString(),
                        "displayName" to name,
                        "takenAtMs" to if (taken > 0) taken else added,
                        "thumbnailBytes" to thumbBytes,
                    ),
                )
                count += 1
            }
        }
        return items
    }
}
