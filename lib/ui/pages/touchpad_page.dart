import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/pointer_engine.dart';
import '../../core/sender.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

class TouchpadPage extends StatefulWidget {
  const TouchpadPage({super.key});

  @override
  State<TouchpadPage> createState() => _TouchpadPageState();
}

class _TouchpadPageState extends State<TouchpadPage> {
  int _lastWarn = 0;

  void _warnIfOffline(BuildContext context, String message) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastWarn < 3000) return;
    _lastWarn = now;
    showToast(context, message, error: true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final link = context.watch<LinkState>();
    final engine = context.read<PointerEngine>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.navTouchpad),
        actions: [
          IconButton(
            tooltip: l.tpHelpTitle,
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
              // 已连接时不显示状态条：触摸板本身就是连接可用的证据，
              // 只在未连接或恢复中提示用户。
              if (!link.connected)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: StatusBanner(
                    connected: false,
                    text: link.recovering ? l.recovering : l.notConnectedMac,
                    sub: link.recovering ? l.dvRecoveringHint : l.tpHintDisconnected,
                  ),
                ),
              Expanded(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) {
                    if (!link.connected) {
                      _warnIfOffline(context, l.tpWarnNotConnected);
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
                          link.connected ? l.tpPadHintConnected : l.tpPadHintDisconnected,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color:
                                link.connected ? scheme.onSurface : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          link.connected
                              ? l.tpPadLegendConnected
                              : l.tpPadLegendDisconnected,
                          textAlign: TextAlign.center,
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
    final l = AppLocalizations.of(context);
    final rows = <(String, String)>[
      (l.tpHelpMoveName, l.tpHelpMoveDesc),
      (l.tpHelpTapName, l.tpHelpTapDesc),
      (l.tpHelpTwoTapName, l.tpHelpTwoTapDesc),
      (l.tpHelpScrollName, l.tpHelpScrollDesc),
      (l.tpHelpDragName, l.tpHelpDragDesc),
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.tpHelpTitle,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 130,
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
      ),
    );
  }
}

class _MediaBar extends StatelessWidget {
  const _MediaBar();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sender = context.read<KeySender>();
    final settings = context.watch<SettingsState>();
    final scheme = Theme.of(context).colorScheme;

    Future<void> fire(MediaAction a) async {
      final ok = await sender.media(a);
      if (!context.mounted) return;
      if (!ok) showToast(context, l.sendFailedOffline, error: true);
    }

    final items = <(IconData, String, MediaAction)>[
      (Icons.volume_down, l.mediaVolumeDown, MediaAction.volDown),
      (Icons.play_arrow, l.mediaPlayPause, MediaAction.playPause),
      (Icons.volume_up, l.mediaVolumeUp, MediaAction.volUp),
      (Icons.volume_off, l.mediaMute, MediaAction.mute),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (settings.mediaFallback)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              l.mediaFallbackNote,
              style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant),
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
                          Text(it.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10)),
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
