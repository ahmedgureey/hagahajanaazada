import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/theme/app_theme.dart';

/// The Arabic fonts must ship inside the app (offline) and the family names
/// used in code must match the ones declared in pubspec.yaml.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final assets = RegExp(
    r'^\s*- asset: (assets/fonts/\S+)',
    multiLine: true,
  ).allMatches(pubspec).map((m) => m.group(1)!).toList();

  test('font families used in code are declared in pubspec', () {
    for (final family in [AppFonts.sacred, AppFonts.arabicUi]) {
      expect(pubspec, contains('- family: $family'), reason: family);
    }
  });

  test('every declared font file exists and is a TrueType/OpenType font', () {
    expect(assets, isNotEmpty);
    for (final path in assets) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      final magic = file.openSync().readSync(4);
      final isTrueType =
          magic[0] == 0x00 && magic[1] == 0x01 && magic[2] == 0x00 && magic[3] == 0x00;
      final isOpenType = String.fromCharCodes(magic) == 'OTTO';
      expect(isTrueType || isOpenType, isTrue, reason: '$path is not a font file');
    }
  });

  test('Amiri (serif, has Latin glyphs) is never a fallback for UI text', () {
    expect(AppFonts.uiFallback, isNot(contains(AppFonts.sacred)));
    expect(AppFonts.sacredFallback.first, AppFonts.sacred);
  });

  test('licences are bundled as assets so they can be shown in the app', () {
    expect(pubspec, contains('- assets/fonts/OFL-Amiri.txt'));
    expect(pubspec, contains('- assets/fonts/OFL-IBMPlexSansArabic.txt'));
  });

  test('licence texts ship with the fonts', () {
    expect(File('assets/fonts/OFL-Amiri.txt').existsSync(), isTrue);
    expect(File('assets/fonts/OFL-IBMPlexSansArabic.txt').existsSync(), isTrue);
  });
}
