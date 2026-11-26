// Release tool for content packages (run by an authorised admin, offline).
//
//   dart run tool/release/content_release.dart keygen
//       Prints a new Ed25519 key pair. Keep the PRIVATE key in a password
//       manager / CI secret. Put the PUBLIC key in the app build:
//       --dart-define=CONTENT_SIGNING_PUBLIC_KEY=<public>
//
//   dart run tool/release/content_release.dart package <payload.json> <version> <out.json>
//       Wraps the output of `select public.build_release_payload()` (already
//       converted to the app's document format, see docs/CONTENT_MANAGEMENT.md) into a
//       package file and prints its sha-256.
//
//   CONTENT_SIGNING_PRIVATE_KEY=<base64> \
//   dart run tool/release/content_release.dart sign <package.json> <version>
//       Prints checksum + signature for register_release().
//
// The private key and the Supabase service-role key must never be committed
// or bundled in the app.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';

Future<void> main(List<String> args) async {
  if (args.isEmpty) return _usage();
  switch (args.first) {
    case 'keygen':
      final pair = await Ed25519().newKeyPair();
      final priv = await pair.extractPrivateKeyBytes();
      final pub = await pair.extractPublicKey();
      stdout
        ..writeln('PUBLIC  (app build):  ${base64.encode(pub.bytes)}')
        ..writeln('PRIVATE (keep secret): ${base64.encode(priv)}');
    case 'package' when args.length == 4:
      final docs = jsonDecode(File(args[1]).readAsStringSync());
      final pkg = {
        'format': 'hagaha-content-package',
        'schemaVersion': 1,
        'version': int.parse(args[2]),
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'documents': (docs as Map)['documents'],
        'media': docs['media'],
      };
      final bytes = utf8.encode(jsonEncode(pkg));
      File(args[3]).writeAsBytesSync(bytes);
      stdout.writeln('sha256: ${sha256.convert(bytes)}');
    case 'sign' when args.length == 3:
      final key = Platform.environment['CONTENT_SIGNING_PRIVATE_KEY'];
      if (key == null || key.isEmpty) {
        stderr.writeln('Set CONTENT_SIGNING_PRIVATE_KEY.');
        exitCode = 2;
        return;
      }
      final bytes = File(args[1]).readAsBytesSync();
      final checksum = sha256.convert(bytes).toString();
      final version = int.parse(args[2]);
      final pair = await Ed25519().newKeyPairFromSeed(base64.decode(key));
      final sig = await Ed25519().sign(
        utf8.encode('hagaha-content:v$version:$checksum'),
        keyPair: pair,
      );
      stdout
        ..writeln('checksum:  $checksum')
        ..writeln('signature: ${base64.encode(sig.bytes)}');
    default:
      _usage();
  }
}

void _usage() {
  stderr.writeln(
    'usage: content_release.dart keygen | package <payload> <version> <out> | sign <pkg> <version>',
  );
  exitCode = 64;
}
