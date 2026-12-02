import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/keycodes.dart';
import '../../core/sender.dart';
import '../../core/settings.dart';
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
    final text = _ctrl.text;
    if (text.trim().isEmpty) {
      showToast(context, '请先输入要发送的内容');
      return;
    }
    final link = context.read<LinkState>();
    if (!link.connected) {
      showToast(context, '尚未连接 Mac，请先完成配对', error: true);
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
        if (mounted) setState(() {
          _done = d;
          _total = t;
        });
      },
    );
    if (!mounted) return;
    setState(() => _busy = false);
    showToast(context, '已发送 $n 个字符');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsState>();
    final link = context.watch<LinkState>();
    final hasCjk = RegExp(r'[\u4e00-\u9fa5]').hasMatch(_ctrl.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text('键盘'),
        actions: [
          IconButton(
            tooltip: '中文输入说明',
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
            // 中文输入前置提示：不解释原理，只给操作步骤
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
                      Icon(Icons.info_outline, size: 18, color: scheme.onTertiaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '输入中文需启用「Unicode 十六进制输入」',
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
                    'Mac 端：系统设置 → 键盘 → 输入法 → 编辑 → 添加「Unicode 十六进制输入」；'
                    '随后在本页启用下方开关。未启用时仅可输入英文与符号。',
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
                          '已启用 Unicode Hex 模式',
                          style: TextStyle(fontSize: 12.5, color: scheme.onTertiaryContainer),
                        ),
                      ),
                      Switch(
                        value: settings.unicodeHexMode,
                        onChanged: (v) => settings.setUnicodeHexMode(v),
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
                hintText: settings.unicodeHexMode ? '输入要发送的文字（支持中文）' : '输入要发送的文字（仅 ASCII）',
                filled: true,
                fillColor: scheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.backspace_outlined, size: 18),
                  tooltip: '清空',
                  onPressed: () => setState(() => _ctrl.clear()),
                ),
              ),
            ),
            const SizedBox(height: 10),

            if (hasCjk && !settings.unicodeHexMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '检测到中文内容，但 Unicode Hex 模式尚未启用，当前无法输出字符，请先启用上方开关。',
                  style: TextStyle(fontSize: 11.5, color: scheme.error),
                ),
              ),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _busy ? null : _send,
                icon: _busy
                    ? const SizedBox(
                        width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send, size: 18),
                label: Text(_busy
                    ? (_total == 0 ? '准备发送…' : '发送中 $_done/$_total')
                    : (link.connected ? '发送到 Mac' : '发送（未连接）')),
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

            // 回车键：编辑文本时使用频率最高，单独放大并置于醒目位置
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
                        final ok = await context.read<KeySender>().rawKey(0, const [K.enter]);
                        if (!context.mounted) return;
                        if (!ok) {
                          showToast(context, '发送失败：当前未连接 Mac', error: true);
                        }
                      },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.keyboard_return, size: 26),
                    const SizedBox(width: 10),
                    const Text(
                      '回车',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '相当于在 Mac 上按 Return',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Text('常用快捷键',
                    style: TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w700, color: scheme.onSurface)),
                const SizedBox(width: 8),
                Text('点击即可发送至 Mac',
                    style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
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
                      showToast(context, ok ? '已发送 ${k.sub}' : '发送失败：未连接', error: !ok);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(k.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface)),
                          const SizedBox(height: 3),
                          Text(k.sub,
                              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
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
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('在 Mac 上输入中文的步骤',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              SizedBox(height: 12),
              Text('1. 在 Mac 上打开「系统设置 → 键盘 → 输入法 → 编辑」\n'
                  '2. 点击「+」，搜索 Unicode，添加「Unicode 十六进制输入」\n'
                  '3. 在 Mac 右上角菜单切换至该输入法\n'
                  '4. 返回本页，启用「Unicode Hex 模式」\n'
                  '5. 输入中文后点击发送（每个字符约 0.2 秒）',
                  style: TextStyle(fontSize: 13, height: 1.7)),
              SizedBox(height: 10),
              Text('说明：该方案依赖 Mac 自带输入法将 4 位十六进制转换为字符，'
                  '因此必须切换至该输入法，否则中文无法输出。',
                  style: TextStyle(fontSize: 11.5, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}
