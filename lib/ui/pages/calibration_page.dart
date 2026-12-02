import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/pointer_engine.dart';
import '../../core/settings.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

enum _Dir { right, left, up, down }

const _steps = [_Dir.right, _Dir.left, _Dir.up, _Dir.down];

String _label(_Dir d) => switch (d) {
      _Dir.right => '向右',
      _Dir.left => '向左',
      _Dir.up => '向上',
      _Dir.down => '向下',
    };

IconData _icon(_Dir d) => switch (d) {
      _Dir.right => Icons.arrow_forward,
      _Dir.left => Icons.arrow_back,
      _Dir.up => Icons.arrow_upward,
      _Dir.down => Icons.arrow_downward,
    };

/// 一键指针校准向导：只问"看到指针往哪走了"这一件事，方向不对自动改开关。
class CalibrationPage extends StatefulWidget {
  const CalibrationPage({super.key});

  @override
  State<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends State<CalibrationPage> {
  int _index = 0;
  int _attempt = 0;
  bool _testing = false;
  bool _asking = false;
  bool _manual = false;
  bool _finished = false;
  final List<_Dir> _fixed = [];

  _Dir get _current => _steps[_index];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final link = context.watch<LinkState>();
    final settings = context.watch<SettingsState>();

    return Scaffold(
      appBar: AppBar(title: const Text('指针校准向导')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (!link.connected)
              _notConnected(context)
            else if (_finished)
              _doneView(context)
            else ...[
              Row(
                children: [
                  Text('第 ${_index + 1} / 4 步',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.primary)),
                  const Spacer(),
                  if (_attempt > 0)
                    Text('已自动修正 $_attempt 次',
                        style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_index + (_asking ? 0.6 : 0.2)) / 4,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 18),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Icon(_testing ? Icons.sync : _icon(_current),
                          size: 44, color: scheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        _testing
                            ? '正在把指针往「${_label(_current)}」推…'
                            : '请观察 Mac 屏幕上的指针',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _asking
                            ? '刚才那一下，指针实际往哪个方向走了？'
                            : '点击下方按钮后，应用将固定移动 40 像素，请观察后再作答。',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      if (!_asking)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: FilledButton.icon(
                            onPressed: _testing ? null : _startTest,
                            icon: Icon(_icon(_current), size: 22),
                            label: Text('测试${_label(_current)}',
                                style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              if (_asking) ...[
                const SizedBox(height: 14),
                Text('指针实际往哪走了？',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600, color: scheme.onSurface)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in _Dir.values)
                      SizedBox(
                        width: (MediaQuery.of(context).size.width - 32 - 8) / 2,
                        height: 50,
                        child: OutlinedButton.icon(
                          icon: Icon(_icon(d), size: 18),
                          label: Text(_label(d)),
                          onPressed: () => _answer(d),
                        ),
                      ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width - 32,
                      height: 48,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.block, size: 18),
                        label: const Text('完全没动'),
                        onPressed: () => _answer(null),
                      ),
                    ),
                  ],
                ),
              ],

              if (_manual) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('自动修正未生效，请手动调整下列选项',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        LabeledSwitch(
                          title: '交换 X / Y 轴',
                          subtitle: '上下移动变成了左右移动',
                          value: settings.swapXY,
                          onChanged: settings.setSwapXY,
                        ),
                        LabeledSwitch(
                          title: '反转 X 轴',
                          subtitle: '左右相反',
                          value: settings.invertX,
                          onChanged: settings.setInvertX,
                        ),
                        LabeledSwitch(
                          title: '反转 Y 轴',
                          subtitle: '上下相反',
                          value: settings.invertY,
                          onChanged: settings.setInvertY,
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _manual = false;
                                _asking = false;
                                _attempt = 0;
                              });
                            },
                            child: const Text('改好了，再测一次'),
                          ),
                        ),
                        TextButton(
                          onPressed: _next,
                          child: const Text('跳过这一步'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _notConnected(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 40),
            const SizedBox(height: 12),
            const Text('校准需要先把手机连上 Mac',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text('校准依赖真实的指针反馈判断方向，请先在「设备」页完成配对。',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('返回'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _doneView(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.check_circle, size: 48, color: scheme.primary),
            const SizedBox(height: 12),
            const Text('校准完成，已保存',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('四个方向已全部匹配。更换手机或重装应用后可再次校准。',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('完成'),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                _index = 0;
                _attempt = 0;
                _asking = false;
                _manual = false;
                _finished = false;
                _fixed.clear();
              }),
              child: const Text('再校准一次'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startTest() async {
    final engine = context.read<PointerEngine>();
    setState(() {
      _testing = true;
      _asking = false;
      _manual = false;
    });
    final (dx, dy) = switch (_current) {
      _Dir.right => (40.0, 0.0),
      _Dir.left => (-40.0, 0.0),
      _Dir.up => (0.0, -40.0),
      _Dir.down => (0.0, 40.0),
    };
    await engine.testSwipe(dx, dy);
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    setState(() {
      _testing = false;
      _asking = true;
    });
  }

  void _answer(_Dir? actual) {
    if (actual == null) {
      showToast(context,
          '指针未移动：请先确认「设备」页显示已连接；若已连接仍无响应，请复制调试日志以便分析', error: true);
      setState(() {
        _asking = false;
        _manual = true;
      });
      return;
    }

    if (actual == _current) {
      _fixed.add(actual);
      showToast(context, '「${_label(_current)}」方向正确');
      _next();
      return;
    }

    if (_attempt >= 2) {
      setState(() => _manual = true);
      showToast(context, '自动修正两次仍未生效，请手动调整下方开关', error: true);
      return;
    }

    final note = _autoFix(_current, actual);
    _attempt++;
    setState(() {
      _asking = false;
      _manual = false;
    });
    showToast(context, note);
    // 改完立刻用同样的位移复测，让用户亲眼看到"改对了"
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _startTest();
    });
  }

  String _autoFix(_Dir expected, _Dir actual) {
    final s = context.read<SettingsState>();
    final expectedHorizontal = expected == _Dir.right || expected == _Dir.left;
    final actualHorizontal = actual == _Dir.right || actual == _Dir.left;

    if (expectedHorizontal == actualHorizontal) {
      // 同一条轴上但方向反了 → 反转该轴
      if (expectedHorizontal) {
        s.setInvertX(!s.invertX);
        return '检测到左右反向，已为您自动勾选【反转 X 轴】';
      }
      s.setInvertY(!s.invertY);
      return '检测到上下反向，已为您自动勾选【反转 Y 轴】';
    }
    // 变成垂直方向 → 轴序错乱
    s.setSwapXY(!s.swapXY);
    return '检测到轴序错乱，已为您自动勾选【交换 X/Y 轴】';
  }

  void _next() {
    if (_index >= _steps.length - 1) {
      setState(() {
        _finished = true;
        _asking = false;
        _manual = false;
      });
      return;
    }
    setState(() {
      _index++;
      _attempt = 0;
      _asking = false;
      _manual = false;
      _testing = false;
    });
  }
}
