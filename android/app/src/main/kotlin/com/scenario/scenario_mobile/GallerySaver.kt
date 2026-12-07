package com.scenario.scenario_mobile

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import java.io.File
import java.io.IOException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Saves a finished image file into the shared `Pictures/Scenario` collection,
 * where every gallery app finds it and where it outlives the app's own
 * storage (and the app itself).
 *
 * The bytes are copied as they are — no decoding, no re-encoding — so the
 * saved picture is exactly the one received.
 *
 * Android 10 and later: a MediaStore insert into the Images collection with
 * `RELATIVE_PATH` = `Pictures/Scenario/`, held `IS_PENDING` while the bytes
 * are written and published only once they all are. No permission: an app
 * may always add its own media there. A name already taken in the folder is
 * made unique by MediaStore itself (" (1)", " (2)"…); the name it settled on
 * is read back.
 *
 * Android 7–9 (minSdk 24): MediaStore has no relative paths yet, so the file
 * is written to the public Pictures/Scenario folder directly (with
 * WRITE_EXTERNAL_STORAGE, requested by [MainActivity]), under a name made
 * unique here, and then indexed by the media scanner — success is reported
 * only once the scanner has handed back its MediaStore entry.
 *
 * Blocking: call off the main thread.
 */
class GallerySaver(private val context: Context) {
    data class Saved(val uri: String, val name: String, val relativePath: String)

    fun save(source: File, name: String, mimeType: String): Saved {
        if (!source.isFile || source.length() == 0L) throw IOException("Nothing to save")
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveToMediaStore(source, name, mimeType)
        } else {
            saveToPublicFolder(source, name, mimeType)
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveToMediaStore(source: File, name: String, mimeType: String): Saved {
        val resolver = context.contentResolver
        val pending = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(MediaStore.MediaColumns.RELATIVE_PATH, "$RELATIVE_PATH/")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val collection =
            MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = resolver.insert(collection, pending)
            ?: throw IOException("MediaStore did not create the image")
        try {
            val out = resolver.openOutputStream(uri, "w")
                ?: throw IOException("MediaStore gave no stream to write to")
            out.use { stream -> source.inputStream().use { it.copyTo(stream) } }
            val publish = ContentValues().apply {
                put(MediaStore.MediaColumns.IS_PENDING, 0)
            }
            if (resolver.update(uri, publish, null, null) < 1) {
                throw IOException("MediaStore did not publish the image")
            }
        } catch (error: Exception) {
            // Never leave a half-written or hidden entry behind.
            resolver.delete(uri, null, null)
            throw error
        }
        val finalName = resolver.query(
            uri,
            arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
            null,
            null,
            null,
        )?.use { c -> if (c.moveToFirst()) c.getString(0) else null } ?: name
        return Saved(uri.toString(), finalName, RELATIVE_PATH)
    }

    @Suppress("DEPRECATION") // The public folder is the API for Android 9 and earlier.
    private fun saveToPublicFolder(source: File, name: String, mimeType: String): Saved {
        val folder = File(
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES),
            ALBUM,
        )
        if (!folder.isDirectory && !folder.mkdirs()) {
            throw IOException("Could not create the Pictures/$ALBUM folder")
        }
        val target = uniqueFile(folder, name)
        try {
            source.copyTo(target, overwrite = false)
        } catch (error: Exception) {
            target.delete()
            throw error
        }

        val indexed = CountDownLatch(1)
        var entry: Uri? = null
        MediaScannerConnection.scanFile(
            context,
            arrayOf(target.absolutePath),
            arrayOf(mimeType),
        ) { _, uri ->
            entry = uri
            indexed.countDown()
        }
        indexed.await(SCAN_TIMEOUT_SECONDS, TimeUnit.SECONDS)
        val uri = entry
        if (uri == null) {
            // Not in the gallery, so not saved as far as the user can tell.
            target.delete()
            throw IOException("The media scanner did not index the image")
        }
        return Saved(uri.toString(), target.name, RELATIVE_PATH)
    }

    /** [name] in [folder], or "name (1).ext", "name (2).ext"… if taken. */
    private fun uniqueFile(folder: File, name: String): File {
        var candidate = File(folder, name)
        if (!candidate.exists()) return candidate
        val dot = name.lastIndexOf('.')
        val stem = if (dot > 0) name.substring(0, dot) else name
        val ext = if (dot > 0) name.substring(dot) else ""
        var n = 1
        while (candidate.exists()) {
            candidate = File(folder, "$stem ($n)$ext")
            n++
        }
        return candidate
    }

    companion object {
        const val ALBUM = "Scenario"
        val RELATIVE_PATH = "${Environment.DIRECTORY_PICTURES}/$ALBUM"
        private const val SCAN_TIMEOUT_SECONDS = 15L
    }
}
