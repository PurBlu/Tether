package com.tether

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log

/**
 * Foreground service. It has two responsibilities:
 * 1) keep the process alive while the screen is locked, so the HID registration
 *    held by the Bluetooth stack is not dropped;
 * 2) hold a partial wake lock while connected, so input reports are delivered
 *    even when the CPU would otherwise sleep.
 */
class HidService : Service() {

    companion object {
        private const val TAG = "TetherSvc"
        private const val CHANNEL_ID = "tether_keepalive"
        private const val NOTI_ID = 4201

        @Volatile
        var instance: HidService? = null

        /** Notification language, synced from the Flutter layer. */
        @Volatile
        private var english = java.util.Locale.getDefault().language == "en"

        fun start(ctx: Context) {
            val i = Intent(ctx, HidService::class.java)
            try {
                ctx.startForegroundService(i)
            } catch (e: Exception) {
                Log.w(TAG, "startForegroundService failed, fallback", e)
                try {
                    ctx.startService(i)
                } catch (_: Exception) {
                }
            }
        }

        fun stop(ctx: Context) {
            try {
                ctx.stopService(Intent(ctx, HidService::class.java))
            } catch (_: Exception) {
            }
        }

        fun setLanguage(code: String) {
            english = code == "en"
            instance?.refreshNotification()
        }
    }

    private lateinit var hid: HidController
    private lateinit var power: PowerManager
    private var wakeLock: PowerManager.WakeLock? = null

    private var state: String = "waiting"
    private var peer: String = ""
    private var started = false

    override fun onCreate() {
        super.onCreate()
        instance = this
        power = getSystemService(Context.POWER_SERVICE) as PowerManager
        hid = HidCore.get(this)
        createChannel()
        goForeground()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground()
        // Restarted by the system after being killed; this is what keeps the
        // service (and the HID registration) alive across screen lock.
        return START_STICKY
    }

    private fun t(zh: String, en: String) = if (english) en else zh

    private fun title(): String = t("Tether 正在运行", "Tether is running")

    private fun body(): String = when (state) {
        "connected" -> t("已连接 $peer", "Connected to $peer")
        "reconnecting" -> t("连接已断开，正在自动恢复…", "Disconnected, reconnecting…")
        "manual" -> t("已手动断开", "Manually disconnected")
        else -> t("HID 已就绪，等待 Mac 连接", "HID ready, waiting for the Mac")
    }

    fun notifyConnected(name: String) {
        state = "connected"
        peer = name
        refreshNotification()
    }

    fun notifyReconnecting() {
        state = "reconnecting"
        refreshNotification()
    }

    fun notifyManualDisconnect() {
        state = "manual"
        refreshNotification()
    }

    fun notifyWaiting() {
        state = "waiting"
        refreshNotification()
    }

    private fun createChannel() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.getNotificationChannel(CHANNEL_ID) == null) {
            val ch = NotificationChannel(
                CHANNEL_ID,
                t("Tether 保持连接", "Tether connection"),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = t("维持蓝牙键鼠连接", "Keeps the Bluetooth keyboard and mouse connected")
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            nm.createNotificationChannel(ch)
        }
    }

    private fun buildNotification(): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle(title())
            .setContentText(body())
            .setSmallIcon(R.drawable.ic_stat_tether)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }

    private fun goForeground() {
        val n = buildNotification()
        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(NOTI_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
        } else {
            startForeground(NOTI_ID, n)
        }
        started = true
    }

    fun refreshNotification() {
        if (!started) return
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTI_ID, buildNotification())
        } catch (_: Exception) {
        }
    }

    /** Held while connected; released on disconnect or when the user disables it. */
    fun setKeepAlive(on: Boolean) {
        if (on) {
            if (wakeLock?.isHeld == true) return
            val wl = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Tether::hid")
            wl.setReferenceCounted(false)
            try {
                wl.acquire(12 * 60 * 60 * 1000L) // 12 h ceiling guards against leaks
            } catch (e: Exception) {
                Log.w(TAG, "acquire wakelock", e)
            }
            wakeLock = wl
        } else {
            try {
                wakeLock?.let { if (it.isHeld) it.release() }
            } catch (_: Exception) {
            }
            wakeLock = null
        }
    }

    override fun onDestroy() {
        setKeepAlive(false)
        instance = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
