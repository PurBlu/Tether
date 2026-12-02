import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/app_log.dart';
import '../core/hid_channel.dart';
import '../core/pointer_engine.dart';
import '../core/settings.dart';

/// 全局连接状态。所有页面都从这里读"是否连着"，不各自维护副本。
class LinkState extends ChangeNotifier {
  LinkState({
    required this.hid,
    required this.log,
    required this.settings,
    required this.engine,
  });

  final HidChannel hid;
  final LogStore log;
  final SettingsState settings;
  final PointerEngine engine;

  bool connected = false;
  bool registered = false;
  bool discoverable = false;
  bool btEnabled = false;
  bool supported = true;
  bool recovering = false;
  int apiLevel = 0;

  String deviceName = '';
  String address = '';
  String selfName = 'Tether';
  String selfAddress = '';
  DateTime? since;
  String? lastError;

  StreamSubscription? _sub;
  Timer? _poll;

  Duration get uptime {
    if (!connected || since == null) return Duration.zero;
    return DateTime.now().difference(since!);
  }

  String get uptimeText {
    final d = uptime;
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    return h > 0
        ? '$h 小时 $m 分'
        : (m > 0 ? '$m 分 $s 秒' : '$s 秒');
  }

  void bind() {
    _sub ??= hid.events.listen(_onEvent);
    refresh();
    // 原生有 4 秒链路探测；这里只做低频兜底，避免状态卡死
    _poll ??= Timer.periodic(const Duration(seconds: 5), (_) => refresh());

    // 锁屏保活设置同步给原生（前台服务 + 唤醒锁）
    hid.setKeepAlive(settings.lockKeepAlive);

    if (settings.autoReconnect) {
      Future.delayed(const Duration(milliseconds: 900), () {
        log.add(LogKind.sys, '冷启动自动重连已开启，正在注册 HID');
        ensureRegistered();
      });
    } else {
      log.add(LogKind.sys, '冷启动自动重连已关闭');
    }
  }

  Future<void> refresh() async {
    final s = await hid.status();
    if (s.isEmpty) return;
    final wasConnected = connected;

    supported = s['supported'] == true;
    apiLevel = (s['apiLevel'] as num?)?.toInt() ?? 0;
    btEnabled = s['btEnabled'] == true;
    registered = s['registered'] == true;
    discoverable = s['discoverable'] == true;
    selfName = (s['deviceNameSelf'] ?? 'Tether').toString();
    selfAddress = (s['deviceAddressSelf'] ?? '').toString();

    final nowConnected = s['connected'] == true;
    if (nowConnected) {
      deviceName = (s['deviceName'] ?? 'Mac').toString();
      address = (s['deviceAddress'] ?? '').toString();
      final at = (s['connectedAt'] as num?)?.toInt() ?? 0;
      since ??= at > 0 ? DateTime.fromMillisecondsSinceEpoch(at) : DateTime.now();
    } else {
      deviceName = '';
      address = '';
      since = null;
    }
    connected = nowConnected;
    recovering = s['recovering'] == true;
    if (wasConnected != nowConnected) {
      _applyEngine(nowConnected);
    }
    notifyListeners();
  }

  void _applyEngine(bool on) {
    if (on) {
      engine.start();
    } else {
      engine.stop();
    }
  }

  void _onEvent(HidEvent e) {
    switch (e.type) {
      case 'connection':
        final on = e.data['connected'] == true;
        if (on) {
          connected = true;
          recovering = false;
          deviceName = e.str('name').isEmpty ? 'Mac' : e.str('name');
          address = e.str('address');
          since = DateTime.now();
          lastError = null;
          log.add(LogKind.conn, '已连接：$deviceName $address');
        } else {
          connected = false;
          since = null;
          log.add(LogKind.conn, '连接已断开');
        }
        _applyEngine(on);
        notifyListeners();
        break;

      case 'recovering':
        recovering = e.data['recovering'] == true;
        log.add(LogKind.conn,
            recovering ? '正在自动恢复连接（${e.str('reason')}）' : '连接已恢复');
        notifyListeners();
        break;

      case 'status':
        // Activity 重建后原生主动补发的快照，用它一次性对齐 UI
        connected = e.data['connected'] == true;
        registered = e.data['registered'] == true;
        recovering = e.data['recovering'] == true;
        if (connected) {
          deviceName = e.str('deviceName');
          address = e.str('deviceAddress');
          final at = (e.data['connectedAt'] as num?)?.toInt() ?? 0;
          since = at > 0 ? DateTime.fromMillisecondsSinceEpoch(at) : DateTime.now();
        }
        _applyEngine(connected);
        notifyListeners();
        break;

      case 'appStatus':
        registered = e.data['registered'] == true;
        log.add(LogKind.conn, 'HID 注册状态：$registered');
        notifyListeners();
        break;

      case 'discoverable':
        discoverable = e.data['discoverable'] == true;
        final d = e.data['duration'];
        log.add(LogKind.conn, '可发现状态：$discoverable ${d != null ? "($d 秒)" : ""}');
        notifyListeners();
        break;

      case 'bonded':
        log.add(LogKind.conn, '配对成功：${e.str('name')}');
        notifyListeners();
        break;

      case 'log':
        log.add(LogKind.sys, '[原生] ${e.str('msg')}');
        break;

      case 'error':
        lastError = e.str('msg');
        log.add(LogKind.err, '原生错误：${e.str('code')} ${e.str('msg')}');
        notifyListeners();
        break;
    }
  }

  Future<bool> ensureRegistered() async {
    final ok = await hid.register();
    await refresh();
    return ok;
  }

  Future<bool> askDiscoverable() async {
    await ensureRegistered();
    final ok = await hid.requestDiscoverable(seconds: 300);
    await refresh();
    return ok;
  }

  /// 用户主动断开：先置原生标记，再断链，之后所有自动重连失效
  Future<void> userDisconnect() async {
    log.add(LogKind.conn, '用户点击断开（已锁死自动重连）');
    await hid.disconnect();
    connected = false;
    since = null;
    engine.stop();
    notifyListeners();
    await refresh();
  }

  Future<void> userConnectFresh() async {
    log.add(LogKind.conn, '用户重新发起连接（解除断开锁）');
    await hid.clearManualDisconnect();
    await ensureRegistered();
  }

  /// 断线后手动催一次：不清注册、不重配对，只是让手机重新广播 HID 服务
  Future<void> broadcastAgain() async {
    log.add(LogKind.conn, '手动重新广播 HID');
    await hid.clearManualDisconnect();
    await hid.recoverNow();
    recovering = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _poll?.cancel();
    super.dispose();
  }
}
