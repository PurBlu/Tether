package com.tether

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothHidDevice
import android.bluetooth.BluetoothHidDeviceAppSdpSettings
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log

@SuppressLint("MissingPermission")
class HidController(
    private val ctx: Context,
    private val emit: (String, Map<String, Any?>) -> Unit
) {
    companion object {
        const val TAG = "TetherHid"
        const val REQ_DISCOVERABLE = 7001
        private val BACKOFF = longArrayOf(800, 1500, 3000, 6000, 12000, 20000)
    }

    private val adapter: BluetoothAdapter? =
        (ctx.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    private val ui = Handler(Looper.getMainLooper())
    private var hid: BluetoothHidDevice? = null
    private var host: BluetoothDevice? = null
    private var connectedAt = 0L
    private var registered = false
    private var registering = false
    private var discoverable = false
    private var lastErrAt = 0L

    /** 用户主动断开：锁死一切自动恢复路径 */
    @Volatile
    var isUserManuallyDisconnected = false

    @Volatile
    var autoReconnectOnColdStart = true

    /** 「锁屏后保持连接」：连接期间持 PARTIAL_WAKE_LOCK */
    @Volatile
    var keepAliveEnabled = true

    private var recoverAttempt = 0
    private var recoverScheduled = false

    val isSupported: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && adapter != null

    private val btReceiver = object : BroadcastReceiver() {
        override fun onReceive(c: Context?, intent: Intent?) {
            when (intent?.action) {
                BluetoothAdapter.ACTION_SCAN_MODE_CHANGED -> {
                    val mode = intent.getIntExtra(
                        BluetoothAdapter.EXTRA_SCAN_MODE, BluetoothAdapter.SCAN_MODE_NONE
                    )
                    discoverable = mode == BluetoothAdapter.SCAN_MODE_CONNECTABLE_DISCOVERABLE
                    emit("discoverable", mapOf("discoverable" to discoverable))
                }
                BluetoothDevice.ACTION_BOND_STATE_CHANGED -> {
                    val d = intent.getParcelableExtra<BluetoothDevice>(BluetoothDevice.EXTRA_DEVICE)
                    val st = intent.getIntExtra(
                        BluetoothDevice.EXTRA_BOND_STATE, BluetoothDevice.BOND_NONE
                    )
                    if (st == BluetoothDevice.BOND_BONDED) {
                        emit("bonded", mapOf("name" to safeName(d), "address" to (d?.address ?: "")))
                    }
                }
            }
        }
    }

    init {
        val f = IntentFilter().apply {
            addAction(BluetoothAdapter.ACTION_SCAN_MODE_CHANGED)
            addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED)
        }
        try {
            if (Build.VERSION.SDK_INT >= 33) {
                ctx.registerReceiver(btReceiver, f, Context.RECEIVER_EXPORTED)
            } else {
                ctx.registerReceiver(btReceiver, f)
            }
        } catch (e: Exception) {
            Log.w(TAG, "registerReceiver failed", e)
        }
    }

    private val serviceListener = object : BluetoothProfile.ServiceListener {
        override fun onServiceConnected(profile: Int, proxy: BluetoothProfile) {
            if (profile != BluetoothProfile.HID_DEVICE) return
            hid = proxy as BluetoothHidDevice
            doRegister()
        }

        override fun onServiceDisconnected(profile: Int) {
            if (profile == BluetoothProfile.HID_DEVICE) {
                hid = null
                registered = false
                emit("appStatus", mapOf("registered" to false))
                scheduleRecovery("HID 服务断开")
            }
        }
    }

    /** 幂等：已注册就跳过，绝不重复注册（重复注册会让 macOS 的 SDP 缓存失效） */
    fun start() {
        val a = adapter
        if (a == null) {
            emit("error", mapOf("code" to "NO_BLUETOOTH", "msg" to "本机没有蓝牙模块"))
            return
        }
        if (!safeBtEnabled()) {
            emit("error", mapOf("code" to "BT_OFF", "msg" to "蓝牙未开启"))
            return
        }
        if (registered) {
            Log.i(TAG, "start(): 已注册，跳过")
            return
        }
        if (hid != null) {
            doRegister()
            return
        }
        try {
            a.getProfileProxy(ctx, serviceListener, BluetoothProfile.HID_DEVICE)
        } catch (e: Exception) {
            Log.w(TAG, "getProfileProxy denied", e)
            emit("error", mapOf("code" to "PERMISSION", "msg" to "缺少蓝牙权限，请在系统设置里允许「附近的设备」"))
            return
        }
        ui.postDelayed({
            if (hid == null) {
                emit("error", mapOf("code" to "PROXY_TIMEOUT", "msg" to "HID 服务连接超时，正在重试"))
                scheduleRecovery("HID 代理超时")
            }
        }, 6000)
    }

    private fun doRegister() {
        val h = hid ?: return
        if (registered || registering) return
        registering = true
        val sdp = BluetoothHidDeviceAppSdpSettings(
            "Tether",
            "Tether virtual keyboard and mouse",
            "Tether",
            BluetoothHidDevice.SUBCLASS1_COMBO,
            Descriptors.COMBINED
        )
        val ok = try {
            h.registerApp(sdp, null, null, ctx.mainExecutor, hidCallback)
        } catch (e: Exception) {
            Log.e(TAG, "registerApp", e)
            false
        }
        registering = false
        Log.i(TAG, "registerApp -> $ok")
        if (!ok) {
            emit("error", mapOf("code" to "REGISTER_FAIL", "msg" to "HID 注册失败，稍后自动重试"))
            scheduleRecovery("注册失败")
        }
    }

    /**
     * 断线恢复：指数退避重试注册，最多 6 次。
     * 关键：这里**绝不调用 unregisterApp**。注销会让 Mac 侧的 SDP 缓存失效，
     * 表现就是"必须忽略设备、重新配对才能连上"。
     */
    private fun scheduleRecovery(reason: String) {
        if (isUserManuallyDisconnected) return
        if (recoverScheduled) return
        recoverScheduled = true
        val idx = recoverAttempt.coerceAtMost(BACKOFF.size - 1)
        val delay = BACKOFF[idx]
        recoverAttempt++
        Log.i(TAG, "scheduleRecovery($reason) in ${delay}ms, attempt=$recoverAttempt")
        emit("recovering", mapOf("recovering" to true, "reason" to reason))
        ui.postDelayed({
            recoverScheduled = false
            if (isUserManuallyDisconnected) return@postDelayed
            if (host != null) return@postDelayed
            start()
            if (recoverAttempt >= BACKOFF.size) {
                emit(
                    "error",
                    mapOf("code" to "RECOVER_GIVEUP", "msg" to "多次重试仍未连上，请到设备页点「重新广播 HID」")
                )
                recoverAttempt = 0
            }
        }, delay)
    }

    private fun onRecovered() {
        recoverAttempt = 0
        recoverScheduled = false
        if (HidBridge.recovering) emit("recovering", mapOf("recovering" to false))
    }

    private val hidCallback = object : BluetoothHidDevice.Callback() {

        override fun onAppStatusChanged(pluggedDevice: BluetoothDevice?, isRegistered: Boolean) {
            registered = isRegistered
            Log.i(TAG, "onAppStatusChanged registered=$isRegistered")
            emit("appStatus", mapOf("registered" to isRegistered))
            if (!isRegistered) {
                // 注册被系统回收（锁屏/进程被压/蓝牙重启）→ 退避重注册
                scheduleRecovery("注册被回收")
            } else {
                onRecovered()
            }
        }

        override fun onConnectionStateChanged(device: BluetoothDevice?, state: Int) {
            if (state == BluetoothProfile.STATE_CONNECTED) {
                host = device
                connectedAt = System.currentTimeMillis()
                onRecovered()
                applyKeepAlive(true)
                HidService.instance?.updateNotification("已连接 ${safeName(device)}")
                emit(
                    "connection",
                    mapOf(
                        "connected" to true,
                        "name" to safeName(device),
                        "address" to (device?.address ?: "")
                    )
                )
            } else {
                host = null
                connectedAt = 0
                applyKeepAlive(false)
                HidService.instance?.updateNotification("连接已断开，正在自动恢复…")
                emit("connection", mapOf("connected" to false))
                // 锁屏/休眠掉的线：注册保持不动，只退避重试，让 Mac 能再次连上
                scheduleRecovery("主机断开")
            }
        }

        override fun onGetReport(device: BluetoothDevice?, type: Byte, id: Byte, bufferSize: Int) {
            val h = hid ?: return
            try {
                h.replyReport(device, type, id, Descriptors.emptyReportFor(id.toInt() and 0xFF))
            } catch (e: Exception) {
                Log.w(TAG, "replyReport", e)
            }
        }

        override fun onSetReport(device: BluetoothDevice?, type: Byte, id: Byte, data: ByteArray?) {
            try {
                hid?.reportError(device, BluetoothHidDevice.ERROR_RSP_SUCCESS)
            } catch (_: Exception) {
            }
        }

        override fun onSetProtocol(device: BluetoothDevice?, protocol: Byte) {
            Log.i(TAG, "host set protocol=$protocol")
        }

        override fun onInterruptData(device: BluetoothDevice?, reportId: Byte, data: ByteArray?) {
            Log.i(TAG, "host->phone id=$reportId len=${data?.size ?: 0}")
        }

        override fun onVirtualCableUnplug(device: BluetoothDevice?) {
            host = null
            connectedAt = 0
            applyKeepAlive(false)
            emit("connection", mapOf("connected" to false))
            scheduleRecovery("虚拟线缆断开")
        }
    }

    /** 设备页的「重新广播 HID」：清掉退避状态立刻重试一次 */
    fun requestRecoverNow() {
        recoverAttempt = 0
        recoverScheduled = false
        emit("recovering", mapOf("recovering" to true, "reason" to "手动重新广播"))
        start()
    }

    private fun applyKeepAlive(on: Boolean) {
        HidService.instance?.setKeepAlive(on && keepAliveEnabled)
    }

    fun updateKeepAliveSetting(on: Boolean) {
        keepAliveEnabled = on
        if (host != null) HidService.instance?.setKeepAlive(on)
    }

    /**
     * 用户主动断开：注销 HID 应用，对 Mac 而言设备直接消失。
     * 注销后不再自动恢复，直到用户点「重新连接」。
     */
    fun disconnect(): Boolean {
        isUserManuallyDisconnected = true
        recoverAttempt = 0
        recoverScheduled = false
        host = null
        connectedAt = 0
        registered = false
        applyKeepAlive(false)
        HidService.instance?.updateNotification("已手动断开")
        try {
            hid?.unregisterApp()
        } catch (e: Exception) {
            Log.w(TAG, "unregisterApp", e)
        }
        emit("connection", mapOf("connected" to false))
        emit("appStatus", mapOf("registered" to false))
        return true
    }

    fun clearManualDisconnect() {
        isUserManuallyDisconnected = false
        recoverAttempt = 0
        recoverScheduled = false
    }

    private var pingFail = 0
    private val pingTask = object : Runnable {
        override fun run() {
            if (hid != null && host != null) {
                val ok = sendMouse(0, 0, 0, 0)
                pingFail = if (ok) 0 else pingFail + 1
                if (pingFail >= 3) {
                    // 链路已死：清状态但保持注册，交给退避重连
                    host = null
                    pingFail = 0
                    applyKeepAlive(false)
                    emit("connection", mapOf("connected" to false))
                    scheduleRecovery("心跳连续失败")
                }
            }
            ui.postDelayed(this, 4000)
        }
    }

    fun startPing() {
        ui.removeCallbacks(pingTask)
        ui.postDelayed(pingTask, 4000)
    }

    fun stopPing() {
        ui.removeCallbacks(pingTask)
    }

    fun sendMouse(buttons: Int, x: Int, y: Int, wheel: Int): Boolean {
        val h = hid ?: return false
        val d = host ?: return false
        val payload = byteArrayOf(
            buttons.toByte(),
            x.coerceIn(-127, 127).toByte(),
            y.coerceIn(-127, 127).toByte(),
            wheel.coerceIn(-127, 127).toByte()
        )
        return try {
            h.sendReport(d, 1, payload)
            true
        } catch (e: Exception) {
            if (System.currentTimeMillis() - lastErrAt > 2000) {
                lastErrAt = System.currentTimeMillis()
                Log.w(TAG, "sendMouse", e)
            }
            false
        }
    }

    /** hold=true：只松开按键、保留修饰键（Unicode Hex Input 连续输入必须这样） */
    fun sendKey(modifiers: Int, keys: IntArray, hold: Boolean): Boolean {
        val h = hid ?: return false
        val d = host ?: return false
        val down = ByteArray(8)
        down[0] = modifiers.toByte()
        keys.take(6).forEachIndexed { i, k -> down[2 + i] = k.toByte() }
        return try {
            h.sendReport(d, 2, down)
            ui.postDelayed({
                try {
                    val up = ByteArray(8)
                    if (hold) up[0] = modifiers.toByte()
                    h.sendReport(d, 2, up)
                } catch (_: Exception) {
                }
            }, 24)
            true
        } catch (e: Exception) {
            Log.w(TAG, "sendKey", e)
            false
        }
    }

    fun sendConsumer(usage: Int): Boolean {
        val h = hid ?: return false
        val d = host ?: return false
        val down = byteArrayOf((usage and 0xFF).toByte(), ((usage shr 8) and 0xFF).toByte())
        return try {
            h.sendReport(d, 3, down)
            ui.postDelayed({
                try {
                    h.sendReport(d, 3, byteArrayOf(0, 0))
                } catch (_: Exception) {
                }
            }, 24)
            true
        } catch (e: Exception) {
            Log.w(TAG, "sendConsumer", e)
            false
        }
    }

    fun status(): Map<String, Any?> = mapOf(
        "supported" to isSupported,
        "apiLevel" to Build.VERSION.SDK_INT,
        "btEnabled" to safeBtEnabled(),
        "registered" to registered,
        "connected" to (host != null),
        "recovering" to HidBridge.recovering,
        "deviceName" to safeName(host),
        "deviceAddress" to (host?.address ?: ""),
        "connectedAt" to connectedAt,
        "discoverable" to discoverable,
        "deviceNameSelf" to adapterName(),
        "deviceAddressSelf" to adapterAddress(),
        "manualDisconnect" to isUserManuallyDisconnected
    )

    fun bondedDevices(): List<Map<String, Any?>> = try {
        adapter?.bondedDevices?.map {
            mapOf("name" to safeName(it), "address" to it.address, "type" to it.type)
        } ?: emptyList()
    } catch (e: Exception) {
        emptyList()
    }

    /** 只在彻底停用 App 时调用；日常调用会让 SDP 失效，绝对不要碰 */
    fun release() {
        stopPing()
        ui.removeCallbacksAndMessages(null)
        try {
            ctx.unregisterReceiver(btReceiver)
        } catch (_: Exception) {
        }
        hid?.let { adapter?.closeProfileProxy(BluetoothProfile.HID_DEVICE, it) }
        hid = null
        registered = false
    }

    private fun safeName(d: BluetoothDevice?): String = try {
        d?.name ?: "未知设备"
    } catch (e: Exception) {
        // 没给 BLUETOOTH_CONNECT 时 getName/getAddress 会抛 SecurityException
        "未知设备"
    }

    private fun adapterAddress(): String = try {
        adapter?.address ?: ""
    } catch (e: Exception) {
        ""
    }

    private fun safeBtEnabled(): Boolean = try {
        adapter?.isEnabled == true
    } catch (e: Exception) {
        false
    }

    /** 给 Activity 用的安全快照：任何权限异常都不能让 App 崩掉 */
    fun safeStatus(): Map<String, Any?> = try {
        status()
    } catch (e: Exception) {
        Log.w(TAG, "status() failed", e)
        mapOf(
            "supported" to isSupported,
            "apiLevel" to Build.VERSION.SDK_INT,
            "btEnabled" to false,
            "registered" to false,
            "connected" to false,
            "recovering" to false,
            "deviceName" to "",
            "deviceAddress" to "",
            "connectedAt" to 0L,
            "discoverable" to false,
            "deviceNameSelf" to "Tether",
            "deviceAddressSelf" to "",
            "manualDisconnect" to isUserManuallyDisconnected
        )
    }

    private fun adapterName(): String = try {
        adapter?.name ?: "Tether"
    } catch (e: Exception) {
        "Tether"
    }
}
