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
 * 前台服务：只干两件事
 * 1) 让进程在锁屏 / 后台时不被冻结回收，HID 注册才活得下来；
 * 2) 连接期间持一把 PARTIAL_WAKE_LOCK，保证蓝牙上报能及时发出去。
 */
class HidService : Service() {

    companion object {
        private const val TAG = "TetherSvc"
        private const val CHANNEL_ID = "tether_keepalive"
        private const val NOTI_ID = 4201

        @Volatile
        var instance: HidService? = null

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
    }

    private lateinit var hid: HidController
    private lateinit var power: PowerManager
    private var wakeLock: PowerManager.WakeLock? = null
    private var notiText = "等待 Mac 连接"

    override fun onCreate() {
        super.onCreate()
        instance = this
        power = getSystemService(Context.POWER_SERVICE) as PowerManager
        hid = HidCore.get(this)
        createChannel()
        goForeground("HID 已就绪，等待 Mac 连接")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground(notiText)
        // 被系统杀掉后自动重建：这是锁屏后还能自己活过来的关键
        return START_STICKY
    }

    private fun createChannel() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.getNotificationChannel(CHANNEL_ID) == null) {
            val ch = NotificationChannel(
                CHANNEL_ID,
                "Tether 保持连接",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "保持蓝牙键鼠连接不中断"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            nm.createNotificationChannel(ch)
        }
    }

    private fun buildNotification(text: String): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        return Notification.Builder(this, CHANNEL_ID)
            .setContentTitle("Tether 正在运行")
            .setContentText(text)
            .setSmallIcon(R.drawable.ic_stat_tether)
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }

    private fun goForeground(text: String) {
        notiText = text
        val n = buildNotification(text)
        if (Build.VERSION.SDK_INT >= 29) {
            startForeground(NOTI_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
        } else {
            startForeground(NOTI_ID, n)
        }
    }

    fun updateNotification(text: String) {
        if (text == notiText) return
        notiText = text
        try {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.notify(NOTI_ID, buildNotification(text))
        } catch (_: Exception) {
        }
    }

    /** 连接期间持有，断开或用户关掉"锁屏保持"时释放 */
    fun setKeepAlive(on: Boolean) {
        if (on) {
            if (wakeLock?.isHeld == true) return
            val wl = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Tether::hid")
            wl.setReferenceCounted(false)
            try {
                wl.acquire(12 * 60 * 60 * 1000L) // 12 小时上限，避免异常情况下永久占用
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
