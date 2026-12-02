import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_log.dart';
import '../../l10n/app_localizations.dart';
import 'common.dart';

/// Bounded activity log: the last 100 entries, scrollable and copyable.
/// The copied text is plain text, so it can be submitted as-is for analysis.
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
    final l = AppLocalizations.of(context);
    final store = context.watch<LogStore>();
    final scheme = Theme.of(context).colorScheme;
    final lines = store.lines;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l.logTitle,
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface)),
            const SizedBox(width: 8),
            Text('${lines.length}/${LogStore.maxLines}',
                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
            const Spacer(),
            IconButton(
              tooltip: l.logCopyAll,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: store.dump()));
                if (context.mounted) showToast(context, l.logCopied);
              },
            ),
            IconButton(
              tooltip: l.refresh,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.refresh, size: 18),
              onPressed: () => store.refresh(),
            ),
            IconButton(
              tooltip: l.clear,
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
                  child: Text(l.logEmpty,
                      style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                )
              : ListView.builder(
                  itemCount: lines.length,
                  itemBuilder: (c, i) {
                    final line = lines[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        line.text,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.35,
                          fontFamily: 'monospace',
                          color: _color(line.kind, scheme),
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
