import 'dart:async';

import 'app_log.dart';
import 'hid_channel.dart';
import 'keycodes.dart';
import 'settings.dart';

enum MediaAction { volUp, volDown, playPause, mute }

class KeySender {
  KeySender({
    required this.hid,
    required this.settings,
    required this.log,
  });

  final HidChannel hid;
  final SettingsState settings;
  final LogStore log;

  Future<bool> shortcut(MacKey k) async {
    final ok = await hid.sendKey(modifiers: k.mods, keys: k.keys);
    log.add(LogKind.send, 'SEND 快捷键 ${k.sub} mods=${k.mods} keys=${k.keys} ${ok ? "" : "(未连接)"}');
    return ok;
  }

  Future<bool> rawKey(int mods, List<int> keys) async {
    final ok = await hid.sendKey(modifiers: mods, keys: keys);
    log.add(LogKind.send, 'SEND key mods=$mods keys=$keys');
    return ok;
  }

  /// 媒体键：优先 Consumer Control 报告；Mac 不认时降级为 F 键
  Future<bool> media(MediaAction a) async {
    if (settings.mediaFallback) {
      final key = switch (a) {
        MediaAction.volUp => K.f12,
        MediaAction.volDown => K.f11,
        MediaAction.mute => K.f10,
        MediaAction.playPause => K.f14,
      };
      final ok = await hid.sendKey(modifiers: 0, keys: [key]);
      log.add(LogKind.send, 'SEND 媒体键(降级 F 键) $key ${ok ? "" : "(未连接)"}');
      return ok;
    }
    final usage = switch (a) {
      MediaAction.volUp => Consumer.volUp,
      MediaAction.volDown => Consumer.volDown,
      MediaAction.mute => Consumer.mute,
      MediaAction.playPause => Consumer.playPause,
    };
    final ok = await hid.sendConsumer(usage);
    log.add(LogKind.send,
        'SEND 媒体键 usage=0x${usage.toRadixString(16)} ${ok ? "" : "(未连接)"}');
    return ok;
  }

  /// 发送文本。[onProgress] 用来在 UI 上显示进度。
  Future<int> typeText(
    String text, {
    void Function(int done, int total)? onProgress,
  }) async {
    if (text.isEmpty) return 0;

    final String mode;
    final List<KeyStroke> strokes;
    if (settings.unicodeHexMode) {
      mode = 'Unicode Hex';
      strokes = encodeUnicodeHex(text);
    } else {
      mode = 'ASCII 键码';
      strokes = encodeAscii(text);
    }

    final total = strokes.where((s) => s.key != 0).length;
    log.add(LogKind.sys, '开始输入 $total 个字符（$mode），原文长度 ${text.length}');

    var done = 0;
    for (final s in strokes) {
      if (s.key == 0) {
        // commit / 清修饰键
        await hid.sendKey(modifiers: 0, keys: const []);
      } else {
        await hid.sendKey(modifiers: s.mods, keys: [s.key], hold: s.hold);
        done++;
        onProgress?.call(done, total);
      }
      // 必须大于原生松键的 24ms，否则下一键会被上一键的"松开帧"顶掉
      await Future.delayed(Duration(milliseconds: s.hold ? 42 : 45));
    }
    await hid.sendKey(modifiers: 0, keys: const []);
    log.add(LogKind.sys, '输入完成：$total 个键');
    return total;
  }
}
