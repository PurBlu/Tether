import 'package:flutter/foundation.dart';

/// 日志类别：PTR=触摸/指针，SEND=实际发出去的 HID，CONN=连接事件，SYS=系统，ERR=错误
enum LogKind { ptr, send, conn, sys, err }

class LogLine {
  LogLine(this.kind, this.msg) : at = DateTime.now();

  final LogKind kind;
  final String msg;
  final DateTime at;

  String get stamp {
    String p(int v, [int n = 2]) => v.toString().padLeft(n, '0');
    return '${p(at.hour)}:${p(at.minute)}:${p(at.second)}.${p(at.millisecond, 3)}';
  }

  String get text => '$stamp ${kind.name.toUpperCase().padRight(4)} $msg';
}

/// 环形缓冲：只保留最近 100 条，避免长连接下内存膨胀
class LogStore extends ChangeNotifier {
  static const int maxLines = 100;

  final List<LogLine> _lines = [];
  List<LogLine> get lines => List.unmodifiable(_lines.reversed.toList());

  /// PTR/SEND 这类高频日志做限流：每秒最多 8 条，防止刷屏把真正有用的连接日志挤掉
  int _sampleWindow = 0;
  int _sampleCount = 0;

  void add(LogKind kind, String msg, {bool sample = false}) {
    if (sample) {
      final w = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (w != _sampleWindow) {
        _sampleWindow = w;
        _sampleCount = 0;
      }
      if (++_sampleCount > 8) return;
    }
    _lines.add(LogLine(kind, msg));
    while (_lines.length > maxLines) {
      _lines.removeAt(0);
    }
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }

  /// 让外部（日志面板的刷新按钮）也能触发重建
  void refresh() => notifyListeners();

  String dump() {
    final buf = StringBuffer();
    buf.writeln('=== Tether 调试日志 ${DateTime.now()} ===');
    for (final l in _lines) {
      buf.writeln(l.text);
    }
    return buf.toString();
  }
}
