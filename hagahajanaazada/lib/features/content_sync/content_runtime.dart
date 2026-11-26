import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/database/app_database.dart';
import '../content/domain/content_localizer.dart';
import '../guide_module/data/guide_progress_store.dart';
import '../guide_module/domain/guide_module_content.dart';
import 'application/baseline_package.dart';
import 'application/content_sync_service.dart';
import 'application/content_version_manager.dart';
import 'application/media_download_service.dart';
import 'config/backend_config.dart';
import 'data/content_repositories.dart';
import 'data/drift_guide_store.dart';
import 'data/local_data_source.dart';
import 'data/remote_data_source.dart';
import 'domain/content_integrity_validator.dart';

/// Everything the offline-first content layer needs, wired together.
class ContentRuntime {
  ContentRuntime._({
    required this.db,
    required this.local,
    required this.versions,
    required this.guideStore,
    required this.supplications,
    required this.guides,
    this.sync,
  });

  final AppDatabase db;
  final LocalDataSource local;
  final ContentVersionManager versions;
  final DriftGuideStore guideStore;
  final SupplicationRepository supplications;
  final Map<GuideModuleKind, GuideRepository> guides;

  /// Null when the build has no backend configured.
  final ContentSyncService? sync;

  /// Opens the database, installs/verifies the bundled baseline if needed
  /// and migrates saved progress. Works without any network access.
  static Future<ContentRuntime> open({
    QueryExecutor? executor,
    BaselinePackage? baseline,
    GuideProgressStore? legacyStore,
    BackendConfig? config,
    RemoteDataSource? remote,
    Directory? mediaDirectory,
    ContentVisibilityPolicy policy = ContentVisibilityPolicy.fromEnvironment,
  }) async {
    final db = AppDatabase(executor ?? driftDatabase(name: 'hagaha_janaasada'));
    final local = LocalDataSource(db);
    final base = baseline ?? BaselinePackage();
    final versions = ContentVersionManager(local: local, baseline: base);
    await versions.initialize();

    final guideStore = DriftGuideStore(db);
    if (legacyStore != null) await guideStore.migrateFrom(legacyStore);

    ContentSyncService? sync;
    final backend = config ?? BackendConfig.fromEnvironment;
    if (backend != null) {
      final remoteSource = remote ?? SupabaseRemoteDataSource(backend);
      final dir =
          mediaDirectory ??
          Directory(
            '${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}media',
          );
      sync = ContentSyncService(
        config: backend,
        local: local,
        remote: remoteSource,
        versions: versions,
        baseline: base,
        media: MediaDownloadService(directory: dir, remote: remoteSource),
        validator: ContentIntegrityValidator(
          requireApproved: !policy.allowDrafts,
          signingPublicKey: backend.signingPublicKey,
        ),
      );
    }

    return ContentRuntime._(
      db: db,
      local: local,
      versions: versions,
      guideStore: guideStore,
      sync: sync,
      supplications: SupplicationRepository(local: local, versions: versions),
      guides: {
        for (final kind in GuideModuleKind.values)
          kind: GuideRepository(kind, local: local, versions: versions),
      },
    );
  }

  /// Checks for updates in the background, after the UI is up. Failures are
  /// logged and ignored — the app keeps working with local content.
  void startBackgroundSync({Duration delay = const Duration(seconds: 3)}) {
    final s = sync;
    if (s == null) return;
    Timer(delay, () {
      unawaited(
        s.syncNow().catchError((Object e) {
          debugPrint('Background sync failed: $e');
          return s.state;
        }),
      );
    });
  }
}
