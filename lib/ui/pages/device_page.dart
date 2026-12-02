import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/hid_channel.dart';
import '../../core/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';
import '../widgets/log_panel.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
}

String _uptime(AppLocalizations l, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  if (h > 0) return l.durHours(h, m);
  if (m > 0) return l.durMinutes(m, s);
  return l.durSeconds(s);
}

class _DevicePageState extends State<DevicePage> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final link = context.watch<LinkState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.navDevice),
        actions: [
          IconButton(
            tooltip: l.dvRefreshTooltip,
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await link.refresh();
              if (context.mounted) showToast(context, l.dvRefreshed);
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: [
            StatusBanner(
              connected: link.connected,
              text: link.connected
                  ? l.connectedTo(link.deviceName)
                  : (link.recovering ? l.recovering : l.notConnected),
              sub: link.connected
                  ? '${link.address}  ·  ${l.dvUptime} ${_uptime(l, link.uptime)}'
                  : (link.recovering
                      ? l.dvRecoveringHint
                      : (link.registered ? l.dvRegisteredHint : l.dvUnregisteredHint)),
            ),
            const SizedBox(height: 12),

            if (!link.connected)
              ..._buildPairing(context, link, l)
            else
              ..._buildConnected(context, link, l),

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.dvLogTitle,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(l.dvLogHint,
                        style:
                            TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    const LogPanel(height: 220),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPairing(
      BuildContext context, LinkState link, AppLocalizations l) {
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsState>();

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.dvLocalInfo,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface)),
              const SizedBox(height: 10),
              _kv(l.dvDeviceName, link.selfName, scheme),
              _kv(
                l.dvBtAddress,
                link.selfAddress.isEmpty ? l.dvNeedPermission : link.selfAddress,
                scheme,
              ),
              _kv(l.dvSystem, 'Android API ${link.apiLevel}', scheme),
              _kv(l.dvDiscoverable, link.discoverable ? l.dvYes : l.dvNo, scheme),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  icon: const Icon(Icons.wifi_tethering, size: 20),
                  label: Text(
                      link.discoverable ? l.dvReenablePairing : l.dvEnablePairing),
                  onPressed: () async {
                    final ok = await link.askDiscoverable();
                    if (!context.mounted) return;
                    showToast(context, ok ? l.dvPairingOn : l.dvPairingFail,
                        error: !ok);
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.bluetooth, size: 18),
                  label: Text(l.dvOpenBtSettings),
                  onPressed: () => context.read<HidChannel>().openBluetoothSettings(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton.icon(
                  icon: const Icon(Icons.autorenew, size: 18),
                  label: Text(l.dvRebroadcast, textAlign: TextAlign.center),
                  onPressed: () async {
                    await link.broadcastAgain();
                    if (!context.mounted) return;
                    showToast(context, l.dvRebroadcastDone);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      SectionCard(
        title: l.dvPairStepsTitle,
        subtitle: l.dvPairStepsSub,
        children: [
          _Step(1, l.dvStep1Title, l.dvStep1Desc),
          _Step(2, l.dvStep2Title, l.dvStep2Desc),
          _Step(3, l.dvStep3Title, l.dvStep3Desc),
          _Step(4, l.dvStep4Title, l.dvStep4Desc),
          _Step(5, l.dvStep5Title, l.dvStep5Desc),
        ],
      ),
      const SizedBox(height: 12),
      Card(
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            leading: Icon(Icons.build_outlined, size: 20, color: scheme.primary),
            title: Text(l.dvFaqTitle,
                style:
                    const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              _Tip(l.dvFaq1Title, l.dvFaq1Body),
              _Tip(l.dvFaq2Title, l.dvFaq2Body),
              _Tip(l.dvFaq3Title, l.dvFaq3Body),
              _Tip(l.dvFaq4Title, l.dvFaq4Body),
              _Tip(l.dvFaq5Title, l.dvFaq5Body),
              _Tip(l.dvFaq6Title, l.dvFaq6Body),
              _Tip(l.dvFaq7Title, l.dvFaq7Body),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: LabeledSwitch(
            title: l.dvKeepAwakeTitle,
            subtitle: l.dvKeepAwakeSub,
            value: settings.wakeLock,
            onChanged: settings.setWakeLock,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildConnected(
      BuildContext context, LinkState link, AppLocalizations l) {
    final scheme = Theme.of(context).colorScheme;
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.computer, size: 20, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(link.deviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(l.online,
                        style: TextStyle(fontSize: 10.5, color: scheme.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _kv(l.dvBtAddress, link.address.isEmpty ? '—' : link.address, scheme),
              _kv(l.dvUptime, _uptime(l, link.uptime), scheme),
              _kv(l.dvHidState, link.registered ? l.dvRegistered : l.dvUnregistered,
                  scheme),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.link_off, size: 18),
                  label: Text(l.dvDisconnect),
                  style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                  onPressed: () async {
                    await link.userDisconnect();
                    if (!context.mounted) return;
                    showToast(context, l.dvDisconnectedToast);
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(l.dvManualDisconnectHint,
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: TextButton(
                  onPressed: () async {
                    await link.userConnectFresh();
                    await link.askDiscoverable();
                    if (!context.mounted) return;
                    showToast(context, l.dvReconnectedToast);
                  },
                  child: Text(l.dvReconnectPairing),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _kv(String k, String v, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child:
                Text(k, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(
              v,
              style: TextStyle(
                fontSize: 12.5,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.no, this.title, this.sub);
  final int no;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text('$no',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, height: 1.35)),
                const SizedBox(height: 2),
                Text(sub,
                    style: TextStyle(
                        fontSize: 11, height: 1.4, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.title, this.body);
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: scheme.onSurface)),
          const SizedBox(height: 2),
          Text(body,
              style: TextStyle(
                  fontSize: 11.5, height: 1.5, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
