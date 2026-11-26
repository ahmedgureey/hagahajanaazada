import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/database/app_database.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content_sync/application/content_sync_service.dart';
import 'package:hagahajanaazada/features/content_sync/data/remote_data_source.dart';
import 'package:hagahajanaazada/features/content_sync/domain/content_integrity_validator.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

import 'sync_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestBackend b;
  tearDown(() async => b.dispose());

  ContentSyncService sync() => b.runtime.sync!;
  int? active() => b.runtime.versions.active?.version;

  group('first launch (no internet)', () {
    test('imports and verifies the bundled baseline, then serves it from SQLite', () async {
      b = await TestBackend.open(remote: FakeRemote()..reachable = false);
      expect(active(), 1);
      expect(b.runtime.versions.active!.source, 'bundled');

      // Same content as the bundled JSON, Arabic byte-for-byte.
      final fromAssets = await AssetContentRepository().load();
      final fromDb = await b.runtime.supplications.load();
      expect(fromDb.items.map((i) => i.id), fromAssets.items.map((i) => i.id));
      for (final a in fromAssets.items) {
        final d = fromDb.byId(a.id)!;
        expect(d.arabicOriginal, a.arabicOriginal, reason: a.id);
        for (final l in AppLanguage.values) {
          expect(d.title.of(l), a.title.of(l));
          expect(d.translation.of(l), a.translation.of(l));
          expect(d.explanation.of(l), a.explanation.of(l));
        }
        expect(d.references.length, a.references.length);
      }
      for (final kind in GuideModuleKind.values) {
        final x = await AssetGuideModuleRepository(kind).load();
        final y = await b.runtime.guides[kind]!.load();
        expect(y.items.map((i) => i.id), x.items.map((i) => i.id));
        expect(y.equipment.map((e) => e.id), x.equipment.map((e) => e.id));
        expect(y.items.map((i) => i.illustrationAsset), x.items.map((i) => i.illustrationAsset));
        for (final g in DeceasedGender.values) {
          expect(y.stepsFor(g).map((i) => i.id), x.stepsFor(g).map((i) => i.id));
        }
      }
    });

    test('offline check leaves content untouched and says so', () async {
      b = await TestBackend.open(remote: FakeRemote()..reachable = false);
      final s = await sync().checkForUpdates();
      expect(s.phase, SyncPhase.offline);
      expect(active(), 1);
    });
  });

  group('synchronisation', () {
    test('installs a newer signed release and keeps the old one for rollback', () async {
      b = await TestBackend.open();
      await b.publish(TestRelease(version: 2));
      expect((await sync().checkForUpdates()).phase, SyncPhase.updateAvailable);
      final s = await sync().installPending();
      expect(s.phase, SyncPhase.success);
      expect(active(), 2);
      expect(b.runtime.versions.active!.source, 'remote');
      expect((await b.runtime.local.previousVersion())!.version, 1);
      expect(await b.runtime.local.lastSuccessfulSync(), isNotNull);
      // Unchanged illustrations were reused from the app bundle.
      expect(b.remote.downloads, 1);
    });

    test('up to date when the server has nothing newer', () async {
      b = await TestBackend.open();
      await b.publish(TestRelease(version: 1));
      expect((await sync().syncNow()).phase, SyncPhase.upToDate);
    });

    test('progress and checklists survive an update (stable IDs)', () async {
      b = await TestBackend.open();
      final store = b.runtime.guideStore;
      const p = GuideProgress(stepIndex: 3, stepId: 'ws_wudu');
      await store.writeProgress(GuideModuleKind.washing, DeceasedGender.male, p);
      await store.writeChecklist(GuideModuleKind.washing, DeceasedGender.male, {'wq_water'});
      await b.publish(TestRelease(version: 2));
      await sync().syncNow();
      expect(active(), 2);
      expect(await store.readProgress(GuideModuleKind.washing, DeceasedGender.male), p);
      expect(await store.readChecklist(GuideModuleKind.washing, DeceasedGender.male), {'wq_water'});
    });

    test('an interrupted download is retried with backoff', () async {
      b = await TestBackend.open();
      final r = TestRelease(version: 2);
      await b.publish(r);
      b.remote.failures[r.path] = 2;
      expect((await sync().syncNow()).phase, SyncPhase.success);
      expect(b.remote.downloads, 3);
    });

    test('a download that keeps failing keeps the current content', () async {
      b = await TestBackend.open();
      final r = TestRelease(version: 2);
      await b.publish(r);
      b.remote.failures[r.path] = 99;
      final s = await sync().syncNow();
      expect(s.phase, SyncPhase.failed);
      expect(s.failure, SyncFailure.server);
      expect(active(), 1);
      expect((await b.runtime.supplications.load()).items, isNotEmpty);
    });

    test('a tampered package (checksum mismatch) is rejected', () async {
      b = await TestBackend.open();
      final r = TestRelease(version: 2);
      await b.publish(r);
      b.remote.files[r.path] = TestRelease(
        version: 2,
        edit: (d, m) {
          ((d['content'] as Map)['items'] as List).removeLast();
        },
      ).bytes;
      final s = await sync().syncNow();
      expect(s.failure, SyncFailure.invalidPackage);
      expect(active(), 1);
    });

    test('a package signed with another key is rejected', () async {
      b = await TestBackend.open();
      final r = TestRelease(version: 2);
      b.remote.files[r.path] = r.bytes;
      b.remote.list = [
        await r.release(signature: await sign(2, r.checksum, seed: List.filled(32, 9))),
      ];
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);
    });

    test('a build without a signing key never installs remote content', () async {
      b = await TestBackend.open(noKey: true);
      await b.publish(TestRelease(version: 2));
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);
    });

    test('invalid package structure is rejected', () async {
      b = await TestBackend.open();
      final r = TestRelease(version: 2, edit: (d, m) => d.remove('prayer'));
      await b.publish(r);
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);
    });

    test('missing translations are rejected', () async {
      b = await TestBackend.open();
      await b.publish(
        TestRelease(
          version: 2,
          edit: (d, m) {
            final item = ((d['washing'] as Map)['items'] as List).first as Map;
            (item['title'] as Map).remove('so');
          },
        ),
      );
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);
    });

    test('release builds refuse unapproved content', () async {
      b = await TestBackend.open(requireApproved: true);
      await b.publish(TestRelease(version: 2)); // still draft
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);

      await b.publish(TestRelease(version: 3, approve: true));
      expect((await sync().syncNow()).phase, SyncPhase.success);
      expect(active(), 3);
    });

    test('a corrupted illustration is rejected and leaves no partial file', () async {
      b = await TestBackend.open();
      final newSvg = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"/>');
      final r = TestRelease(
        version: 2,
        edit: (d, m) {
          m.add({
            'id': 'washing/new',
            'path': 'media/washing/new/v1.svg',
            'sha256': '${'0' * 63}1',
            'size': newSvg.length,
          });
          (((d['washing'] as Map)['items'] as List).first as Map)['illustration'] = 'washing/new';
        },
      );
      await b.publish(r);
      b.remote.files['media/washing/new/v1.svg'] = Uint8List.fromList(newSvg);
      expect((await sync().syncNow()).failure, SyncFailure.invalidPackage);
      expect(active(), 1);
      expect(b.mediaDir.listSync(), isEmpty);
    });

    test('new illustrations are downloaded, verified and used from local storage', () async {
      b = await TestBackend.open();
      final newSvg = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"><rect/></svg>');
      final sha = sha256Hex(newSvg);
      await b.publish(
        TestRelease(
          version: 2,
          edit: (d, m) {
            m.add({
              'id': 'washing/new',
              'path': 'media/washing/new/v1.svg',
              'sha256': sha,
              'size': newSvg.length,
            });
            (((d['washing'] as Map)['items'] as List).firstWhere(
              (i) => (i as Map)['id'] == 'ws_wudu',
            ) as Map)['illustration'] = 'washing/new';
          },
        ),
      );
      b.remote.files['media/washing/new/v1.svg'] = Uint8List.fromList(newSvg);
      expect((await sync().syncNow()).phase, SyncPhase.success);
      final module = await b.runtime.guides[GuideModuleKind.washing]!.load();
      final path = module.items.firstWhere((i) => i.id == 'ws_wudu').illustrationAsset!;
      expect(path, startsWith(b.mediaDir.path));
      expect(File(path).readAsBytesSync(), newSvg);
    });

    test('low storage: a write failure keeps the current content', () async {
      final notADir = File('${(await Directory.systemTemp.createTemp()).path}/file');
      await notADir.writeAsString('x');
      b = await TestBackend.open(mediaDir: Directory(notADir.path));
      final newSvg = utf8.encode('<svg xmlns="http://www.w3.org/2000/svg"><circle/></svg>');
      await b.publish(
        TestRelease(
          version: 2,
          edit: (d, m) {
            m.add({
              'id': 'washing/new',
              'path': 'media/washing/new/v1.svg',
              'sha256': sha256Hex(newSvg),
              'size': newSvg.length,
            });
            (((d['washing'] as Map)['items'] as List).first as Map)['illustration'] = 'washing/new';
          },
        ),
      );
      b.remote.files['media/washing/new/v1.svg'] = Uint8List.fromList(newSvg);
      final s = await sync().syncNow();
      expect(s.phase, SyncPhase.failed);
      expect(s.failure, SyncFailure.storage);
      expect(active(), 1);
    });
  });

  group('rollback and recovery', () {
    test('a withdrawn release is replaced by the newest published one', () async {
      b = await TestBackend.open();
      await b.publish(TestRelease(version: 2));
      await b.publish(TestRelease(version: 3));
      await sync().syncNow();
      expect(active(), 3);

      // Admin withdraws v3 → apps go back to v2.
      b.remote.list = [
        for (final r in b.remote.list)
          r.version == 3
              ? RemoteRelease(
                  version: 3,
                  packagePath: r.packagePath,
                  checksum: r.checksum,
                  signature: r.signature,
                  minAppVersion: r.minAppVersion,
                  withdrawn: true,
                )
              : r,
      ];
      expect((await sync().syncNow()).phase, SyncPhase.success);
      expect(active(), 2);
    });

    test('local rollback re-activates the previous version', () async {
      b = await TestBackend.open();
      await b.publish(TestRelease(version: 2));
      await sync().syncNow();
      expect(await b.runtime.versions.rollback(), isTrue);
      expect(active(), 1);
      expect((await b.runtime.supplications.load()).items, isNotEmpty);
    });

    test('an install interrupted by app termination is discarded on next start', () async {
      final file = File('${(await Directory.systemTemp.createTemp()).path}/db.sqlite');
      b = await TestBackend.open(executor: NativeDatabase(file));
      // Simulate a crash mid-install: a staged version left behind.
      await b.runtime.db
          .into(b.runtime.db.contentVersions)
          .insert(
            ContentVersionsCompanion.insert(
              version: const Value(7),
              status: 'staged',
              source: 'remote',
              checksum: 'x',
              installedAt: DateTime.now(),
            ),
          );
      await b.runtime.db.close();

      b = await TestBackend.open(executor: NativeDatabase(file));
      expect(active(), 1);
      final staged = await (b.runtime.db.select(
        b.runtime.db.contentVersions,
      )..where((v) => v.status.equals('staged'))).get();
      expect(staged, isEmpty);
    });

    test('cleanup keeps files of the active and previous versions only', () async {
      b = await TestBackend.open();
      Future<void> release(int v, String body) async {
        final bytes = utf8.encode(body);
        await b.publish(
          TestRelease(
            version: v,
            edit: (d, m) {
              m.add({
                'id': 'washing/x',
                'path': 'media/x/v$v.svg',
                'sha256': sha256Hex(bytes),
                'size': bytes.length,
              });
              (((d['washing'] as Map)['items'] as List).first as Map)['illustration'] = 'washing/x';
            },
          ),
        );
        b.remote.files['media/x/v$v.svg'] = Uint8List.fromList(bytes);
        expect((await sync().syncNow()).phase, SyncPhase.success);
      }

      await release(2, '<svg xmlns="http://www.w3.org/2000/svg" id="a"/>');
      await release(3, '<svg xmlns="http://www.w3.org/2000/svg" id="b"/>');
      expect(b.mediaDir.listSync(), hasLength(2)); // v3 active + v2 previous
      await release(4, '<svg xmlns="http://www.w3.org/2000/svg" id="c"/>');
      expect(b.mediaDir.listSync(), hasLength(2)); // v2's file removed
    });
  });

  group('local database migration', () {
    test('progress saved by older versions moves into SQLite once', () async {
      final legacy = InMemoryGuideStore()
        ..progress[(GuideModuleKind.shrouding, DeceasedGender.female)] = const GuideProgress(
          stepIndex: 2,
          stepId: 'ss_qamis_f',
        )
        ..checklists[(GuideModuleKind.washing, DeceasedGender.male)] = {'wq_water', 'wq_soap'};
      b = await TestBackend.open();
      final store = b.runtime.guideStore;
      await store.migrateFrom(legacy);
      expect(
        await store.readProgress(GuideModuleKind.shrouding, DeceasedGender.female),
        const GuideProgress(stepIndex: 2, stepId: 'ss_qamis_f'),
      );
      expect(await store.readChecklist(GuideModuleKind.washing, DeceasedGender.male), {
        'wq_water',
        'wq_soap',
      });

      // Second run does not overwrite newer progress.
      await store.writeProgress(
        GuideModuleKind.shrouding,
        DeceasedGender.female,
        const GuideProgress(stepIndex: 4),
      );
      await store.migrateFrom(legacy);
      expect(
        (await store.readProgress(GuideModuleKind.shrouding, DeceasedGender.female))!.stepIndex,
        4,
      );
    });

    test('schema version is recorded for future migrations', () async {
      b = await TestBackend.open();
      expect(b.runtime.db.schemaVersion, 1);
      final v = await b.runtime.db.customSelect('PRAGMA user_version').getSingle();
      expect(v.data.values.first, 1);
    });
  });

  test('baseline manifest matches the bundled files (single source of truth)', () {
    final manifest = bundledManifest();
    for (final f in (manifest['files'] as Map).values) {
      final path = (f as Map)['path'] as String;
      expect(
        sha256Hex(File(path).readAsBytesSync()),
        f['sha256'],
        reason: '$path changed: run dart run tool/build_baseline_manifest.dart',
      );
    }
    for (final m in (manifest['media'] as List).cast<Map>()) {
      expect(
        sha256Hex(File(m['path'] as String).readAsBytesSync()),
        m['sha256'],
        reason: m['path'] as String,
      );
    }
    final referenced = <String>{};
    for (final n in ['washing', 'shrouding', 'prayer', 'content']) {
      final d = jsonDecode(File('assets/content/$n.json').readAsStringSync()) as Map;
      for (final i in [...(d['items'] as List), ...(d['equipment'] as List? ?? const [])]) {
        final ill = (i as Map)['illustration'];
        if (ill is String) referenced.add(ill);
      }
    }
    expect((manifest['media'] as List).map((m) => (m as Map)['id']).toSet(), referenced);
  });
}

String sha256Hex(List<int> bytes) => ContentIntegrityValidator.sha256Hex(bytes);
