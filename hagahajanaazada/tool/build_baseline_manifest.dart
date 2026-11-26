// Regenerates assets/content/baseline_manifest.json from the bundled content
// files and the illustrations they reference.
//
//   dart run tool/build_baseline_manifest.dart [--version N]
//
// Run after any change to assets/content/*.json or the illustrations. The
// test `baseline_manifest_test.dart` fails if the manifest is out of date.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const documents = {
  'content': 'assets/content/content.json',
  'washing': 'assets/content/washing.json',
  'shrouding': 'assets/content/shrouding.json',
  'prayer': 'assets/content/prayer.json',
};
const manifestPath = 'assets/content/baseline_manifest.json';

String sha(List<int> bytes) => sha256.convert(bytes).toString();

void main(List<String> args) {
  final existing = File(manifestPath).existsSync()
      ? jsonDecode(File(manifestPath).readAsStringSync()) as Map<String, dynamic>
      : <String, dynamic>{};
  final vIndex = args.indexOf('--version');
  final version = vIndex >= 0 ? int.parse(args[vIndex + 1]) : (existing['version'] as int? ?? 1);

  final files = <String, Object>{};
  final illustrations = <String>{};
  for (final MapEntry(key: name, value: path) in documents.entries) {
    final bytes = File(path).readAsBytesSync();
    files[name] = {'path': path, 'sha256': sha(bytes)};
    final doc = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    for (final item in [...(doc['items'] as List), ...(doc['equipment'] as List? ?? const [])]) {
      final ill = (item as Map)['illustration'];
      if (ill is String) illustrations.add(ill);
    }
  }
  final media = [
    for (final path in illustrations.toList()..sort())
      () {
        final bytes = File(path).readAsBytesSync();
        return {'id': path, 'path': path, 'sha256': sha(bytes), 'size': bytes.length};
      }(),
  ];
  final hashes = [
    for (final f in files.values) (f as Map)['sha256'],
    for (final m in media) m['sha256'],
  ].join('\n');

  final manifest = {
    'format': 'hagaha-baseline',
    'version': version,
    'checksum': sha(utf8.encode(hashes)),
    'files': files,
    'media': media,
  };
  File(manifestPath).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(manifest)}\n');
  stdout.writeln('Wrote $manifestPath (version $version, ${media.length} media).');
}
