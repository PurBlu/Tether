// Generates every Android launcher icon from the master artwork in assets/icon.
//
//   assets/icon/app_icon_source.png      composed artwork (gradient + phone + cursor)
//   assets/icon/app_icon_background.png  background layer only (reference)
//
// Adaptive icons use the composed artwork full-bleed as the foreground layer: the
// launcher mask crops the rounded corners, which keeps the gradient continuous and
// avoids the "icon inside an icon" look produced by inset scaling. The background
// layer is a solid colour sampled from the artwork, and is only visible during
// launcher transitions.
//
// Run with: dart run tool/gen_icons.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const String sourcePath = 'assets/icon/app_icon_source.png';
const String backgroundPath = 'assets/icon/app_icon_background.png';
const String resDir = 'android/app/src/main/res';
const String assetOutDir = 'assets/icon';

/// Legacy launcher icon sizes in pixels, per density bucket.
const Map<String, int> legacySizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

/// Adaptive layers are 108dp.
const Map<String, int> adaptiveSizes = {
  'mdpi': 108,
  'hdpi': 162,
  'xhdpi': 216,
  'xxhdpi': 324,
  'xxxhdpi': 432,
};

void main() {
  final source = img.decodePng(File(sourcePath).readAsBytesSync());
  if (source == null) {
    stderr.writeln('Failed to decode $sourcePath');
    exit(1);
  }
  stdout.writeln('source ${source.width}x${source.height}');

  final background = img.decodePng(File(backgroundPath).readAsBytesSync());
  if (background == null) {
    stderr.writeln('Failed to decode $backgroundPath');
    exit(1);
  }

  // Full-bleed gradient: the background layer is scaled up and centre-cropped so
  // its rounded corners fall outside the canvas. The artwork is then composited
  // over it, producing an opaque square for the adaptive foreground whose
  // corners continue the gradient instead of showing a hard edge.
  final bleed = _bleedBackground(background, source.width, source.height);
  final flat = img.compositeImage(bleed, source);

  final bg = _sampleBackground(source);
  stdout.writeln('background colour: #${bg.toRadixString(16).padLeft(6, '0')}');

  for (final entry in legacySizes.entries) {
    final dir = Directory('$resDir/mipmap-${entry.key}')..createSync(recursive: true);
    final square = img.copyResize(
      source,
      width: entry.value,
      height: entry.value,
      interpolation: img.Interpolation.cubic,
    );
    final bytes = img.encodePng(square);
    File('${dir.path}/ic_launcher.png').writeAsBytesSync(bytes);
    File('${dir.path}/ic_launcher_round.png').writeAsBytesSync(bytes);
  }

  for (final entry in adaptiveSizes.entries) {
    final size = entry.value;
    final dir = Directory('$resDir/drawable-${entry.key}')..createSync(recursive: true);

    final fg = img.copyResize(
      _cleanEdges(flat, bleed),
      width: size,
      height: size,
      interpolation: img.Interpolation.cubic,
    );
    File('${dir.path}/ic_launcher_foreground.png').writeAsBytesSync(img.encodePng(fg));

    final solid = img.Image(width: size, height: size, numChannels: 4);
    img.fill(solid, color: _asColor(bg));
    File('${dir.path}/ic_launcher_background.png').writeAsBytesSync(img.encodePng(solid));
  }

  final anydpi = Directory('$resDir/mipmap-anydpi-v26')..createSync(recursive: true);
  const xml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
''';
  File('${anydpi.path}/ic_launcher.xml').writeAsStringSync(xml);
  File('${anydpi.path}/ic_launcher_round.xml').writeAsStringSync(xml);

  final preview = img.copyResize(source, width: 512, height: 512,
      interpolation: img.Interpolation.average);
  File('$assetOutDir/app_icon.png').writeAsBytesSync(img.encodePng(preview));

  stdout.writeln('done: legacy + adaptive icons written to $resDir');
}

/// Blends the outer band of the artwork into the pure background gradient, so the
/// original icon's edge highlight cannot show up as a ring once the launcher mask
/// crops the icon.
img.Image _cleanEdges(img.Image art, img.Image background) {
  const solidUntil = 0.12;   // fully background
  const blendUntil = 0.20;   // blend back to artwork
  final out = img.Image(width: art.width, height: art.height, numChannels: 4);
  final shortest = math.min(art.width, art.height);
  for (var y = 0; y < art.height; y++) {
    for (var x = 0; x < art.width; x++) {
      final edge = math.min(
        math.min(x, y),
        math.min(art.width - 1 - x, art.height - 1 - y),
      );
      final d = edge / shortest;
      if (d >= blendUntil) {
        out.setPixelRgba(x, y, art.getPixel(x, y).r, art.getPixel(x, y).g,
            art.getPixel(x, y).b, 255);
        continue;
      }
      final bgp = background.getPixel(x, y);
      if (d <= solidUntil) {
        out.setPixelRgba(x, y, bgp.r, bgp.g, bgp.b, 255);
      } else {
        final k = (d - solidUntil) / (blendUntil - solidUntil);
        final a = art.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (bgp.r + (a.r - bgp.r) * k).round(),
          (bgp.g + (a.g - bgp.g) * k).round(),
          (bgp.b + (a.b - bgp.b) * k).round(),
          255,
        );
      }
    }
  }
  return out;
}

/// Crops to the centre at [factor] > 1, so the artwork's own edge highlight falls
/// outside the launcher mask instead of showing as a ring.
img.Image _zoom(img.Image src, double factor) {
  final w = (src.width / factor).round();
  final h = (src.height / factor).round();
  return img.copyCrop(
    src,
    x: ((src.width - w) / 2).round(),
    y: ((src.height - h) / 2).round(),
    width: w,
    height: h,
  );
}

/// Scales the background layer so its rounded corners are cropped away.
img.Image _bleedBackground(img.Image background, int width, int height) {
  const overscan = 1.22;
  final scaled = img.copyResize(
    background,
    width: (width * overscan).round(),
    height: (height * overscan).round(),
    interpolation: img.Interpolation.cubic,
  );
  final x = ((scaled.width - width) / 2).round();
  final y = ((scaled.height - height) / 2).round();
  return img.copyCrop(scaled, x: x, y: y, width: width, height: height);
}

/// Representative background colour: the average of the artwork near the top and
/// bottom edges, where the gradient is sampled without any foreground content.
int _sampleBackground(img.Image src) {
  final points = <(int, int)>[
    (src.width ~/ 2, (src.height * 0.06).round()),
    (src.width ~/ 2, (src.height * 0.94).round()),
    ((src.width * 0.08).round(), src.height ~/ 2),
    ((src.width * 0.92).round(), src.height ~/ 2),
  ];
  var r = 0, g = 0, b = 0;
  for (final p in points) {
    final px = src.getPixel(p.$1, p.$2);
    r += px.r.toInt();
    g += px.g.toInt();
    b += px.b.toInt();
  }
  final n = points.length;
  return ((r ~/ n) << 16) | ((g ~/ n) << 8) | (b ~/ n);
}

img.Color _asColor(int rgb) => img.ColorRgba8(
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
      255,
    );

/// Kept for ad-hoc inspection: prints the non-transparent bounds of an image.
void debugBounds(img.Image art) {
  var x0 = art.width, y0 = art.height, x1 = 0, y1 = 0;
  for (var y = 0; y < art.height; y++) {
    for (var x = 0; x < art.width; x++) {
      if (art.getPixel(x, y).a > 8) {
        x0 = math.min(x0, x);
        y0 = math.min(y0, y);
        x1 = math.max(x1, x);
        y1 = math.max(y1, y);
      }
    }
  }
  stdout.writeln('bounds: $x0,$y0 - $x1,$y1');
}
