package com.tether

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * 注意：FlutterActivity 继承 android.app.Activity（不是 ComponentActivity），
 * 所以用传统 startActivityForResult / requestPermissions 回调。
 *
 * HID 注册挂在前台 Service 上（HidCore 单例），Activity 重建不影响连接。
 */
class MainActivity : FlutterActivity() {

    companion object {
        private const val REQ_PERM = 7002
    }

    private lateinit var hid: HidController
    private var pendingAction: (() -> Unit)? = null

    private fun send(map: Map<String, Any?>) {
        runOnUiThread { HidBridge.sink?.success(map) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        hid = HidCore.get(applicationContext)

        EventChannel(messenger, "tether/hid_events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(args: Any?, events: EventChannel.EventSink?) {
                    HidBridge.sink = events
                    // Activity 重建/热重启后立刻补发一次最新状态，避免 UI 空窗
                    runOnUiThread {
                        try {
                            events?.success(mapOf("event" to "status") + hid.safeStatus())
                        } catch (_: Exception) {
                        }
                    }
                }

                override fun onCancel(args: Any?) {
                    HidBridge.sink = null
                }
            }
        )

        MethodChannel(messenger, "tether/hid").setMethodCallHandler { call, result ->
            when (call.method) {

                "status" -> result.success(hid.safeStatus())

                "register" -> {
                    if (!hid.isSupported) {
                        result.error(
                            "UNSUPPORTED",
                            "需要 Android 9 (API 28) 及以上，且手机支持蓝牙 HID",
                            null
                        )
                        return@setMethodCallHandler
                    }
                    ensurePermissions {
                        hid.clearManualDisconnect()
                        // 关键：先把 Service 拉起来，进程才有"后台活下去"的资格
                        HidService.start(this)
                        hid.start()
                        hid.startPing()
                        result.success(true)
                    }
                }

                "recoverNow" -> {
                    ensurePermissions {
                        HidService.start(this)
                        hid.requestRecoverNow()
                        hid.startPing()
                        result.success(true)
                    }
                }

                "setLocale" -> {
                    HidService.setLanguage(call.argument<String>("code") ?: "zh")
                    result.success(true)
                }

                "setKeepAlive" -> {
                    hid.updateKeepAliveSetting(call.argument<Boolean>("enabled") ?: true)
                    result.success(true)
                }

                "requestDiscoverable" -> {
                    val seconds = (call.argument<Int>("seconds") ?: 300).coerceIn(1, 300)
                    ensurePermissions {
                        try {
                            val i = Intent(BluetoothAdapter.ACTION_REQUEST_DISCOVERABLE).apply {
                                putExtra(BluetoothAdapter.EXTRA_DISCOVERABLE_DURATION, seconds)
                            }
                            @Suppress("DEPRECATION")
                            startActivityForResult(i, HidController.REQ_DISCOVERABLE)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("DISCOVERABLE_FAIL", e.message, null)
                        }
                    }
                }

                "sendMouse" -> result.success(
                    hid.sendMouse(
                        call.argument<Int>("buttons") ?: 0,
                        call.argument<Int>("x") ?: 0,
                        call.argument<Int>("y") ?: 0,
                        call.argument<Int>("wheel") ?: 0
                    )
                )

                "sendKey" -> {
                    val mods = call.argument<Int>("modifiers") ?: 0
                    val keys = (call.argument<List<Int>>("keys") ?: emptyList()).toIntArray()
                    val hold = call.argument<Boolean>("hold") ?: false
                    result.success(hid.sendKey(mods, keys, hold))
                }

                "sendConsumer" -> result.success(hid.sendConsumer(call.argument<Int>("usage") ?: 0))

                "disconnect" -> result.success(hid.disconnect())

                "clearManualDisconnect" -> {
                    hid.clearManualDisconnect()
                    result.success(true)
                }

                "setAutoReconnect" -> {
                    hid.autoReconnectOnColdStart = call.argument<Boolean>("enabled") ?: true
                    result.success(true)
                }

                "bondedDevices" -> result.success(hid.bondedDevices())

                "openBluetoothSettings" -> {
                    try {
                        startActivity(
                            Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("NO_SETTINGS", e.message, null)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        // 从锁屏回来：注册还在就重挂心跳；注册丢了就立刻重广播，不用用户动手。
        // 这里整段兜住异常 —— 首次启动还没授予蓝牙权限时读状态会抛 SecurityException，
        // 绝不能让它冒到 ActivityThread 把 App 干掉。
        try {
            if (!::hid.isInitialized) return
            val st = hid.safeStatus()
            if (st["connected"] == true) return
            if (st["registered"] == true) {
                hid.startPing()
            } else if (!hid.isUserManuallyDisconnected) {
                hid.startPing()
                // 权限没给就先不去碰代理，等用户点按钮时再统一申请
                if (hasBtPermission()) {
                    HidService.start(this)
                    hid.requestRecoverNow()
                }
            }
        } catch (e: Exception) {
            android.util.Log.w("Tether", "onResume recover skipped", e)
        }
    }

    private fun hasBtPermission(): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        return checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    /** 系统标准"可被发现"弹窗。回调 resultCode 是允许的秒数，不是 RESULT_OK */
    @Deprecated("FlutterActivity 无 ActivityResultRegistry，只能用旧回调")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == HidController.REQ_DISCOVERABLE) {
            val granted = resultCode != Activity.RESULT_CANCELED && resultCode > 0
            send(
                mapOf(
                    "event" to "discoverable",
                    "discoverable" to granted,
                    "duration" to resultCode
                )
            )
            if (!granted) {
                send(
                    mapOf(
                        "event" to "error",
                        "code" to "DISCOVERABLE_DENIED",
                        "msg" to "你拒绝了「允许被附近设备发现」，请在弹窗里点允许"
                    )
                )
            }
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (requestCode == REQ_PERM) {
            val allOk = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            val act = pendingAction
            pendingAction = null
            if (allOk) {
                act?.invoke()
            } else {
                send(
                    mapOf(
                        "event" to "error",
                        "code" to "PERMISSION_DENIED",
                        "msg" to "蓝牙权限被拒绝，请到系统设置里手动允许「附近的设备」"
                    )
                )
            }
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun ensurePermissions(action: () -> Unit) {
        val need = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= 31) {
            need.add(Manifest.permission.BLUETOOTH_CONNECT)
            need.add(Manifest.permission.BLUETOOTH_SCAN)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            // 通知权限：不给也能跑，但通知栏看不到，用户会以为没在运行
            need.add(Manifest.permission.POST_NOTIFICATIONS)
        }
        val missing = need.filter { checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
        if (missing.isEmpty()) {
            action()
            return
        }
        pendingAction = action
        requestPermissions(missing.toTypedArray(), REQ_PERM)
    }

    // onDestroy 里故意不释放 HID：否则锁屏/重建后 SDP 失效，Mac 又要"忽略设备"重配
}
