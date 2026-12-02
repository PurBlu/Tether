import '../l10n/app_localizations.dart';

/// HID modifier bits (the 8 bits of the keyboard modifier byte).
const int modCtrl = 0x01;
const int modShift = 0x02;
const int modOpt = 0x04;
const int modCmd = 0x08;

/// Frequently used HID key codes.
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

/// Consumer Control usages.
class Consumer {
  static const volUp = 0x00E9;
  static const volDown = 0x00EA;
  static const mute = 0x00E2;
  static const playPause = 0x00CD;
}

/// A shortcut button: a stable [id] for localization, a language-neutral key
/// combination label, and the HID payload to send.
class MacKey {
  const MacKey(this.id, this.sub, this.mods, this.keys);
  final String id;
  final String sub;
  final int mods;
  final List<int> keys;
}

/// 21 frequently used macOS shortcuts.
const List<MacKey> kShortcuts = [
  MacKey('copy', '⌘C', modCmd, [0x06]),
  MacKey('paste', '⌘V', modCmd, [0x19]),
  MacKey('cut', '⌘X', modCmd, [0x1B]),
  MacKey('selectAll', '⌘A', modCmd, [0x04]),
  MacKey('undo', '⌘Z', modCmd, [0x1D]),
  MacKey('redo', '⇧⌘Z', modCmd | modShift, [0x1D]),
  MacKey('save', '⌘S', modCmd, [0x16]),
  MacKey('find', '⌘F', modCmd, [0x09]),
  MacKey('closeWindow', '⌘W', modCmd, [0x1A]),
  MacKey('quit', '⌘Q', modCmd, [0x14]),
  MacKey('hide', '⌘H', modCmd, [0x0B]),
  MacKey('appSwitcher', '⌘Tab', modCmd, [K.tab]),
  MacKey('windowSwitcher', '⌘`', modCmd, [0x35]),
  MacKey('spotlight', '⌘Space', modCmd, [K.space]),
  MacKey('inputSource', '⌃Space', modCtrl, [K.space]),
  MacKey('lockScreen', '⌃⌘Q', modCtrl | modCmd, [0x14]),
  MacKey('forceQuit', '⌥⌘Esc', modOpt | modCmd, [K.esc]),
  MacKey('screenshotFull', '⇧⌘3', modCmd | modShift, [0x20]),
  MacKey('screenshotArea', '⇧⌘4', modCmd | modShift, [0x21]),
  MacKey('lineStart', '⌘←', modCmd, [K.left]),
  MacKey('lineEnd', '⌘→', modCmd, [K.right]),
];

String shortcutLabel(AppLocalizations l, String id) => switch (id) {
      'copy' => l.scCopy,
      'paste' => l.scPaste,
      'cut' => l.scCut,
      'selectAll' => l.scSelectAll,
      'undo' => l.scUndo,
      'redo' => l.scRedo,
      'save' => l.scSave,
      'find' => l.scFind,
      'closeWindow' => l.scCloseWindow,
      'quit' => l.scQuit,
      'hide' => l.scHide,
      'appSwitcher' => l.scAppSwitcher,
      'windowSwitcher' => l.scWindowSwitcher,
      'spotlight' => l.scSpotlight,
      'inputSource' => l.scInputSource,
      'lockScreen' => l.scLockScreen,
      'forceQuit' => l.scForceQuit,
      'screenshotFull' => l.scScreenshotFull,
      'screenshotArea' => l.scScreenshotArea,
      'lineStart' => l.scLineStart,
      'lineEnd' => l.scLineEnd,
      _ => id,
    };

/// Single character → (key code, shift required).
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

/// ASCII text → HID key sequence.
List<KeyStroke> encodeAscii(String text) {
  final out = <KeyStroke>[];
  for (final ch in text.split('')) {
    final lower = ch.toLowerCase();
    final m = _charMap[lower];
    if (m == null) continue; // Non-ASCII characters are skipped in this mode.
    final shift = m[1] == 1 || (ch != lower && ch.toUpperCase() == ch && _isLetter(ch));
    out.add(KeyStroke(shift ? modShift : 0, m[0], label: ch));
  }
  return out;
}

bool _isLetter(String ch) => RegExp(r'^[A-Za-z]$').hasMatch(ch);

/// Any BMP character → four hexadecimal digits for the macOS Unicode Hex Input
/// source. Each stroke holds Option; a commit stroke releases it.
List<KeyStroke> encodeUnicodeHex(String text) {
  final out = <KeyStroke>[];
  for (final rune in text.runes) {
    if (rune > 0xFFFF) continue; // Unicode Hex Input only supports the BMP.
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
  const m = {
    '0': 0x27, '1': 0x1E, '2': 0x1F, '3': 0x20, '4': 0x21,
    '5': 0x22, '6': 0x23, '7': 0x24, '8': 0x25, '9': 0x26,
    'A': 0x04, 'B': 0x05, 'C': 0x06, 'D': 0x07, 'E': 0x08, 'F': 0x09,
  };
  return m[c] ?? 0;
}
