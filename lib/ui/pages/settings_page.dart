import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/hid_channel.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';
import 'calibration_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  String _gainLabel(AppLocalizations l, double g) {
    if (g < 0.8) return l.stGainLevel1;
    if (g < 1.8) return l.stGainLevel2;
    if (g < 3.5) return l.stGainLevel3;
    if (g < 5.5) return l.stGainLevel4;
    return l.stGainLevel5;
  }

  String _accelLabel(AppLocalizations l, double a) {
    if (a <= 0.05) return l.stAccelLevel1;
    if (a < 0.7) return l.stAccelLevel2;
    if (a < 1.4) return l.stAccelLevel3;
    return l.stAccelLevel4;
  }

  String _axisSummary(AppLocalizations l, SettingsState s) {
    final parts = <String>[];
    if (s.swapXY) parts.add(l.stAxisSwap);
    if (s.invertX) parts.add(l.stAxisInvX);
    if (s.invertY) parts.add(l.stAxisInvY);
    return parts.isEmpty ? l.stAxisDefault : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsState>();
    final link = context.watch<LinkState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.stTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: [
            SectionCard(
              title: l.stPointerSection,
              subtitle: l.stPointerSub,
              children: [
                _ExpSlider(
                  label: l.stSpeed,
                  t: s.gainSliderT,
                  valueText: '${s.sensitivity.toStringAsFixed(2)}×',
                  hint: '${_gainLabel(l, s.sensitivity)}\n'
                      '${l.stSpeedHint1}${l.stSpeedHint2}',
                  onT: (t) => s.setSensitivity(SettingsState.tToGain(t)),
                ),
                _ExpSlider(
                  label: l.stAccel,
                  t: (s.accel / 2.0).clamp(0.0, 1.0),
                  valueText: s.accel.toStringAsFixed(1),
                  hint: _accelLabel(l, s.accel),
                  onT: (t) => s.setAccel(t * 2.0),
                ),
                _Slider(
                  label: l.stScrollSpeed,
                  value: s.scrollSpeed,
                  min: 0.3,
                  max: 3.0,
                  onChanged: s.setScrollSpeed,
                  hint: l.stScrollHint,
                ),
                LabeledSwitch(
                  title: l.stInvertScroll,
                  subtitle: l.stInvertScrollSub,
                  value: s.invertScroll,
                  onChanged: s.setInvertScroll,
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: l.stCalibSection,
              subtitle: _axisSummary(l, s),
              trailing: link.connected
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(l.stConnectedChip,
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
                    label: Text(l.stCalibButton),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const CalibrationPage()),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.stCalibHint,
                  style:
                      TextStyle(fontSize: 11, height: 1.4, color: scheme.onSurfaceVariant),
                ),
                const Divider(height: 22),
                LabeledSwitch(
                  title: l.stSwapXY,
                  subtitle: l.stSwapXYSub,
                  value: s.swapXY,
                  onChanged: s.setSwapXY,
                ),
                LabeledSwitch(
                  title: l.stInvertX,
                  subtitle: l.stInvertXSub,
                  value: s.invertX,
                  onChanged: s.setInvertX,
                ),
                LabeledSwitch(
                  title: l.stInvertY,
                  subtitle: l.stInvertYSub,
                  value: s.invertY,
                  onChanged: s.setInvertY,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      s.resetPointers();
                      showToast(context, l.stResetDone);
                    },
                    child: Text(l.stReset),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: l.stInputSection,
              children: [
                LabeledSwitch(
                  title: l.stUnicode,
                  subtitle: l.stUnicodeSub,
                  value: s.unicodeHexMode,
                  onChanged: s.setUnicodeHexMode,
                ),
                LabeledSwitch(
                  title: l.stMediaFallback,
                  subtitle: l.stMediaFallbackSub,
                  value: s.mediaFallback,
                  onChanged: s.setMediaFallback,
                ),
              ],
            ),
            const SizedBox(height: 12),

            SectionCard(
              title: l.stSystemSection,
              children: [
                LabeledSwitch(
                  title: l.stLockKeep,
                  subtitle: '${l.stLockKeepSub}${l.stLockKeepSubEnd}',
                  value: s.lockKeepAlive,
                  onChanged: (v) {
                    s.setLockKeepAlive(v);
                    context.read<HidChannel>().setKeepAlive(v);
                    showToast(context, v ? l.stLockKeepOn : l.stLockKeepOff);
                  },
                ),
                LabeledSwitch(
                  title: l.stKeepAwake,
                  subtitle: l.stKeepAwakeSub,
                  value: s.wakeLock,
                  onChanged: s.setWakeLock,
                ),
                LabeledSwitch(
                  title: l.stAutoReconnect,
                  subtitle: l.stAutoReconnectSub,
                  value: s.autoReconnect,
                  onChanged: (v) {
                    s.setAutoReconnect(v);
                    showToast(context, v ? l.stAutoReconnectOn : l.stAutoReconnectOff);
                  },
                ),
                const Divider(height: 22),
                _LanguagePicker(),
              ],
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.stAboutTitle,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'v1.1.1 · ${l.stAboutBody}',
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

class _LanguagePicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsState>();
    final scheme = Theme.of(context).colorScheme;
    final items = <(String, String)>[
      ('system', l.stLangSystem),
      ('zh', l.stLangZh),
      ('en', l.stLangEn),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.stLanguage,
              style: TextStyle(fontSize: 13.5, color: scheme.onSurface)),
          const SizedBox(height: 2),
          Text(l.stLanguageSub,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final it in items)
                ChoiceChip(
                  label: Text(it.$2),
                  selected: s.language == it.$1,
                  onSelected: (_) => s.setLanguage(it.$1),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Exponential slider: [t] travels 0–1 linearly, the mapped value is defined by
/// the caller.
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
          Slider(value: t.clamp(0.0, 1.0), min: 0, max: 1, onChanged: onT),
          Text(hint,
              style:
                  TextStyle(fontSize: 10.5, height: 1.45, color: scheme.onSurfaceVariant)),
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
              style:
                  TextStyle(fontSize: 10.5, height: 1.4, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
