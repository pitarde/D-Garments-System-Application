package com.dinasgarments.app

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Installs a downloaded update of this app with Android's own installer
 * (Ken, 2026-12-26). The session accepts only this app's name, and Android
 * only a file with the same signing key. When it works, Android closes the app.
 */
class UpdateInstaller(private val activity: Activity, messenger: BinaryMessenger) {
    companion object {
        /** The answer Dart is waiting for. */
        private var waiting: MethodChannel.Result? = null

        fun answer(text: String) {
            waiting?.success(text)
            waiting = null
        }
    }

    init {
        MethodChannel(messenger, "dinas_garments/update").setMethodCallHandler { call, result ->
            when (call.method) {
                "allowed" -> result.success(
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                        activity.packageManager.canRequestPackageInstalls(),
                )
                "openSetting" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        activity.startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:${activity.packageName}"),
                            ),
                        )
                    }
                    result.success(null)
                }
                "install" -> {
                    answer("cancelled")
                    waiting = result
                    install(File(call.arguments as String))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun install(file: File) = thread {
        val installer = activity.packageManager.packageInstaller
        var id = -1
        try {
            for (old in installer.mySessions) installer.abandonSession(old.sessionId)
            val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
            params.setAppPackageName(activity.packageName)
            params.setSize(file.length())
            // Android 12 and newer: no question for an update of itself.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
            }
            id = installer.createSession(params)
            installer.openSession(id).use { session ->
                session.openWrite("app.apk", 0, file.length()).use { out ->
                    file.inputStream().use { it.copyTo(out, 1 shl 16) }
                    session.fsync(out)
                }
                // Android fills in the result, so it must be changeable; it can
                // only reach our own receiver.
                val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
                val back = PendingIntent.getBroadcast(
                    activity, id, Intent(activity, InstallResultReceiver::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or mutable,
                )
                session.commit(back.intentSender)
            }
        } catch (e: Exception) {
            if (id != -1) runCatching { installer.abandonSession(id) }
            val full = file.parentFile?.let { it.usableSpace < file.length() * 2 } ?: false
            Handler(Looper.getMainLooper()).post { answer(if (full) "noSpace" else "failed") }
        }
    }
}

/** What Android says about the installation (not reachable for other apps). */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            // Older phones ask "Do you want to update this app?" first.
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                @Suppress("DEPRECATION")
                val ask = intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
                try {
                    context.startActivity(ask!!.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                } catch (e: Exception) {
                    UpdateInstaller.answer("failed")
                }
            }
            PackageInstaller.STATUS_SUCCESS -> {} // the app is closed already
            PackageInstaller.STATUS_FAILURE_ABORTED -> UpdateInstaller.answer("cancelled")
            PackageInstaller.STATUS_FAILURE_STORAGE -> UpdateInstaller.answer("noSpace")
            else -> UpdateInstaller.answer("failed")
        }
    }
}
