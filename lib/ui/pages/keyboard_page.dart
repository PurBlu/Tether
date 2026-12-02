import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/keycodes.dart';
import '../../core/sender.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

class KeyboardPage extends StatefulWidget {
  const KeyboardPage({super.key});

  @override
  State<KeyboardPage> createState() => _KeyboardPageState();
}

class _KeyboardPageState extends State<KeyboardPage> {
  final TextEditingController _ctrl = TextEditingController();
  bool _busy = false;
  int _done = 0;
  int _total = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final text = _ctrl.text;
    if (text.trim().isEmpty) {
      showToast(context, l.kbEmptyInput);
      return;
    }
    if (!context.read<LinkState>().connected) {
      showToast(context, l.kbNotPaired, error: true);
      return;
    }
    final sender = context.read<KeySender>();
    setState(() {
      _busy = true;
      _done = 0;
      _total = 0;
    });
    final n = await sender.typeText(
      text,
      onProgress: (d, t) {
        if (mounted) {
          setState(() {
            _done = d;
            _total = t;
          });
        }
      },
    );
    if (!mounted) return;
    setState(() => _busy = false);
    showToast(context, l.kbSent(n));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsState>();
    final link = context.watch<LinkState>();
    final hasCjk = RegExp(r'[\u4e00-\u9fa5]').hasMatch(_ctrl.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.kbTitle),
        actions: [
          IconButton(
            tooltip: l.kbImeHelpTooltip,
            icon: const Icon(Icons.translate),
            onPressed: () => _showImeHelp(context),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 18, color: scheme.onTertiaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l.kbWarnTitle,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: scheme.onTertiaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.kbWarnBody,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.45,
                      color: scheme.onTertiaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.kbUnicodeSwitch,
                          style: TextStyle(
                              fontSize: 12.5, color: scheme.onTertiaryContainer),
                        ),
                      ),
                      Switch(
                        value: settings.unicodeHexMode,
                        onChanged: settings.setUnicodeHexMode,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _ctrl,
              minLines: 2,
              maxLines: 4,
              enabled: !_busy,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: settings.unicodeHexMode ? l.kbHintZh : l.kbHintAscii,
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  tooltip: l.kbClear,
                  onPressed: () => setState(_ctrl.clear),
                ),
              ),
            ),
            const SizedBox(height: 10),

            if (hasCjk && !settings.unicodeHexMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l.kbCjkWarning,
                  style: TextStyle(fontSize: 11.5, color: scheme.error),
                ),
              ),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _busy ? null : _send,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send, size: 18),
                label: Text(_busy
                    ? (_total == 0 ? l.kbPreparing : l.kbSending(_done, _total))
                    : (link.connected ? l.kbSend : l.kbSendOffline)),
              ),
            ),
            if (_busy)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(
                  value: _total == 0 ? null : _done / _total,
                  minHeight: 3,
                ),
              ),

            const SizedBox(height: 12),

            // Return is the most frequently used key while editing text, so it
            // is rendered at full width and given visual priority.
            SizedBox(
              height: 62,
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _busy
                    ? null
                    : () async {
                        final ok =
                            await context.read<KeySender>().rawKey(0, const [K.enter]);
                        if (!context.mounted) return;
                        if (!ok) showToast(context, l.sendFailedOffline, error: true);
                      },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.keyboard_return, size: 26),
                    const SizedBox(width: 10),
                    Text(
                      l.kbEnter,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        l.kbEnterHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Text(l.kbShortcutsTitle,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.kbShortcutsHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kShortcuts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.55,
              ),
              itemBuilder: (c, i) {
                final k = kShortcuts[i];
                return Material(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final ok = await context.read<KeySender>().shortcut(k);
                      if (!context.mounted) return;
                      showToast(context, ok ? l.kbSentShortcut(k.sub) : l.kbSendFailed,
                          error: !ok);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            shortcutLabel(l, k.id),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: scheme.onSurface),
                          ),
                          const SizedBox(height: 3),
                          Text(k.sub,
                              style: TextStyle(
                                  fontSize: 11, color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showImeHelp(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.kbImeSheetTitle,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text(
                '${l.kbImeStep1}\n${l.kbImeStep2}\n${l.kbImeStep3}\n'
                '${l.kbImeStep4}\n${l.kbImeStep5}',
                style: const TextStyle(fontSize: 13, height: 1.7),
              ),
              const SizedBox(height: 10),
              Text(l.kbImeNote,
                  style: const TextStyle(fontSize: 11.5, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}
