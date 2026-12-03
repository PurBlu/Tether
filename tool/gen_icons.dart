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

  final art = _extractArtwork(source);
  final bbox = _bounds(art);
  stdout.writeln('artwork bounds: $bbox');

  for (final entry in adaptiveSizes.entries) {
    final size = entry.value;
    final dir = Directory('$resDir/drawable-${entry.key}')..createSync(recursive: true);

    final fg = _placeArtwork(art, bbox, size, 0.56);
    File('${dir.path}/ic_launcher_foreground.png').writeAsBytesSync(img.encodePng(fg));

    final bg = _renderGradient(source, size);
    File('${dir.path}/ic_launcher_background.png').writeAsBytesSync(img.encodePng(bg));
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

/// Extracts the phone and cursor from the composed artwork. The background is a
/// purple gradient where green is the lowest channel, while the phone is cyan-blue
/// (green above red) and the cursor is near-white; that separates the layers without
/// relying on the separately exported background file, whose gradient does not match
/// the composed export pixel for pixel.
img.Image _extractArtwork(img.Image src) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 4);
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final p = src.getPixel(x, y);
      final r = p.r.toInt(), g = p.g.toInt(), b = p.b.toInt();

      final cyan = (g - r) / 255.0;
      final white = (math.min(r, math.min(g, b)) - 150) / 105.0;
      var a = math.max(cyan * 7.0, white * 2.6).clamp(0.0, 1.0);

      // The composed export carries a light rim around its rounded square; it
      // would otherwise be captured as artwork and inflate the bounds.
      final edge = math.min(math.min(x, y), math.min(src.width - 1 - x, src.height - 1 - y));
      if (edge < src.width * 0.07) a = 0;

      if (a <= 0.02) {
        out.setPixelRgba(x, y, 0, 0, 0, 0);
      } else {
        out.setPixelRgba(x, y, r, g, b, (a * 255).round());
      }
    }
  }
  return out;
}

/// Non-transparent bounds of the artwork.
({int x0, int y0, int x1, int y1}) _bounds(img.Image art) {
  var x0 = art.width, y0 = art.height, x1 = 0, y1 = 0;
  for (var y = 0; y < art.height; y++) {
    for (var x = 0; x < art.width; x++) {
      if (art.getPixel(x, y).a > 16) {
        if (x < x0) x0 = x;
        if (y < y0) y0 = y;
        if (x > x1) x1 = x;
        if (y > y1) y1 = y;
      }
    }
  }
  if (x1 <= x0 || y1 <= y0) {
    return (x0: 0, y0: 0, x1: art.width - 1, y1: art.height - 1);
  }
  return (x0: x0, y0: y0, x1: x1, y1: y1);
}

/// Centres the artwork on a transparent canvas, scaled so its longest side occupies
/// [fraction] of the canvas. Adaptive icons only guarantee the central 72dp of the
/// 108dp canvas, so the artwork must stay well inside that safe zone.
img.Image _placeArtwork(
  img.Image art,
  ({int x0, int y0, int x1, int y1}) bbox,
  int size,
  double fraction,
) {
  final artW = bbox.x1 - bbox.x0 + 1;
  final artH = bbox.y1 - bbox.y0 + 1;
  final target = size * fraction;
  final scale = target / math.max(artW, artH);

  final cropped = img.copyCrop(art, x: bbox.x0, y: bbox.y0, width: artW, height: artH);
  final resized = img.copyResize(
    cropped,
    width: (artW * scale).round(),
    height: (artH * scale).round(),
    interpolation: img.Interpolation.cubic,
  );

  final canvas = img.Image(width: size, height: size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));
  img.compositeImage(
    canvas,
    resized,
    dstX: ((size - resized.width) / 2).round(),
    dstY: ((size - resized.height) / 2).round(),
  );
  return canvas;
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

/// Fits a linear gradient to the artwork's own background and renders it full
/// bleed. Fitting instead of cropping the supplied background file matters because
/// that file also contains the artwork and its rounded corners.
img.Image _renderGradient(img.Image src, int size) {
  const band = 0.04;
  final xs = <double>[], ys = <double>[], rs = <double>[], gs = <double>[], bs = <double>[];
  final edge = (src.width * band).round();
  for (var y = 0; y < src.height; y += 3) {
    for (var x = 0; x < src.width; x += 3) {
      final nearEdge = x < edge || y < edge || x > src.width - edge || y > src.height - edge;
      if (!nearEdge) continue;
      final p = src.getPixel(x, y);
      xs.add(x / src.width);
      ys.add(y / src.height);
      rs.add(p.r.toDouble());
      gs.add(p.g.toDouble());
      bs.add(p.b.toDouble());
    }
  }

  final cr = _fitPlane(xs, ys, rs);
  final cg = _fitPlane(xs, ys, gs);
  final cb = _fitPlane(xs, ys, bs);

  final out = img.Image(width: size, height: size, numChannels: 4);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final nx = x / size, ny = y / size;
      out.setPixelRgba(
        x,
        y,
        _clamp8(cr[0] + cr[1] * nx + cr[2] * ny),
        _clamp8(cg[0] + cg[1] * nx + cg[2] * ny),
        _clamp8(cb[0] + cb[1] * nx + cb[2] * ny),
        255,
      );
    }
  }
  return out;
}

/// Least-squares fit of v = a + b*x + c*y.
List<double> _fitPlane(List<double> xs, List<double> ys, List<double> vs) {
  var n = 0.0, sx = 0.0, sy = 0.0, sxx = 0.0, sxy = 0.0, syy = 0.0;
  var sv = 0.0, sxv = 0.0, syv = 0.0;
  for (var i = 0; i < xs.length; i++) {
    final x = xs[i], y = ys[i], v = vs[i];
    n += 1;
    sx += x;
    sy += y;
    sxx += x * x;
    sxy += x * y;
    syy += y * y;
    sv += v;
    sxv += x * v;
    syv += y * v;
  }
  return _solve3(
    [n, sx, sy, sv],
    [sx, sxx, sxy, sxv],
    [sy, sxy, syy, syv],
  );
}

/// Gaussian elimination with partial pivoting on a 3x4 augmented matrix.
List<double> _solve3(List<double> r0, List<double> r1, List<double> r2) {
  final m = [r0, r1, r2];
  for (var col = 0; col < 3; col++) {
    var pivot = col;
    for (var r = col + 1; r < 3; r++) {
      if (m[r][col].abs() > m[pivot][col].abs()) pivot = r;
    }
    final tmp = m[col];
    m[col] = m[pivot];
    m[pivot] = tmp;

    final d = m[col][col];
    if (d.abs() < 1e-9) return [0, 0, 0];
    for (var c = col; c < 4; c++) {
      m[col][c] /= d;
    }
    for (var r = 0; r < 3; r++) {
      if (r == col) continue;
      final f = m[r][col];
      for (var c = col; c < 4; c++) {
        m[r][c] -= f * m[col][c];
      }
    }
  }
  return [m[0][3], m[1][3], m[2][3]];
}

int _clamp8(double v) => v.round().clamp(0, 255);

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
