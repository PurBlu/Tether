import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_log.dart';
import 'common.dart';

/// 可视化本地日志：最近 100 条，可滚动、可复制。
/// 复制出来的文本是纯文本，直接粘给开发者就能定位问题。
class LogPanel extends StatelessWidget {
  const LogPanel({super.key, this.height = 260});

  final double height;

  Color _color(LogKind k, ColorScheme s) {
    return switch (k) {
      LogKind.ptr => s.tertiary,
      LogKind.send => s.primary,
      LogKind.conn => s.secondary,
      LogKind.err => s.error,
      LogKind.sys => s.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LogStore>();
    final scheme = Theme.of(context).colorScheme;
    final lines = store.lines;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('运行日志',
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface)),
            const SizedBox(width: 8),
            Text('${lines.length}/100',
                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
            const Spacer(),
            IconButton(
              tooltip: '复制全部日志',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: store.dump()));
                if (context.mounted) showToast(context, '日志已复制，可直接粘贴提交');
              },
            ),
            IconButton(
              tooltip: '刷新',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.refresh, size: 18),
              onPressed: () => store.refresh(),
            ),
            IconButton(
              tooltip: '清空',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: () => store.clear(),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: lines.isEmpty
              ? Center(
                  child: Text('暂无日志',
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                )
              : ListView.builder(
                  reverse: false,
                  itemCount: lines.length,
                  itemBuilder: (c, i) {
                    final l = lines[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        l.text,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.35,
                          fontFamily: 'monospace',
                          color: _color(l.kind, scheme),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
