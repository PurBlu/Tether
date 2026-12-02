import 'dart:async';

import 'package:flutter/services.dart';

class HidEvent {
  HidEvent(this.type, this.data);
  final String type;
  final Map<dynamic, dynamic> data;

  bool get boolAt {
    final v = data['connected'] ?? data['registered'] ?? data['discoverable'];
    return v == true;
  }

  String str(String key) => (data[key] ?? '').toString();
}

/// 与 Kotlin 侧 tether/hid 通道的唯一出口。所有方法都吞掉异常并返回安全默认值，
/// 保证任何原生异常都不会把 UI 打成白屏。
class HidChannel {
  HidChannel();

  static const MethodChannel _m = MethodChannel('tether/hid');
  static const EventChannel _e = EventChannel('tether/hid_events');

  final StreamController<HidEvent> _ctrl = StreamController<HidEvent>.broadcast();
  Stream<HidEvent> get events => _ctrl.stream;

  StreamSubscription? _sub;

  void init() {
    _sub ??= _e.receiveBroadcastStream().listen(
      (dynamic e) {
        if (e is Map) {
          _ctrl.add(HidEvent((e['event'] ?? 'unknown').toString(), e));
        }
      },
      onError: (Object err) {
        _ctrl.add(HidEvent('error', {'msg': 'event channel error: $err'}));
      },
    );
  }

  Future<Map<String, dynamic>> status() async {
    try {
      final r = await _m.invokeMethod<Map<dynamic, dynamic>>('status');
      return r?.map((k, v) => MapEntry(k.toString(), v)) ?? <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<bool> register() async {
    try {
      final r = await _m.invokeMethod<bool>('register');
      return r ?? false;
    } on PlatformException catch (e) {
      _ctrl.add(HidEvent('error', {'msg': e.message ?? 'registration failed', 'code': e.code}));
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestDiscoverable({int seconds = 300}) async {
    try {
      final r = await _m.invokeMethod<bool>('requestDiscoverable', {'seconds': seconds});
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 断线恢复：立刻重新广播 HID 服务（不清注册、不重配对）
  Future<bool> recoverNow() async {
    try {
      final r = await _m.invokeMethod<bool>('recoverNow');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 通知栏语言，与界面保持一致
  Future<void> setLocale(String code) async {
    try {
      await _m.invokeMethod('setLocale', {'code': code});
    } catch (_) {}
  }

  /// 锁屏后保持连接（前台服务 + 唤醒锁）
  Future<void> setKeepAlive(bool enabled) async {
    try {
      await _m.invokeMethod('setKeepAlive', {'enabled': enabled});
    } catch (_) {}
  }

  Future<bool> sendMouse({
    int buttons = 0,
    int x = 0,
    int y = 0,
    int wheel = 0,
  }) async {
    try {
      final r = await _m.invokeMethod<bool>('sendMouse', {
        'buttons': buttons,
        'x': x,
        'y': y,
        'wheel': wheel,
      });
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// hold=true 时松开按键但保持修饰键（Unicode Hex Input 连续输入用）
  Future<bool> sendKey({
    int modifiers = 0,
    List<int> keys = const [],
    bool hold = false,
  }) async {
    try {
      final r = await _m.invokeMethod<bool>('sendKey', {
        'modifiers': modifiers,
        'keys': keys,
        'hold': hold,
      });
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> sendConsumer(int usage) async {
    try {
      final r = await _m.invokeMethod<bool>('sendConsumer', {'usage': usage});
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> disconnect() async {
    try {
      final r = await _m.invokeMethod<bool>('disconnect');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearManualDisconnect() async {
    try {
      await _m.invokeMethod('clearManualDisconnect');
    } catch (_) {}
  }

  Future<void> setAutoReconnect(bool enabled) async {
    try {
      await _m.invokeMethod('setAutoReconnect', {'enabled': enabled});
    } catch (_) {}
  }

  Future<List<Map<String, dynamic>>> bondedDevices() async {
    try {
      final r = await _m.invokeMethod<List<dynamic>>('bondedDevices');
      return (r ?? [])
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> openBluetoothSettings() async {
    try {
      await _m.invokeMethod('openBluetoothSettings');
    } catch (_) {}
  }

  void dispose() {
    _sub?.cancel();
    _ctrl.close();
  }
}
