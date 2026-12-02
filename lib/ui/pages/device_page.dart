import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/hid_channel.dart';
import '../../core/settings.dart';
import '../../state/link_state.dart';
import '../widgets/common.dart';
import '../widgets/log_panel.dart';

class DevicePage extends StatefulWidget {
  const DevicePage({super.key});

  @override
  State<DevicePage> createState() => _DevicePageState();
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
    final link = context.watch<LinkState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('设备'),
        actions: [
          IconButton(
            tooltip: '刷新状态',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await link.refresh();
              if (context.mounted) showToast(context, '状态已刷新');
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
                  ? '已连接 ${link.deviceName}'
                  : (link.recovering ? '正在自动恢复连接…' : '未连接'),
              sub: link.connected
                  ? '${link.address}  ·  已连接 ${link.uptimeText}'
                  : (link.recovering
                      ? '已保持 HID 广播，Mac 醒来后会自动连回来，不用重新配对'
                      : (link.registered
                          ? 'HID 已注册，等待 Mac 连接'
                          : 'HID 未注册，请点下面的按钮')),
            ),
            const SizedBox(height: 12),

            if (!link.connected) ..._buildPairing(context, link) else ..._buildConnected(context, link),

            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('调试日志（最近 100 条）',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('指针或按键无响应时，请点击「复制」并提交日志以便定位问题',
                        style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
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

  List<Widget> _buildPairing(BuildContext context, LinkState link) {
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsState>();

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('本机信息',
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: scheme.onSurface)),
              const SizedBox(height: 10),
              _kv('设备名', link.selfName, scheme),
              _kv('蓝牙地址', link.selfAddress.isEmpty ? '需要蓝牙权限' : link.selfAddress, scheme),
              _kv('系统', 'Android API ${link.apiLevel}', scheme),
              _kv('可被搜索', link.discoverable ? '是（5 分钟内）' : '否', scheme),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  icon: const Icon(Icons.wifi_tethering, size: 20),
                  label: Text(link.discoverable ? '重新开启配对模式' : '开启配对模式'),
                  onPressed: () async {
                    final ok = await link.askDiscoverable();
                    if (!context.mounted) return;
                    showToast(
                      context,
                      ok ? '已开启可被发现，请在 Mac 上连接 Tether' : '未能开启，请检查蓝牙开关与权限设置',
                      error: !ok,
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.bluetooth, size: 18),
                  label: const Text('打开本机蓝牙设置'),
                  onPressed: () => context.read<HidChannel>().openBluetoothSettings(),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton.icon(
                  icon: const Icon(Icons.autorenew, size: 18),
                  label: const Text('连接异常时重新广播 HID（无需重新配对）'),
                  onPressed: () async {
                    await link.broadcastAgain();
                    if (!context.mounted) return;
                    showToast(context, '已重新广播，请在 Mac 蓝牙列表中点击 Tether');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      SectionCard(
        title: '配对步骤',
        subtitle: '首次连接约需 30 秒',
        children: const [
          _Step(1, '点上面的「开启配对模式」', '系统提示「允许被附近设备发现」时，请选择允许'),
          _Step(2, '在 Mac 上操作：系统设置 → 蓝牙', '无需在手机上搜索 Mac，连接由 Mac 发起'),
          _Step(3, '在 Mac 的设备列表里找「Tether」并点连接', '若列表未显示，请等待 10 秒后重新打开蓝牙列表'),
          _Step(4, 'Mac 显示配对请求时，请选择「接受」', '若手机通知栏同时出现配对请求，请一并允许'),
          _Step(5, '返回本页显示「已连接」后即可使用', 'Mac 会把它识别为一个蓝牙键盘/鼠标'),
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
            title: const Text('连接故障排查',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: const [
              _Tip('① 系统版本', '蓝牙 HID 需要 Android 9 及以上版本，低于该版本的设备不支持此功能。'),
              _Tip('② 权限', '小米、华为、OPPO、vivo 等定制系统：进入「设置 → 应用 → Tether → 权限」，将「附近的设备」设为允许，并将省电策略设为「不限制」。'),
              _Tip('③ 连接方向', '连接由 Mac 主动发起，手机端仅需开启「可被发现」，无需搜索 Mac。'),
              _Tip('④ 移除旧的设备记录', '若 Mac 蓝牙列表中已存在 Tether，请先选择「移除设备」再重新配对。残留记录会导致连接停留在「已配对未连接」状态。'),
              _Tip('⑤ 系统弹窗', '手机通知栏出现「蓝牙配对请求」时必须选择允许，此项最易被忽略。'),
              _Tip('⑥ 干扰', '建议手机与 Mac 保持在 3 米范围内并避免隔墙；2.4GHz Wi-Fi 与蓝牙同时使用时可能出现偶发不稳定。'),
              _Tip('⑦ 已连接但无响应', '请查看下方调试日志：滑动触摸板时若无 SEND 记录，说明触摸事件未送达；若存在 SEND 记录但 Mac 无响应，请复制日志以便进一步分析。'),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: LabeledSwitch(
            title: '连上后保持屏幕常亮',
            subtitle: '避免手机息屏导致蓝牙降速',
            value: settings.wakeLock,
            onChanged: settings.setWakeLock,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildConnected(BuildContext context, LinkState link) {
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
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('在线',
                        style: TextStyle(fontSize: 10.5, color: scheme.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _kv('蓝牙地址', link.address.isEmpty ? '—' : link.address, scheme),
              _kv('已连接时长', link.uptimeText, scheme),
              _kv('HID 状态', link.registered ? '已注册' : '未注册', scheme),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.link_off, size: 18),
                  label: const Text('断开连接'),
                  style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                  onPressed: () async {
                    await link.userDisconnect();
                    if (!context.mounted) return;
                    showToast(context, '已断开，且不会自动重连');
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text('主动断开后应用不会自动重连，如需恢复请点击下方按钮。',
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
                    showToast(context, '已重新开启配对模式，请在 Mac 上连接');
                  },
                  child: const Text('重新连接 / 再次开启配对'),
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
            width: 78,
            child: Text(k,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(v,
                style: TextStyle(
                    fontSize: 12.5,
                    fontFamily: k == '蓝牙地址' ? 'monospace' : null,
                    color: scheme.onSurface)),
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
              style: TextStyle(fontSize: 11.5, height: 1.5, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
