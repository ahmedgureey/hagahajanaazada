import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../config/backend_config.dart';
import '../data/local_data_source.dart';
import '../data/remote_data_source.dart';
import '../domain/content_integrity_validator.dart';
import '../domain/content_package.dart';
import 'baseline_package.dart';
import 'content_version_manager.dart';
import 'media_download_service.dart';
import 'network_service.dart';

enum SyncPhase {
  /// No backend configured in this build: bundled content only.
  notConfigured,
  idle,
  checking,
  upToDate,
  updateAvailable,
  downloading,
  installing,
  success,
  failed,
  offline,
}

enum SyncFailure { server, invalidPackage, storage }

@immutable
class SyncState {
  const SyncState(this.phase, {this.progress, this.remoteVersion, this.failure});
  final SyncPhase phase;

  /// 0..1 while downloading.
  final double? progress;
  final int? remoteVersion;
  final SyncFailure? failure;

  bool get busy =>
      phase == SyncPhase.checking ||
      phase == SyncPhase.downloading ||
      phase == SyncPhase.installing;
}

/// Version-based content synchronisation.
///
/// 1. ask the backend (not just the network) whether it is reachable
/// 2. read the latest published release and compare with the active version
/// 3. download the package and missing media (verified, content-addressed)
/// 4. verify checksum, Ed25519 signature, schema, approval and completeness
/// 5. install and activate in ONE database transaction; the old version is
///    kept as `previous` for rollback
/// 6. log the result; only then delete files no version needs
///
/// Any failure leaves the current content untouched. Screens that are open
/// keep what they loaded; the new version is used the next time a guide opens.
class ContentSyncService extends ChangeNotifier {
  ContentSyncService({
    required this.config,
    required this.local,
    required this.remote,
    required this.versions,
    required this.media,
    required this.baseline,
    required this.validator,
    NetworkService? network,
    this.appVersion = '1.0.0',
    Future<void> Function(Duration)? sleep,
  }) : network = network ?? NetworkService(remote),
       _sleep = sleep ?? Future<void>.delayed;

  final BackendConfig config;
  final LocalDataSource local;
  final RemoteDataSource remote;
  final ContentVersionManager versions;
  final MediaDownloadService media;
  final BaselinePackage baseline;
  final ContentIntegrityValidator validator;
  final NetworkService network;
  final String appVersion;
  final Future<void> Function(Duration) _sleep;

  SyncState _state = const SyncState(SyncPhase.idle);
  SyncState get state => _state;

  RemoteRelease? _pending;

  void _set(SyncState s) {
    _state = s;
    notifyListeners();
  }

  /// Retries transient failures with exponential backoff.
  Future<T> _retry<T>(Future<T> Function() op) async {
    var delay = config.initialBackoff;
    for (var attempt = 1; ; attempt++) {
      try {
        return await op();
      } on RemoteException catch (e) {
        if (!e.retryable || attempt >= config.maxAttempts) rethrow;
        await _sleep(delay);
        delay *= 2;
      }
    }
  }

  /// Which release (if any) should be installed. Handles rollback: when
  /// the active version was withdrawn, the newest still-published one wins
  /// even if its number is lower.
  RemoteRelease? _target(List<RemoteRelease> releases, int active) {
    final published =
        releases
            .where((r) => !r.withdrawn && _compareVersions(r.minAppVersion, appVersion) <= 0)
            .toList()
          ..sort((a, b) => b.version.compareTo(a.version));
    final activeWithdrawn = releases.any((r) => r.withdrawn && r.version == active);
    if (published.isEmpty) return null;
    final latest = published.first;
    if (latest.version > active) return latest;
    if (activeWithdrawn && latest.version != active) return latest;
    return null;
  }

