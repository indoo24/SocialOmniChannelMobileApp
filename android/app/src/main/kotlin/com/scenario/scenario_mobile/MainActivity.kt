package com.scenario.scenario_mobile

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.ContactsContract.CommonDataKinds.Phone
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private var pendingContact: MethodChannel.Result? = null

    /** A save waiting on the storage permission (Android 9 and earlier). */
    private var pendingSave: Pair<MethodCall, MethodChannel.Result>? = null
    private val saveExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CONTACT_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "pickPhone") pickPhone(result) else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, GALLERY_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "saveImage") saveImage(call, result) else result.notImplemented()
            }
    }

    /**
     * Saves the image file at `path` into Pictures/Scenario as `name`
     * (`mimeType`) — see [GallerySaver]. Android 9 and earlier need
     * WRITE_EXTERNAL_STORAGE for the public folder; it is asked for here, at
     * the moment of saving, and never on later versions.
     */
    private fun saveImage(call: MethodCall, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            if (pendingSave != null) {
                result.error("busy", "A save is already waiting for permission.", null)
                return
            }
            pendingSave = call to result
            requestPermissions(
                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                SAVE_IMAGE_REQUEST,
            )
            return
        }
        runSave(call, result)
    }

    private fun runSave(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val name = call.argument<String>("name")
        val mimeType = call.argument<String>("mimeType")
        if (path.isNullOrEmpty() || name.isNullOrEmpty() || mimeType.isNullOrEmpty()) {
            result.error("invalid_args", "path, name and mimeType are required.", null)
            return
        }
        saveExecutor.execute {
            try {
                val saved = GallerySaver(applicationContext).save(File(path), name, mimeType)
                mainHandler.post {
                    result.success(
                        mapOf(
                            "uri" to saved.uri,
                            "name" to saved.name,
                            "relativePath" to saved.relativePath,
                        ),
                    )
                }
            } catch (error: Exception) {
                mainHandler.post {
                    result.error("save_failed", error.message ?: "The image was not saved.", null)
                }
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != SAVE_IMAGE_REQUEST) return
        val (call, result) = pendingSave ?: return
        pendingSave = null
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            runSave(call, result)
        } else {
            result.error("permission_denied", "Storage access was not granted.", null)
        }
    }

    override fun onDestroy() {
        saveExecutor.shutdown()
        super.onDestroy()
    }

    /**
     * Opens the system's phone-number picker. The user picks one number of one
     * contact there, and the result grants this app read access to that single
     * row for the duration of the call: no READ_CONTACTS permission, no prompt,
     * and nothing else of the address book is visible to the app.
     */
    private fun pickPhone(result: MethodChannel.Result) {
        if (pendingContact != null) {
            result.error("busy", "A contact pick is already open.", null)
            return
        }
        val intent = Intent(Intent.ACTION_PICK).apply { type = Phone.CONTENT_TYPE }
        try {
            pendingContact = result
            startActivityForResult(intent, PICK_PHONE_REQUEST)
        } catch (_: ActivityNotFoundException) {
            pendingContact = null
            result.error("unavailable", "No contacts app can pick a number.", null)
        }
    }

    @Deprecated("Activity result API; FlutterActivity is not a ComponentActivity.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_PHONE_REQUEST) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingContact ?: return
        pendingContact = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            contentResolver.query(
                uri,
                arrayOf(Phone.DISPLAY_NAME, Phone.NUMBER, Phone.TYPE, Phone.LABEL),
                null,
                null,
                null,
            )?.use { c ->
                if (!c.moveToFirst()) {
                    result.success(null)
                    return
                }
                val type = if (c.isNull(2)) Phone.TYPE_OTHER else c.getInt(2)
                val label = Phone.getTypeLabel(resources, type, c.getString(3)).toString()
                result.success(
                    mapOf(
                        "name" to (c.getString(0) ?: ""),
                        "phone" to (c.getString(1) ?: ""),
                        "type" to whatsAppType(type),
                        "label" to label,
                    ),
                )
            } ?: result.success(null)
        } catch (_: SecurityException) {
            result.error("denied", "The picked number could not be read.", null)
        }
    }

    /** WhatsApp's phone types; "" for anything it has no word for. */
    private fun whatsAppType(type: Int): String = when (type) {
        Phone.TYPE_MOBILE -> "CELL"
        Phone.TYPE_HOME -> "HOME"
        Phone.TYPE_WORK, Phone.TYPE_WORK_MOBILE -> "WORK"
        Phone.TYPE_MAIN -> "MAIN"
        else -> ""
    }

    private companion object {
        const val CONTACT_CHANNEL = "scenario/contact_picker"
        const val PICK_PHONE_REQUEST = 0x5C07
        const val GALLERY_CHANNEL = "scenario/gallery"
        const val SAVE_IMAGE_REQUEST = 0x5C08
    }
}
