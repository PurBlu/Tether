import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/hid_channel.dart';
import '../../core/settings.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';
import 'calibration_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsState>();
    final link = context.watch<LinkState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: [
            SectionCard(
              title: '指针',
              subtitle: '调整指针与滚动的响应速度',
              children: [
                _ExpSlider(
                  label: '指针速度',
                  t: s.gainSliderT,
                  valueText: '${s.sensitivity.toStringAsFixed(2)}×',
                  hint: '${s.gainLabel}\n'
                      '滑杆按指数增长：左侧调节精细，右侧最高可至 8 倍。'
                      '27 寸显示器通常落在 2.5× 至 4× 区间；若 3× 仍偏慢，请继续向右调节。',
                  onT: (t) => s.setSensitivity(SettingsState.tToGain(t)),
                ),
                _ExpSlider(
                  label: '指针加速',
                  t: (s.accel / 2.0).clamp(0.0, 1.0),
                  valueText: s.accel.toStringAsFixed(1),
                  hint: s.accelLabel,
                  onT: (t) => s.setAccel(t * 2.0),
                ),
                _Slider(
                  label: '滚动速度',
                  value: s.scrollSpeed,
                  min: 0.3,
                  max: 3.0,
                  onChanged: s.setScrollSpeed,
                  hint: '双指上下滑动时的滚动幅度',
                ),
                LabeledSwitch(
                  title: '反转滚动方向',
                  subtitle: '当滚动方向与手指移动方向相反时启用',
                  value: s.invertScroll,
                  onChanged: s.setInvertScroll,
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: '方向校准',
              subtitle: s.axisSummary,
              trailing: link.connected
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('已连接',
                          style: TextStyle(fontSize: 10.5, color: scheme.primary)),
                    )
                  : null,
              children: [
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.control_camera, size: 20),
                    label: const Text('一键指针校准向导'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const CalibrationPage()),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '如不确定如何设置，可使用校准向导：依次确认四个方向，系统会自动修正下方开关。',
                  style: TextStyle(fontSize: 11, height: 1.4, color: scheme.onSurfaceVariant),
                ),
                const Divider(height: 22),
                LabeledSwitch(
                  title: '交换 X / Y 轴',
                  subtitle: '当上下移动表现为左右移动时启用',
                  value: s.swapXY,
                  onChanged: s.setSwapXY,
                ),
                LabeledSwitch(
                  title: '反转 X 轴',
                  subtitle: '当左右方向相反时启用',
                  value: s.invertX,
                  onChanged: s.setInvertX,
                ),
                LabeledSwitch(
                  title: '反转 Y 轴',
                  subtitle: '当上下方向相反时启用',
                  value: s.invertY,
                  onChanged: s.setInvertY,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      s.resetPointers();
                      showToast(context, '已恢复默认方向与灵敏度');
                    },
                    child: const Text('恢复默认'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: '输入',
              children: [
                LabeledSwitch(
                  title: 'Unicode Hex 模式（输入中文用）',
                  subtitle: '需先在 Mac 中添加「Unicode 十六进制输入」输入法并切换至该输入法',
                  value: s.unicodeHexMode,
                  onChanged: s.setUnicodeHexMode,
                ),
                LabeledSwitch(
                  title: '媒体键改用 F 键（兼容模式）',
                  subtitle: '媒体键无响应时启用，改为发送 F10/F11/F12/F14',
                  value: s.mediaFallback,
                  onChanged: s.setMediaFallback,
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: '系统',
              children: [
                LabeledSwitch(
                  title: '锁屏后保持连接',
                  subtitle: '通过前台服务与唤醒锁维持连接，锁屏或 Mac 休眠后可自动恢复，无需重新配对'
                      '（会略微增加耗电，建议开启）',
                  value: s.lockKeepAlive,
                  onChanged: (v) {
                    s.setLockKeepAlive(v);
                    context.read<HidChannel>().setKeepAlive(v);
                    showToast(context, v ? '已开启：锁屏后连接会尽量保持' : '已关闭：锁屏后可能断连');
                  },
                ),
                LabeledSwitch(
                  title: '保持屏幕常亮',
                  subtitle: '使用期间保持屏幕常亮',
                  value: s.wakeLock,
                  onChanged: s.setWakeLock,
                ),
                LabeledSwitch(
                  title: '启动时自动重连',
                  subtitle: '仅在应用冷启动时尝试一次；主动断开的连接不会被自动恢复',
                  value: s.autoReconnect,
                  onChanged: (v) {
                    s.setAutoReconnect(v);
                    showToast(context, v ? '下次启动会尝试自动重连' : '已关闭自动重连');
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('关于 Tether',
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'v1.0.0 · 通过蓝牙 HID 让 Android 手机变成 Mac 的键鼠。\n'
                      '不联网、不上传任何数据，日志只存在手机本地。',
                      style: TextStyle(
                          fontSize: 11.5, height: 1.5, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 指数映射滑杆：t 走 0~1 线性，实际值 = f(t) 由调用方决定
class _ExpSlider extends StatelessWidget {
  const _ExpSlider({
    required this.label,
    required this.t,
    required this.valueText,
    required this.hint,
    required this.onT,
  });

  final String label;
  final double t;
  final String valueText;
  final String hint;
  final ValueChanged<double> onT;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: TextStyle(fontSize: 13.5, color: scheme.onSurface)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  valueText,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: t.clamp(0.0, 1.0),
            min: 0,
            max: 1,
            onChanged: onT,
          ),
          Text(hint,
              style: TextStyle(fontSize: 10.5, height: 1.45, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _Slider extends StatelessWidget {
  const _Slider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.hint,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: TextStyle(fontSize: 13.5, color: scheme.onSurface)),
              const Spacer(),
              Text(value.toStringAsFixed(2),
                  style: TextStyle(
                      fontSize: 12.5,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                      color: scheme.primary)),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: ((max - min) * 10).round(),
            onChanged: onChanged,
          ),
          Text(hint,
              style: TextStyle(fontSize: 10.5, height: 1.4, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
