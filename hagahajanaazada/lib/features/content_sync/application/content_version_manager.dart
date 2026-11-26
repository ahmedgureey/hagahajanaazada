import 'package:flutter/foundation.dart';

import '../data/local_data_source.dart';
import '../domain/content_integrity_validator.dart';
import 'baseline_package.dart';

/// Owns which content version is active.
///
/// * First launch: imports and verifies the bundled baseline.
/// * App update with a newer baseline: installs it (keeps progress).
/// * Interrupted install: discards the staged leftovers.
/// * Rollback: re-activates the previous version.
///
/// Notifies listeners when the active version changes, so repositories
/// reload; screens already open keep the content they loaded.
class ContentVersionManager extends ChangeNotifier {
  ContentVersionManager({required this.local, required this.baseline});

  final LocalDataSource local;
  final BaselinePackage baseline;

  InstalledVersion? _active;
  InstalledVersion? get active => _active;

  /// Runs at startup before the Home screen. Never needs the network.
  Future<void> initialize() async {
    await local.discardStaged();
    final active = await local.activeVersion();
    final bundledVersion = await baseline.version();
    if (active == null || active.version < bundledVersion) {
      await installBaseline();
    }
    _active = await local.activeVersion();
  }

  /// Verifies and installs the bundled package. Throws [IntegrityException]
  /// if the bundled files are corrupted.
  Future<void> installBaseline() async {
    final loaded = await baseline.load();
    // The baseline is part of the signed app binary; its approval state is
    // checked by the release gate (tests/CI), not on device, so draft
    // baselines still work in development builds.
    const ContentIntegrityValidator(requireApproved: false).validatePackage(loaded.package);
    await local.installAndActivate(
      loaded.package,
      source: 'bundled',
      checksum: loaded.checksum,
      mediaPaths: loaded.mediaPaths,
    );
    await refresh();
  }

  Future<void> refresh() async {
    final previous = _active?.version;
    _active = await local.activeVersion();
    if (_active?.version != previous) notifyListeners();
  }

  /// Re-activates the previous version. Returns false if there is none.
  Future<bool> rollback() async {
    final ok = await local.rollback();
    if (ok) await refresh();
    return ok;
  }
}
