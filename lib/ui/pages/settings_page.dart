import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/hid_channel.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/common.dart';
import 'calibration_page.dart';
import 'onboarding_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = context.watch<SettingsState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.stTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
          children: [
            _SectionHeader(
              icon: Icons.mouse_outlined,
              title: l.stSectionPointer,
              subtitle: l.stPointerSub,
            ),
            _Card(children: [
              _SliderTile(
                icon: Icons.speed_outlined,
                label: l.stSpeed,
                valueText: '${s.sensitivity.toStringAsFixed(2)}×',
                t: s.gainSliderT,
                hint: '${_gainLabel(l, s.sensitivity)}\n${l.stSpeedHint1}${l.stSpeedHint2}',
                onT: (t) => s.setSensitivity(SettingsState.tToGain(t)),
              ),
              _SliderTile(
                icon: Icons.trending_up,
                label: l.stAccel,
                valueText: s.accel.toStringAsFixed(1),
                t: (s.accel / 2.0).clamp(0.0, 1.0),
                hint: _accelLabel(l, s.accel),
                onT: (t) => s.setAccel(t * 2.0),
              ),
              _SliderTile(
                icon: Icons.swap_vert,
                label: l.stScrollSpeed,
                valueText: s.scrollSpeed.toStringAsFixed(2),
                t: (s.scrollSpeed - 0.3) / 2.7,
                hint: l.stScrollHint,
                onT: (t) => s.setScrollSpeed(0.3 + t * 2.7),
              ),
              _SwitchTile(
                icon: Icons.swap_horiz,
                title: l.stInvertScroll,
                subtitle: l.stInvertScrollSub,
                value: s.invertScroll,
                onChanged: s.setInvertScroll,
              ),
            ]),

            _SectionHeader(
              icon: Icons.control_camera_outlined,
              title: l.stSectionCalibration,
              subtitle: _axisSummary(l, s),
            ),
            _Card(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 50,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.center_focus_strong, size: 20),
                        label: Text(l.stCalibButton),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const CalibrationPage()),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.stCalibHint,
                      style: TextStyle(
                          fontSize: 11, height: 1.45, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _SwitchTile(
                icon: Icons.swap_vert_circle_outlined,
                title: l.stSwapXY,
                subtitle: l.stSwapXYSub,
                value: s.swapXY,
                onChanged: s.setSwapXY,
              ),
              _SwitchTile(
                icon: Icons.swap_horiz_rounded,
                title: l.stInvertX,
                subtitle: l.stInvertXSub,
                value: s.invertX,
                onChanged: s.setInvertX,
              ),
              _SwitchTile(
                icon: Icons.swap_vert_rounded,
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
            ]),

            _SectionHeader(
              icon: Icons.keyboard_outlined,
              title: l.stSectionInput,
            ),
            _Card(children: [
              _SwitchTile(
                icon: Icons.translate,
                title: l.stUnicode,
                subtitle: l.stUnicodeSub,
                value: s.unicodeHexMode,
                onChanged: s.setUnicodeHexMode,
              ),
              _SwitchTile(
                icon: Icons.music_note_outlined,
                title: l.stMediaFallback,
                subtitle: l.stMediaFallbackSub,
                value: s.mediaFallback,
                onChanged: s.setMediaFallback,
              ),
            ]),

            _SectionHeader(
              icon: Icons.bluetooth,
              title: l.stSectionConnection,
            ),
            _Card(children: [
              _SwitchTile(
                icon: Icons.lock_clock_outlined,
                title: l.stLockKeep,
                subtitle: '${l.stLockKeepSub}${l.stLockKeepSubEnd}',
                value: s.lockKeepAlive,
                onChanged: (v) {
                  s.setLockKeepAlive(v);
                  context.read<HidChannel>().setKeepAlive(v);
                  showToast(context, v ? l.stLockKeepOn : l.stLockKeepOff);
                },
              ),
              _SwitchTile(
                icon: Icons.lightbulb_outline,
                title: l.stKeepAwake,
                subtitle: l.stKeepAwakeSub,
                value: s.wakeLock,
                onChanged: s.setWakeLock,
              ),
              _SwitchTile(
                icon: Icons.autorenew,
                title: l.stAutoReconnect,
                subtitle: l.stAutoReconnectSub,
                value: s.autoReconnect,
                onChanged: (v) {
                  s.setAutoReconnect(v);
                  showToast(context, v ? l.stAutoReconnectOn : l.stAutoReconnectOff);
                },
              ),
            ]),

            _SectionHeader(
              icon: Icons.info_outline,
              title: l.stHelpSection,
            ),
            _Card(children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: const Icon(Icons.menu_book_outlined, size: 20),
                title: Text(l.stReplayGuide, style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(l.stReplayGuideSub,
                    style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                trailing: const Icon(Icons.chevron_right, size: 18),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const OnboardingPage()),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/icon/app_icon.png',
                      width: 26, height: 26, filterQuality: FilterQuality.medium),
                ),
                title: Text(l.appTitle, style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(l.stAboutVersion,
                    style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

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
}

/// Section heading with an icon, used to break the page into groups instead of
/// presenting a flat list of switches.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  color: scheme.primary)),
          if (subtitle != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Column(children: children),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 19, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13.5, color: scheme.onSurface)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!,
                        style: TextStyle(
                            fontSize: 11, height: 1.35, color: scheme.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.t,
    required this.hint,
    required this.onT,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final double t;
  final String hint;
  final ValueChanged<double> onT;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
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
                    fontSize: 12,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 31),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Slider(
                  value: t.clamp(0.0, 1.0),
                  onChanged: onT,
                ),
                Text(hint,
                    style: TextStyle(
                        fontSize: 10.5, height: 1.45, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
