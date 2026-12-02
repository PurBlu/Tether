/// HID 修饰键位（对应描述符里的 8 个 bit）
const int modCtrl = 0x01;
const int modShift = 0x02;
const int modOpt = 0x04;
const int modCmd = 0x08;

/// 常用键码
class K {
  static const enter = 0x28;
  static const esc = 0x29;
  static const backspace = 0x2A;
  static const tab = 0x2B;
  static const space = 0x2C;
  static const capsLock = 0x39;
  static const f1 = 0x3A;
  static const f10 = 0x43;
  static const f11 = 0x44;
  static const f12 = 0x45;
  static const f14 = 0x47;
  static const f15 = 0x48;
  static const home = 0x4A;
  static const pageUp = 0x4B;
  static const delete = 0x4C;
  static const end = 0x4D;
  static const pageDown = 0x4E;
  static const right = 0x4F;
  static const left = 0x50;
  static const down = 0x51;
  static const up = 0x52;

  static int digit(int d) => 0x1E + (d == 0 ? 9 : d - 1);
}

/// Consumer Control usage
class Consumer {
  static const volUp = 0x00E9;
  static const volDown = 0x00EA;
  static const mute = 0x00E2;
  static const playPause = 0x00CD;
}

class MacKey {
  const MacKey(this.label, this.sub, this.mods, this.keys);
  final String label;
  final String sub;
  final int mods;
  final List<int> keys;
}

/// 键盘页网格：21 个 Mac 高频快捷键
const List<MacKey> kShortcuts = [
  MacKey('复制', '⌘C', modCmd, [0x06]),
  MacKey('粘贴', '⌘V', modCmd, [0x19]),
  MacKey('剪切', '⌘X', modCmd, [0x1B]),
  MacKey('全选', '⌘A', modCmd, [0x04]),
  MacKey('撤销', '⌘Z', modCmd, [0x1D]),
  MacKey('重做', '⇧⌘Z', modCmd | modShift, [0x1D]),
  MacKey('保存', '⌘S', modCmd, [0x16]),
  MacKey('查找', '⌘F', modCmd, [0x09]),
  MacKey('关闭窗口', '⌘W', modCmd, [0x1A]),
  MacKey('退出 App', '⌘Q', modCmd, [0x14]),
  MacKey('隐藏窗口', '⌘H', modCmd, [0x0B]),
  MacKey('切换 App', '⌘Tab', modCmd, [K.tab]),
  MacKey('切换窗口', '⌘`', modCmd, [0x35]),
  MacKey('聚焦搜索', '⌘Space', modCmd, [K.space]),
  MacKey('切换输入法', '⌃Space', modCtrl, [K.space]),
  MacKey('锁屏', '⌃⌘Q', modCtrl | modCmd, [0x14]),
  MacKey('强制退出', '⌥⌘Esc', modOpt | modCmd, [K.esc]),
  MacKey('截全屏', '⇧⌘3', modCmd | modShift, [0x20]),
  MacKey('截图选区', '⇧⌘4', modCmd | modShift, [0x21]),
  MacKey('行首', '⌘←', modCmd, [K.left]),
  MacKey('行尾', '⌘→', modCmd, [K.right]),
];

/// 单字符 → (键码, 是否需要 Shift)
const Map<String, List<int>> _charMap = {
  'a': [0x04, 0], 'b': [0x05, 0], 'c': [0x06, 0], 'd': [0x07, 0], 'e': [0x08, 0],
  'f': [0x09, 0], 'g': [0x0A, 0], 'h': [0x0B, 0], 'i': [0x0C, 0], 'j': [0x0D, 0],
  'k': [0x0E, 0], 'l': [0x0F, 0], 'm': [0x10, 0], 'n': [0x11, 0], 'o': [0x12, 0],
  'p': [0x13, 0], 'q': [0x14, 0], 'r': [0x15, 0], 's': [0x16, 0], 't': [0x17, 0],
  'u': [0x18, 0], 'v': [0x19, 0], 'w': [0x1A, 0], 'x': [0x1B, 0], 'y': [0x1C, 0],
  'z': [0x1D, 0],
  '1': [0x1E, 0], '!': [0x1E, 1], '2': [0x1F, 0], '@': [0x1F, 1],
  '3': [0x20, 0], '#': [0x20, 1], '4': [0x21, 0], r'$': [0x21, 1],
  '5': [0x22, 0], '%': [0x22, 1], '6': [0x23, 0], '^': [0x23, 1],
  '7': [0x24, 0], '&': [0x24, 1], '8': [0x25, 0], '*': [0x25, 1],
  '9': [0x26, 0], '(': [0x26, 1], '0': [0x27, 0], ')': [0x27, 1],
  ' ': [0x2C, 0], '\n': [0x28, 0], '\t': [0x2B, 0],
  '-': [0x2D, 0], '_': [0x2D, 1], '=': [0x2E, 0], '+': [0x2E, 1],
  '[': [0x2F, 0], '{': [0x2F, 1], ']': [0x30, 0], '}': [0x30, 1],
  r'\': [0x31, 0], '|': [0x31, 1], ';': [0x33, 0], ':': [0x33, 1],
  "'": [0x34, 0], '"': [0x34, 1], '`': [0x35, 0], '~': [0x35, 1],
  ',': [0x36, 0], '<': [0x36, 1], '.': [0x37, 0], '>': [0x37, 1],
  '/': [0x38, 0], '?': [0x38, 1],
};

class KeyStroke {
  const KeyStroke(this.mods, this.key, {this.hold = false, this.label = ''});
  final int mods;
  final int key;
  final bool hold;
  final String label;
}

/// ASCII 文本 → 键码序列
List<KeyStroke> encodeAscii(String text) {
  final out = <KeyStroke>[];
  for (final ch in text.split('')) {
    final lower = ch.toLowerCase();
    final m = _charMap[lower];
    if (m == null) continue; // 中文/emoji 在 ASCII 模式下跳过
    final shift = m[1] == 1 || (ch != lower && ch.toUpperCase() == ch && _isLetter(ch));
    out.add(KeyStroke(shift ? modShift : 0, m[0], label: ch));
  }
  return out;
}

bool _isLetter(String ch) => RegExp(r'^[A-Za-z]$').hasMatch(ch);

/// 中文/任意 Unicode 字符 → Unicode Hex Input 的 4 位十六进制序列
/// 每位都是「⌥ + hex 键」，且必须保持 ⌥ 不放（hold=true）
List<KeyStroke> encodeUnicodeHex(String text) {
  final out = <KeyStroke>[];
  for (final rune in text.runes) {
    if (rune > 0xFFFF) continue; // Unicode Hex Input 只支持 BMP
    final hex = rune.toRadixString(16).padLeft(4, '0').toUpperCase();
    for (final c in hex.split('')) {
      final code = _hexKey(c);
      if (code == 0) continue;
      out.add(KeyStroke(modOpt, code, hold: true, label: c));
    }
    out.add(const KeyStroke(0, 0, label: 'commit'));
  }
  return out;
}

int _hexKey(String c) {
  final m = {
    '0': 0x27, '1': 0x1E, '2': 0x1F, '3': 0x20, '4': 0x21,
    '5': 0x22, '6': 0x23, '7': 0x24, '8': 0x25, '9': 0x26,
    'A': 0x04, 'B': 0x05, 'C': 0x06, 'D': 0x07, 'E': 0x08, 'F': 0x09,
  };
  return m[c] ?? 0;
}
