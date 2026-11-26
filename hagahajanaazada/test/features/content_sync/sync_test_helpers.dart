import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:drift/native.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/content_sync/config/backend_config.dart';
import 'package:hagahajanaazada/features/content_sync/content_runtime.dart';
import 'package:hagahajanaazada/features/content_sync/data/remote_data_source.dart';

/// Deterministic test signing key (NOT a real key).
final List<int> testSeed = List<int>.generate(32, (i) => i + 1);

Future<String> testPublicKey() async {
  final pair = await Ed25519().newKeyPairFromSeed(testSeed);
  return base64.encode((await pair.extractPublicKey()).bytes);
}

Future<String> sign(int version, String checksum, {List<int>? seed}) async {
  final pair = await Ed25519().newKeyPairFromSeed(seed ?? testSeed);
  final sig = await Ed25519().sign(
    utf8.encode('hagaha-content:v$version:$checksum'),
    keyPair: pair,
  );
  return base64.encode(sig.bytes);
}

Map<String, dynamic> _doc(String name) =>
    jsonDecode(File('assets/content/$name.json').readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> bundledManifest() =>
    jsonDecode(File('assets/content/baseline_manifest.json').readAsStringSync())
        as Map<String, dynamic>;

/// A release package built from the bundled documents, so tests start from
/// real content. [edit] may change the documents before packaging.
class TestRelease {
  TestRelease({
    required this.version,
    this.approve = false,
    void Function(Map<String, dynamic> documents, List<Map<String, dynamic>> media)? edit,
  }) {
    documents = {
      for (final n in ['content', 'washing', 'shrouding', 'prayer']) n: _doc(n),
    };
    media = [
      for (final m in (bundledManifest()['media'] as List).cast<Map<String, dynamic>>())
        Map<String, dynamic>.of(m),
    ];
    if (approve) {
      for (final d in documents.values) {
        (d as Map)['productionReady'] = d.containsKey('module') ? true : d['productionReady'];
        for (final i in [...(d['items'] as List), ...(d['equipment'] as List? ?? const [])]) {
          (i as Map)['verification'] = 'approved';
        }
      }
    }
    edit?.call(documents, media);
  }

  final int version;
  final bool approve;
  late final Map<String, dynamic> documents;
  late final List<Map<String, dynamic>> media;

  Uint8List get bytes => Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'format': 'hagaha-content-package',
        'schemaVersion': 1,
        'version': version,
        'documents': documents,
        'media': media,
      }),
    ),
  );

  String get checksum => sha256.convert(bytes).toString();
  String get path => 'packages/v$version/package.json';

  Future<RemoteRelease> release({
    bool withdrawn = false,
    String? signature,
    String? checksum,
  }) async => RemoteRelease(
    version: version,
    packagePath: path,
    checksum: checksum ?? this.checksum,
    signature: signature ?? await sign(version, this.checksum),
    minAppVersion: '1.0.0',
    withdrawn: withdrawn,
  );
}

/// In-memory backend. Every call is recorded.
class FakeRemote implements RemoteDataSource {
  bool reachable = true;
  List<RemoteRelease> list = [];
  final Map<String, Uint8List> files = {};

  /// Paths that fail with a retryable error this many times.
  final Map<String, int> failures = {};
  int downloads = 0;

  @override
  Future<bool> ping() async => reachable;

  @override
  Future<List<RemoteRelease>> releases() async {
    if (!reachable) throw RemoteException('offline');
    return list;
  }

  @override
  Future<Uint8List> download(String path, {void Function(double)? onProgress}) async {
    downloads++;
    final left = failures[path] ?? 0;
    if (left > 0) {
      failures[path] = left - 1;
      throw RemoteException('connection reset');
    }
    final f = files[path];
    if (f == null) throw RemoteException('HTTP 404', retryable: false);
    onProgress?.call(0.5);
    onProgress?.call(1);
    return f;
  }
}

class TestBackend {
  TestBackend._(this.runtime, this.remote, this.mediaDir, this.sleeps);

  final ContentRuntime runtime;
  final FakeRemote remote;
  final Directory mediaDir;
  final List<Duration> sleeps;

  static Future<TestBackend> open({
    FakeRemote? remote,
    bool requireApproved = false,
    String? publicKey,
    bool noKey = false,
    NativeDatabase? executor,
    Directory? mediaDir,
  }) async {
    final fake = remote ?? FakeRemote();
    final dir = mediaDir ?? await Directory.systemTemp.createTemp('hagaha_media_');
    final key = noKey ? null : (publicKey ?? await testPublicKey());
    final runtime = await ContentRuntime.open(
      executor: executor ?? NativeDatabase.memory(),
      config: BackendConfig(
        url: 'https://test.invalid',
        anonKey: 'anon',
        signingPublicKey: key,
        initialBackoff: const Duration(milliseconds: 1),
      ),
      remote: fake,
      mediaDirectory: dir,
      policy: ContentVisibilityPolicy(allowDrafts: !requireApproved),
    );
    final sleeps = <Duration>[];
    return TestBackend._(runtime, fake, dir, sleeps);
  }

  Future<void> publish(TestRelease r, {bool withdrawn = false}) async {
    remote.files[r.path] = r.bytes;
    remote.list = [...remote.list, await r.release(withdrawn: withdrawn)];
  }

  Future<void> dispose() async {
    await runtime.db.close();
    if (await mediaDir.exists()) await mediaDir.delete(recursive: true);
  }
}
