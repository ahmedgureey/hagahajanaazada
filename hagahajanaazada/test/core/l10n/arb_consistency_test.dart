import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards against missing or broken UI translations before they ship.
void main() {
  final dir = Directory('lib/core/l10n/arb');
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.arb')).toList();
  Map<String, dynamic> read(File f) => jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;

  final template = read(File('lib/core/l10n/arb/app_en.arb'));
  Set<String> messageKeys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  // Top-level placeholder names, e.g. {count} or {count, plural, …}.
  Set<String> placeholders(String message) =>
      RegExp(r'\{(\w+)[,}]').allMatches(message).map((m) => m.group(1)!).toSet();

  test('there are ARB files for so, ar and en', () {
    final codes = files.map((f) => RegExp(r'app_(\w+)\.arb').firstMatch(f.path)!.group(1)).toSet();
    expect(codes, containsAll(<String>['so', 'ar', 'en']));
  });

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    group(name, () {
      final arb = read(file);

      test('@@locale matches the file name', () {
        expect(name, 'app_${arb['@@locale']}.arb');
      });

      test('has exactly the template keys (nothing missing, nothing extra)', () {
        final keys = messageKeys(arb);
        expect(messageKeys(template).difference(keys), isEmpty, reason: 'missing keys');
        expect(keys.difference(messageKeys(template)), isEmpty, reason: 'unknown keys');
      });

      test('no empty translations', () {
        for (final key in messageKeys(arb)) {
          expect((arb[key] as String).trim(), isNotEmpty, reason: key);
        }
      });

      test('placeholders match the template', () {
        for (final key in messageKeys(template)) {
          expect(
            placeholders(arb[key] as String),
            placeholders(template[key] as String),
            reason: key,
          );
        }
      });

      test('contains no Qur\'anic text (sacred text belongs in assets/content)', () {
        for (final key in messageKeys(arb)) {
          expect((arb[key] as String).contains('﴿'), isFalse, reason: key);
        }
      });
    });
  }
}
