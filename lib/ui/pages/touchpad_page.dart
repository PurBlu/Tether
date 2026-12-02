import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/pointer_engine.dart';
import '../../core/sender.dart';
import '../../core/settings.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

class TouchpadPage extends StatefulWidget {
  const TouchpadPage({super.key});

  @override
  State<TouchpadPage> createState() => _TouchpadPageState();
}

class _TouchpadPageState extends State<TouchpadPage> {
  int _lastWarn = 0;

  void _warnIfOffline(BuildContext context) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastWarn < 3000) return;
    _lastWarn = now;
    showToast(context, '尚未连接 Mac，请先在「设备」页开启配对模式', error: true);
  }

  @override
  Widget build(BuildContext context) {
    final link = context.watch<LinkState>();
    final engine = context.read<PointerEngine>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('触摸板'),
        actions: [
          IconButton(
            tooltip: '手势说明',
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showHelp(context),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Column(
            children: [
              StatusBanner(
                connected: link.connected,
                text: link.connected ? '已连接 ${link.deviceName}' : '未连接 Mac',
                sub: link.connected
                    ? '单指移动 · 轻点左键 · 双指滚动 · 双指轻点右键 · 连点两下＝双击'
                    : '请先在「设备」页开启配对模式，再于 Mac 蓝牙列表中选择 Tether',
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) {
                    if (!link.connected) {
                      _warnIfOffline(context);
                      return;
                    }
                    engine.onDown(e);
                  },
                  onPointerMove: (e) {
                    if (link.connected) engine.onMove(e);
                  },
                  onPointerUp: (e) {
                    if (link.connected) engine.onUp(e);
                  },
                  onPointerCancel: (e) {
                    if (link.connected) engine.onCancel(e);
                  },
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: link.connected
                            ? scheme.primary.withValues(alpha: 0.35)
                            : scheme.outlineVariant,
                        width: link.connected ? 1.4 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          link.connected ? Icons.touch_app : Icons.link_off,
                          size: 46,
                          color: link.connected
                              ? scheme.primary.withValues(alpha: 0.55)
                              : scheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          link.connected ? '在这里滑动即可控制 Mac 指针' : '未连接',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: link.connected ? scheme.onSurface : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          link.connected
                              ? '轻点＝左键　双指轻点＝右键　双指滑动＝滚动'
                              : '连接成功后此区域方可使用',
                          style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const _MediaBar(),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) {
        const rows = [
          ('单指滑动', '移动 Mac 指针'),
          ('单指轻点', '鼠标左键（点两下＝双击打开）'),
          ('双指轻点', '鼠标右键'),
          ('双指上下滑', '页面滚动'),
          ('按住后滑动', '拖动窗口 / 选中文字'),
        ];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('手势说明',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 110,
                          child: Text(r.$1,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                        Expanded(
                          child: Text(r.$2,
                              style: const TextStyle(fontSize: 13, height: 1.4)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MediaBar extends StatelessWidget {
  const _MediaBar();

  @override
  Widget build(BuildContext context) {
    final sender = context.read<KeySender>();
    final settings = context.watch<SettingsState>();

    Future<void> fire(MediaAction a) async {
      final ok = await sender.media(a);
      if (!context.mounted) return;
      if (!ok) showToast(context, '发送失败：当前未连接 Mac', error: true);
    }

    const items = [
      (Icons.volume_down, '音量-', MediaAction.volDown),
      (Icons.play_arrow, '播放/暂停', MediaAction.playPause),
      (Icons.volume_up, '音量+', MediaAction.volUp),
      (Icons.volume_off, '静音', MediaAction.mute),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (settings.mediaFallback)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '媒体键当前为兼容模式：发送 F10/F11/F12/F14',
              style: TextStyle(
                fontSize: 10.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Row(
          children: [
            for (final it in items)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: SizedBox(
                    height: 54,
                    child: FilledButton.tonal(
                      onPressed: () => fire(it.$3),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(it.$1, size: 20),
                          const SizedBox(height: 2),
                          Text(it.$2, style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
