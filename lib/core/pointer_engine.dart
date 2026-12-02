import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';

import 'app_log.dart';
import 'hid_channel.dart';
import 'settings.dart';

/// 指针引擎：唯一负责"把手指位移变成 HID 报告"的地方。
///
/// 四条铁律（对应历史故障根因）：
/// 1) 触摸事件只累加到 double 累加器，绝不直接发送；
/// 2) 每 16ms 心跳取一次整数部分，余数留在累加器（子像素）；
/// 3) 轴交换/反转在"进入累加器之前"完成，钳制在"取出之后"完成；
/// 4) 一拍内位移超过 127px 时拆成多帧发，而不是留到下一拍（高倍率下才跟手）。
class PointerEngine {
  PointerEngine({
    required this.hid,
    required this.settings,
    required this.log,
  });

  final HidChannel hid;
  final SettingsState settings;
  final LogStore log;

  static const int tickMs = 16;
  static const int tapMaxMs = 260;
  static const double tapMaxTravel = 12.0;

  /// 一拍内最多拆几帧（3 × 127 ≈ 380px/16ms，约 23000px/s，够用且不会打爆蓝牙）
  static const int maxReportsPerTick = 3;

  double _ax = 0;
  double _ay = 0;
  double _aw = 0;

  int _buttons = 0;
  int _sentButtons = 0;

  Timer? _timer;
  bool _running = false;

  final Map<int, Offset> _pts = {};
  int _maxPts = 0;
  double _travel = 0;
  int _downAt = 0;

  /// 平滑后的手指速度（逻辑像素/秒），用于速度自适应增益
  double _speed = 0;
  int _lastTsUs = 0;

  String lastSent = '—';

  bool get running => _running;

  /// 当前生效倍率（速度自适应之后），设置页可以实时显示
  double get currentGain => _gainFor(_speed);

