import 'dart:io';

import '../data/remote_data_source.dart';
import '../domain/content_integrity_validator.dart';
import '../domain/content_package.dart';

/// Downloads release media into the app's storage directory.
///
/// Files are content-addressed (`<sha256>.<ext>`), so they are immutable:
/// a new version never overwrites a file the current version uses, and a
/// file with the same checksum is reused instead of downloaded again.
/// Each file is written to `.part`, verified, then renamed.
class MediaDownloadService {
  MediaDownloadService({required this.directory, required this.remote});

  final Directory directory;
  final RemoteDataSource remote;

  String pathFor(PackageMedia media) =>
      '${directory.path}${Platform.pathSeparator}${media.sha256}.${media.extension}';

  /// Returns media id → local path for every item in [media]. Uses
  /// [bundled] (sha256 → asset path) when the app already ships the file.
  /// Throws [IntegrityException] or [RemoteException]; partial files are removed.
  Future<Map<String, String>> ensureAll(
    List<PackageMedia> media, {
    required Map<String, String> bundled,
    void Function(double)? onProgress,
  }) async {
    await directory.create(recursive: true);
    final result = <String, String>{};
    final needed = <PackageMedia>[];
    for (final m in media) {
      final asset = bundled[m.sha256];
      if (asset != null) {
        result[m.id] = asset;
      } else if (await _isValid(File(pathFor(m)), m)) {
        result[m.id] = pathFor(m);
      } else {
        needed.add(m);
      }
    }
    var done = 0;
    for (final m in needed) {
      result[m.id] = await _download(m);
      onProgress?.call(++done / needed.length);
    }
    return result;
  }

  Future<bool> _isValid(File file, PackageMedia m) async {
    if (!await file.exists()) return false;
    final bytes = await file.readAsBytes();
    return bytes.length == m.size && ContentIntegrityValidator.sha256Hex(bytes) == m.sha256;
  }

  Future<String> _download(PackageMedia m) async {
    final bytes = await remote.download(m.path);
    if (bytes.length != m.size || ContentIntegrityValidator.sha256Hex(bytes) != m.sha256) {
      throw IntegrityException([IntegrityIssue('media', '${m.id}: checksum mismatch')]);
    }
    final target = File(pathFor(m));
    final part = File('${target.path}.part');
    try {
      await part.writeAsBytes(bytes, flush: true);
      await part.rename(target.path);
    } on FileSystemException {
      if (await part.exists()) await part.delete();
      rethrow; // e.g. low storage — reported as a failed update
    }
    return target.path;
  }

  /// Deletes downloaded files not used by the active or previous version,
  /// and leftover `.part` files. Call only after a successful update.
  Future<int> cleanup(Set<String> inUse) async {
    if (!await directory.exists()) return 0;
    var removed = 0;
    await for (final entity in directory.list()) {
      if (entity is File && !inUse.contains(entity.path)) {
        await entity.delete();
        removed++;
      }
    }
    return removed;
  }
}
