// Generates the app icon (legacy + adaptive), the Play Store icon and the
// feature graphic from one original vector drawing.
//
//   flutter test tool/branding/generate_branding_test.dart
//
// The design is original to Hagaha Janaasada: a simple dome and crescent in
// the app's green and gold. It is not derived from any other app.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const green = Color(0xFF0E5A4B);
const greenDark = Color(0xFF0A4A3D);
const gold = Color(0xFFC9A464);
const cream = Color(0xFFF7F1E6);

/// Dome + crescent mark, drawn in a unit box scaled to [size].
void paintMark(Canvas canvas, Size size, {required Color color, required Color accent}) {
  final w = size.width, h = size.height;
  final fill = Paint()..color = color;
  final accentPaint = Paint()..color = accent;

  // Base
  final baseTop = h * 0.66;
  canvas.drawRRect(
    RRect.fromLTRBR(w * 0.22, baseTop, w * 0.78, h * 0.76, Radius.circular(w * 0.015)),
    fill,
  );
  // Drum
  canvas.drawRect(Rect.fromLTRB(w * 0.30, h * 0.56, w * 0.70, baseTop), fill);
  // Dome (onion-like arc)
  final dome = Path()
    ..moveTo(w * 0.28, h * 0.57)
    ..cubicTo(w * 0.28, h * 0.40, w * 0.42, h * 0.33, w * 0.50, h * 0.27)
    ..cubicTo(w * 0.58, h * 0.33, w * 0.72, h * 0.40, w * 0.72, h * 0.57)
    ..close();
  canvas.drawPath(dome, fill);
  // Doorway (cut-out look using the accent)
  final door = Path()
    ..moveTo(w * 0.455, h * 0.76)
    ..lineTo(w * 0.455, h * 0.66)
    ..arcToPoint(Offset(w * 0.545, h * 0.66), radius: Radius.circular(w * 0.045))
    ..lineTo(w * 0.545, h * 0.76)
    ..close();
  canvas.drawPath(door, accentPaint);
  // Spire
  canvas.drawRect(Rect.fromLTRB(w * 0.494, h * 0.20, w * 0.506, h * 0.28), accentPaint);
  // Crescent
  final c = Offset(w * 0.50, h * 0.16);
  final r = w * 0.045;
  final crescent = Path.combine(
    PathOperation.difference,
    Path()..addOval(Rect.fromCircle(center: c, radius: r)),
    Path()..addOval(Rect.fromCircle(center: c.translate(r * 0.45, -r * 0.25), radius: r * 0.85)),
  );
  canvas.drawPath(crescent, accentPaint);
}

Future<void> writePng(String path, int width, int height, void Function(Canvas, Size) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size(width.toDouble(), height.toDouble());
  paint(canvas, size);
  final image = await recorder.endRecording().toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void legacyIcon(Canvas canvas, Size s) {
  final rr = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * 0.22));
  canvas.drawRRect(
    rr,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, s.height), [green, greenDark]),
  );
  canvas.save();
  canvas.translate(s.width * 0.1, s.height * 0.08);
  paintMark(canvas, s * 0.8, color: cream, accent: gold);
  canvas.restore();
}

/// Adaptive foreground: mark inside the 66/108 safe zone, transparent bg.
void adaptiveForeground(Canvas canvas, Size s) {
  final inset = s.width * (21 / 108);
  canvas.save();
  canvas.translate(inset, inset);
  paintMark(canvas, Size.square(s.width - inset * 2), color: cream, accent: gold);
  canvas.restore();
}

void monochrome(Canvas canvas, Size s) {
  final inset = s.width * (21 / 108);
  canvas.save();
  canvas.translate(inset, inset);
  paintMark(canvas, Size.square(s.width - inset * 2), color: Colors.white, accent: Colors.white);
  canvas.restore();
}

Future<void> loadFont() async {
  final loader = FontLoader('IBMPlexSansArabic')
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'));
  await loader.load();
  final amiri = FontLoader('Amiri')..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  await amiri.load();
}

void featureGraphic(Canvas canvas, Size s) {
  canvas.drawRect(
    Offset.zero & s,
    Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(s.width, s.height), [green, greenDark]),
  );
  // Subtle geometric band
  final band = Paint()
    ..color = gold.withValues(alpha: 0.18)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  for (var i = 0; i < 12; i++) {
    final cx = s.width * 0.80, cy = s.height * 0.5;
    final a = i * math.pi / 6;
    canvas.drawCircle(Offset(cx + math.cos(a) * 60, cy + math.sin(a) * 60), 120, band);
  }
  canvas.save();
  canvas.translate(s.width * 0.80 - 130, s.height * 0.5 - 140);
  paintMark(canvas, const Size(260, 260), color: cream, accent: gold);
  canvas.restore();

  void text(String t, double size, Offset at, {String family = 'IBMPlexSansArabic', Color color = cream, FontWeight weight = FontWeight.w700}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: family, fontSize: size, color: color, fontWeight: weight)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: s.width * 0.6);
    tp.paint(canvas, at);
  }

  text('Hagaha Janaasada', 64, const Offset(64, 140));
  text('دليل الجنازة', 46, const Offset(64, 230), family: 'Amiri', color: gold, weight: FontWeight.w400);
  text("Funeral guide · Shafi'i school · Works offline", 26, const Offset(64, 320), weight: FontWeight.w400);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generate branding assets', () async {
    const res = 'android/app/src/main/res';
    const legacy = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    for (final MapEntry(key: d, value: px) in legacy.entries) {
      await writePng('$res/mipmap-$d/ic_launcher.png', px, px, legacyIcon);
      final fg = px * 108 ~/ 48;
      await writePng('$res/mipmap-$d/ic_launcher_foreground.png', fg, fg, adaptiveForeground);
      await writePng('$res/mipmap-$d/ic_launcher_monochrome.png', fg, fg, monochrome);
    }
    await writePng('store/icon-512.png', 512, 512, legacyIcon);
    await writePng('web/icons/Icon-192.png', 192, 192, legacyIcon);
    await writePng('web/icons/Icon-512.png', 512, 512, legacyIcon);
    await writePng('web/icons/Icon-maskable-192.png', 192, 192, (c, s) {
      c.drawRect(Offset.zero & s, Paint()..color = green);
      adaptiveForeground(c, s);
    });
    await writePng('web/icons/Icon-maskable-512.png', 512, 512, (c, s) {
      c.drawRect(Offset.zero & s, Paint()..color = green);
      adaptiveForeground(c, s);
    });
    await writePng('web/favicon.png', 32, 32, legacyIcon);
    await loadFont();
    await writePng('store/feature-graphic-1024x500.png', 1024, 500, featureGraphic);
  });
}