  void start() {
    if (_running) return;
    _running = true;
    _timer = Timer.periodic(const Duration(milliseconds: tickMs), (_) => _flush());
    log.add(LogKind.sys,
        'engine start (${tickMs}ms tick, gain ${settings.sensitivity.toStringAsFixed(2)}x, accel ${settings.accel.toStringAsFixed(1)})');
  }

  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
    _resetAll();
    log.add(LogKind.sys, 'engine stop');
  }

  void _resetAll() {
    _ax = 0;
    _ay = 0;
    _aw = 0;
    _speed = 0;
    _pts.clear();
    _maxPts = 0;
    _travel = 0;
    if (_buttons != 0) {
      _buttons = 0;
      _sentButtons = -1; // 强制下一帧补一个全松开
    }
  }

  // ---------------- 增益 ----------------

  /// 速度自适应增益：
  /// 慢移时只给基础倍率（好点选），快速划过时线性加到 (1+accel) 倍。
  /// 500px/s 以下不加速，2000px/s 以上给满，中间线性过渡。
  double _gainFor(double speed) {
    final base = settings.sensitivity;
    final a = settings.accel;
    if (a <= 0.01) return base;
    final f = ((speed - 500) / 1500).clamp(0.0, 1.0);
    return base * (1 + a * f);
  }

  // ---------------- 触摸输入 ----------------

  void onDown(PointerDownEvent e) {
    _pts[e.pointer] = e.localPosition;
    if (_pts.length > _maxPts) _maxPts = _pts.length;
    if (_pts.length == 1) {
      _travel = 0;
      _downAt = DateTime.now().millisecondsSinceEpoch;
      _lastTsUs = e.timeStamp.inMicroseconds;
      _speed = 0;
    }
  }

  void onMove(PointerMoveEvent e) {
    final prev = _pts[e.pointer];
    if (prev == null) return;
    final d = e.localPosition - prev;
    _pts[e.pointer] = e.localPosition;
    _travel += d.distance;

    if (_pts.length >= 2) {
      // 双指 = 滚动。除以手指数相当于取平均，两指同向滑动不会翻倍。
      final double raw = -d.dy / _pts.length * settings.scrollSpeed;
      _aw += settings.invertScroll ? -raw : raw;
      log.add(LogKind.ptr, 'PTR scroll dy=${d.dy.toStringAsFixed(1)}', sample: true);
      return;
    }

    // —— 速度估计（用于加速曲线）——
    final ts = e.timeStamp.inMicroseconds;
    final dtUs = _lastTsUs == 0 ? 16000 : (ts - _lastTsUs).clamp(800, 64000);
    _lastTsUs = ts;
    final instSpeed = d.distance * 1000000 / dtUs;
    _speed = _speed * 0.6 + instSpeed * 0.4;

    final gain = _gainFor(_speed);
    _inject(d.dx * gain, d.dy * gain);
    log.add(
      LogKind.ptr,
      'PTR dx=${d.dx.toStringAsFixed(1)} dy=${d.dy.toStringAsFixed(1)} '
          'v=${_speed.toStringAsFixed(0)} gain=${gain.toStringAsFixed(2)}',
      sample: true,
    );
  }

  void onUp(PointerUpEvent e) {
    final had = _pts.remove(e.pointer);
    if (had == null) return;
    if (_pts.isNotEmpty) return;

    final dt = DateTime.now().millisecondsSinceEpoch - _downAt;
    if (dt < tapMaxMs && _travel < tapMaxTravel) {
      _click(_maxPts >= 2 ? 2 : 1);
    } else if (dt < tapMaxMs) {
      log.add(LogKind.ptr, 'PTR drag end (${_travel.toStringAsFixed(0)}px), no click');
    }
    _maxPts = 0;
    // 抬指清零：杜绝松手后残余子像素继续推动指针（"幽灵滑行"）
    _ax = 0;
    _ay = 0;
    _aw = 0;
    _speed = 0;
  }

  void onCancel(PointerCancelEvent e) {
    _pts.remove(e.pointer);
    if (_pts.isEmpty) {
      _maxPts = 0;
      _ax = 0;
      _ay = 0;
      _aw = 0;
      _speed = 0;
    }
  }

  // ---------------- 点击 ----------------

  void _click(int button) {
    final mask = button == 2 ? 0x02 : 0x01;
    _buttons |= mask;
    _sendNow();
    log.add(LogKind.send, 'SEND click ${button == 2 ? "right" : "left"} down');
    Timer(const Duration(milliseconds: 32), () {
      _buttons &= ~mask;
      _sendNow();
    });
  }

  void _sendNow() {
    _sentButtons = _buttons;
    unawaited(hid.sendMouse(buttons: _buttons, x: 0, y: 0, wheel: 0));
  }

  // ---------------- 16ms 心跳 ----------------

  void _inject(double dx, double dy) {
    var x = dx;
    var y = dy;
    if (settings.swapXY) {
      final t = x;
      x = y;
      y = t;
    }
    if (settings.invertX) x = -x;
    if (settings.invertY) y = -y;
    _ax += x;
    _ay += y;
  }

  int _takeX() {
    final v = _ax.truncate();
    _ax -= v;
    return v;
  }

  int _takeY() {
    final v = _ay.truncate();
    _ay -= v;
    return v;
  }

  int _takeW() {
    final v = _aw.truncate();
    _aw -= v;
    return v;
  }

  void _flush() {
    if (!_running) return;

    // 手指停了，速度自然衰减，增益随之回落（否则下次点选会"过冲"）
    _speed *= 0.55;

    var x = _takeX();
    var y = _takeY();
    var w = _takeW();

    final buttonChanged = _buttons != _sentButtons;
    if (x == 0 && y == 0 && w == 0 && !buttonChanged) return;

    var chunk = 0;
    while (chunk < maxReportsPerTick) {
      final cx = x.clamp(-127, 127);
      final cy = y.clamp(-127, 127);
      final cw = chunk == 0 ? w.clamp(-127, 127) : 0;
      final done = (cx == x && cy == y) || chunk == maxReportsPerTick - 1;

      _sentButtons = _buttons;
      lastSent = 'b=$_buttons x=$cx y=$cy w=$cw';
      unawaited(hid.sendMouse(buttons: _buttons, x: cx, y: cy, wheel: cw));
      log.add(LogKind.send, 'SEND move dx=$cx dy=$cy wheel=$cw b=$_buttons',
          sample: true);

      x -= cx;
      y -= cy;
      w -= cw;
      chunk++;
      if (done) break;
    }

    // 一帧拆完还有剩余：塞回累加器，下一拍继续（不丢距离也不瞬移）
    if (x != 0) _ax += x;
    if (y != 0) _ay += y;
    if (w != 0) _aw += w;
  }

  // ---------------- 校准向导用 ----------------

  /// 注入一段固定长度的位移（4 帧 × 10px），绕过灵敏度与加速，用户肉眼可见。
  /// 走的是和真实触摸完全相同的映射管线，所以"改开关 → 重测"能真正闭环收敛。
  Future<void> testSwipe(double dx, double dy) async {
    for (var i = 0; i < 4; i++) {
      _inject(dx / 4, dy / 4);
      await Future.delayed(const Duration(milliseconds: 20));
    }
  }

  void flushNow() {
    _flush();
  }

  double get pendingX => _ax;
  double get pendingY => _ay;

  static Offset normalize(double dx, double dy) {
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return Offset.zero;
    return Offset(dx / len, dy / len);
  }
}
