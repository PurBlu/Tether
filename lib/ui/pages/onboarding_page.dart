import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';

/// First-run guide: three steps covering what the app does, the pairing flow and
/// where to adjust things later. Shown once, and replayable from Settings.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _pageCount = 3;
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int i) {
    _controller.animateToPage(
      i,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    await context.read<SettingsState>().markOnboarded();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isLast = _index == _pageCount - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.obStep(_index + 1, _pageCount)),
        actions: [
          if (!isLast)
            TextButton(
              onPressed: _finish,
              child: Text(l.obSkip),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: (_index + 1) / _pageCount,
                  minHeight: 4,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _welcome(l, scheme),
                  _pairing(l, scheme),
                  _done(l, scheme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: FilledButton(
                  onPressed: isLast ? _finish : () => _go(_index + 1),
                  child: Text(isLast ? l.obStart : l.obNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcome(AppLocalizations l, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              'assets/icon/app_icon.png',
              width: 96,
              height: 96,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l.obWelcomeTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.35),
        ),
        const SizedBox(height: 10),
        Text(
          l.obWelcomeBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.6, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        _point(scheme, Icons.touch_app_outlined, l.obPoint1Title, l.obPoint1Body),
        _point(scheme, Icons.translate, l.obPoint2Title, l.obPoint2Body),
        _point(scheme, Icons.shield_outlined, l.obPoint3Title, l.obPoint3Body),
      ],
    );
  }

  Widget _point(ColorScheme scheme, IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(body,
                    style: TextStyle(
                        fontSize: 11.5, height: 1.5, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pairing(AppLocalizations l, ColorScheme scheme) {
    final link = context.watch<LinkState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        Text(l.obPairTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text(l.obPairBody,
            style: TextStyle(fontSize: 13, height: 1.6, color: scheme.onSurfaceVariant)),
        const SizedBox(height: 20),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            icon: Icon(link.discoverable ? Icons.refresh : Icons.wifi_tethering, size: 20),
            label: Text(link.discoverable ? l.dvReenablePairing : l.obPairAction),
            onPressed: () async {
              final ok = await link.askDiscoverable();
              if (!context.mounted) return;
              if (!ok) showToast(context, l.dvPairingFail, error: true);
            },
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: link.connected ? scheme.primaryContainer : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              if (link.connected)
                Icon(Icons.check_circle, size: 18, color: scheme.onPrimaryContainer)
              else
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary),
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  link.connected ? l.connectedTo(link.deviceName) : l.obPairWaiting,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: link.connected ? scheme.onPrimaryContainer : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(l.obPairTip,
            style: TextStyle(fontSize: 11.5, height: 1.55, color: scheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _done(AppLocalizations l, ColorScheme scheme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.task_alt, size: 56, color: scheme.primary),
        const SizedBox(height: 16),
        Text(l.obDoneTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text(l.obDoneBody,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.6, color: scheme.onSurfaceVariant)),
        const SizedBox(height: 18),
        Text(l.obDoneHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, height: 1.5, color: scheme.onSurfaceVariant)),
      ],
    );
  }
}
