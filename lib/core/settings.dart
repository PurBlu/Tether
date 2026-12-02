import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 灵敏度的映射规则：滑杆上线性拖动，实际倍率按指数增长。
/// 低倍率区间每一格都很细（好微调），高倍率区间跨度大（能拉得上去）。
const double kGainMin = 0.2;
const double kGainMax = 8.0;

class SettingsState extends ChangeNotifier {
  SettingsState(this._p);

  final SharedPreferences _p;

  /// 基础指针倍率 0.2 ~ 8.0（默认 1.6，接近 Mac 触控板手感）
  double sensitivity = 1.6;

  /// 指针加速强度 0 ~ 2（0 = 纯线性；1 = 快速滑动时增益翻倍）
  double accel = 1.0;

  double scrollSpeed = 1.0;
  bool invertScroll = false;

  bool swapXY = false;
  bool invertX = false;
  bool invertY = false;

  bool wakeLock = false;
  bool autoReconnect = true;
  bool lockKeepAlive = true; // 锁屏后保持连接（前台服务 + 唤醒锁）
  bool unicodeHexMode = false;
  bool mediaFallback = false;

  Future<void> load() async {
    sensitivity =
        (_p.getDouble('sensV2') ?? _p.getDouble('sens') ?? 1.6).clamp(kGainMin, kGainMax);
    accel = (_p.getDouble('accel') ?? 1.0).clamp(0.0, 2.0);
    scrollSpeed = _p.getDouble('scroll') ?? 1.0;
    invertScroll = _p.getBool('invScroll') ?? false;
    swapXY = _p.getBool('swap') ?? false;
    invertX = _p.getBool('invX') ?? false;
    invertY = _p.getBool('invY') ?? false;
    wakeLock = _p.getBool('wake') ?? false;
    autoReconnect = _p.getBool('auto') ?? true;
    lockKeepAlive = _p.getBool('lockKeep') ?? true;
    unicodeHexMode = _p.getBool('unihex') ?? false;
    mediaFallback = _p.getBool('mediaFb') ?? false;
    notifyListeners();
  }

  void _commit(VoidCallback mutate) {
    mutate();
    _save();
    notifyListeners();
  }

  void _save() {
    _p.setDouble('sensV2', sensitivity);
    _p.setDouble('accel', accel);
    _p.setDouble('scroll', scrollSpeed);
    _p.setBool('invScroll', invertScroll);
    _p.setBool('swap', swapXY);
    _p.setBool('invX', invertX);
    _p.setBool('invY', invertY);
    _p.setBool('wake', wakeLock);
    _p.setBool('auto', autoReconnect);
    _p.setBool('lockKeep', lockKeepAlive);
    _p.setBool('unihex', unicodeHexMode);
    _p.setBool('mediaFb', mediaFallback);
  }

  void setSensitivity(double v) => _commit(() => sensitivity = v.clamp(kGainMin, kGainMax));
  void setAccel(double v) => _commit(() => accel = v.clamp(0.0, 2.0));
  void setScrollSpeed(double v) => _commit(() => scrollSpeed = v.clamp(0.3, 3.0));
  void setInvertScroll(bool v) => _commit(() => invertScroll = v);
  void setSwapXY(bool v) => _commit(() => swapXY = v);
  void setInvertX(bool v) => _commit(() => invertX = v);
  void setInvertY(bool v) => _commit(() => invertY = v);
  void setWakeLock(bool v) => _commit(() => wakeLock = v);
  void setAutoReconnect(bool v) => _commit(() => autoReconnect = v);
  void setLockKeepAlive(bool v) => _commit(() => lockKeepAlive = v);
  void setUnicodeHexMode(bool v) => _commit(() => unicodeHexMode = v);
  void setMediaFallback(bool v) => _commit(() => mediaFallback = v);

  void resetPointers() => _commit(() {
        swapXY = false;
        invertX = false;
        invertY = false;
        sensitivity = 1.6;
        accel = 1.0;
        scrollSpeed = 1.0;
        invertScroll = false;
      });

  // ---- 滑杆位置 <-> 倍率 ----
  double get gainSliderT => gainToT(sensitivity);

  static double gainToT(double gain) {
    final g = gain.clamp(kGainMin, kGainMax);
    return (math.log(g / kGainMin) / math.log(kGainMax / kGainMin)).clamp(0.0, 1.0);
  }

  static double tToGain(double t) =>
      kGainMin * math.pow(kGainMax / kGainMin, t.clamp(0.0, 1.0));

  String get gainLabel {
    final g = sensitivity;
    if (g < 0.8) return '精细：适合小屏逐像素点选';
    if (g < 1.8) return '标准：接近 Mac 触控板';
    if (g < 3.5) return '快：日常大屏常用';
    if (g < 5.5) return '很快：27 寸 / 多屏';
    return '极快：4K 大屏';
  }

  String get accelLabel {
    if (accel <= 0.05) return '关闭：慢移快移同一速度，最可控';
    if (accel < 0.7) return '轻：慢移精细，快扫略加速';
    if (accel < 1.4) return '标准：类似 macOS 触控板';
    return '强：轻扫即跨越半个屏幕';
  }

  String get axisSummary {
    final parts = <String>[];
    if (swapXY) parts.add('X/Y 已交换');
    if (invertX) parts.add('X 已反转');
    if (invertY) parts.add('Y 已反转');
    return parts.isEmpty ? '默认方向' : parts.join(' · ');
  }
}
