package com.tether

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/**
 * 进程级事件桥。
 * 关键点：HID 注册现在由前台 Service 持有，Activity 可能随时被销毁重建，
 * 所以事件不能直接往某个 Activity 的 sink 里写，必须先进这里再下发。
 */
object HidBridge {
    private val main = Handler(Looper.getMainLooper())

    @Volatile
    var sink: EventChannel.EventSink? = null

    /** 掉线重连过程中，Dart 端据此显示"正在恢复连接"而不是"未连接" */
    @Volatile
    var recovering = false

    fun emit(event: String, data: Map<String, Any?> = emptyMap()) {
        if (event == "recovering") recovering = data["recovering"] == true
        val map = mapOf("event" to event) + data
        main.post {
            try {
                sink?.success(map)
            } catch (_: Exception) {
            }
        }
    }
}

/**
 * 进程单例：Service 和 Activity 拿到的是同一个 controller，
 * 避免 Activity 重建时把注册状态搞丢。
 */
object HidCore {
    @Volatile
    private var controller: HidController? = null

    fun get(ctx: android.content.Context): HidController {
        controller?.let { return it }
        synchronized(this) {
            controller?.let { return it }
            val c = HidController(ctx.applicationContext) { e, d -> HidBridge.emit(e, d) }
            controller = c
            return c
        }
    }
}