  /// Checks for an update without downloading it.
  Future<SyncState> checkForUpdates() async {
    if (_state.busy) return _state;
    final started = DateTime.now();
    _set(const SyncState(SyncPhase.checking));
    try {
      if (!await network.backendReachable()) {
        await local.logSync(startedAt: started, outcome: 'offline');
        _set(const SyncState(SyncPhase.offline));
        return _state;
      }
      final active = versions.active?.version ?? 0;
      final releases = await _retry(remote.releases);
      _pending = _target(releases, active);
      if (_pending == null) {
        await local.logSync(startedAt: started, outcome: 'up_to_date');
        _set(const SyncState(SyncPhase.upToDate));
      } else {
        _set(SyncState(SyncPhase.updateAvailable, remoteVersion: _pending!.version));
      }
    } on RemoteException catch (e) {
      await local.logSync(startedAt: started, outcome: 'failed', message: e.message);
      _set(const SyncState(SyncPhase.failed, failure: SyncFailure.server));
    }
    return _state;
  }

  /// Checks and, if an update exists, downloads and installs it.
  Future<SyncState> syncNow() async {
    final checked = await checkForUpdates();
    if (checked.phase != SyncPhase.updateAvailable) return checked;
    return installPending();
  }

  /// Downloads, verifies and activates the release found by the last check.
  Future<SyncState> installPending() async {
    final release = _pending;
    if (release == null || _state.busy) return _state;
    final started = DateTime.now();
    _set(SyncState(SyncPhase.downloading, progress: 0, remoteVersion: release.version));
    try {
      final bytes = await _retry(
        () => remote.download(
          release.packagePath,
          onProgress: (p) => _set(
            SyncState(SyncPhase.downloading, progress: p * 0.5, remoteVersion: release.version),
          ),
        ),
      );
      await validator.verifyRelease(
        bytes: bytes,
        version: release.version,
        checksum: release.checksum,
        signature: release.signature,
      );
      final ContentPackage package;
      try {
        package = ContentPackage.parseRelease(_utf8(bytes));
      } on FormatException catch (e) {
        throw IntegrityException([IntegrityIssue('schema', e.message)]);
      }
      validator.validatePackage(package, expectedVersion: release.version);

      final paths = await _retry(
        () async => media.ensureAll(
          package.media,
          bundled: await baseline.bundledMediaIndex(),
          onProgress: (p) => _set(
            SyncState(
              SyncPhase.downloading,
              progress: 0.5 + p * 0.5,
              remoteVersion: release.version,
            ),
          ),
        ),
      );

      _set(SyncState(SyncPhase.installing, remoteVersion: release.version));
      await local.installAndActivate(
        package,
        source: 'remote',
        checksum: release.checksum,
        signature: release.signature,
        mediaPaths: paths,
      );
      await versions.refresh();
      await local.logSync(startedAt: started, outcome: 'success', remoteVersion: release.version);
      _pending = null;
      // Only now: remove files neither the active nor the previous version uses.
      try {
        await media.cleanup(await local.mediaPathsInUse());
      } on FileSystemException catch (e) {
        debugPrint('Media cleanup skipped: $e');
      }
      _set(SyncState(SyncPhase.success, remoteVersion: release.version));
    } on IntegrityException catch (e) {
      await local.logSync(
        startedAt: started,
        outcome: 'failed',
        remoteVersion: release.version,
        message: e.toString(),
      );
      _set(
        SyncState(
          SyncPhase.failed,
          failure: SyncFailure.invalidPackage,
          remoteVersion: release.version,
        ),
      );
    } on RemoteException catch (e) {
      await local.logSync(
        startedAt: started,
        outcome: 'failed',
        remoteVersion: release.version,
        message: e.message,
      );
      _set(
        SyncState(SyncPhase.failed, failure: SyncFailure.server, remoteVersion: release.version),
      );
    } on FileSystemException catch (e) {
      await local.logSync(
        startedAt: started,
        outcome: 'failed',
        remoteVersion: release.version,
        message: 'storage: ${e.message}',
      );
      _set(
        SyncState(SyncPhase.failed, failure: SyncFailure.storage, remoteVersion: release.version),
      );
    }
    return _state;
  }

  static String _utf8(Uint8List bytes) => const Utf8Decoder().convert(bytes);

  /// Compares dotted versions ("1.2.0" vs "1.10.0").
  static int _compareVersions(String a, String b) {
    final pa = a.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    final pb = b.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final x = i < pa.length ? pa[i] : 0, y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}
