import '../../content/data/content_repository.dart';
import '../../guide_module/data/guide_module_repository.dart';
import '../../guide_module/domain/guide_module_content.dart';
import '../application/content_version_manager.dart';
import 'local_data_source.dart';

/// Guide content (washing, shrouding, prayer) from the local database.
///
/// Quick Reference and Step-by-Step both read through this repository.
/// The result is cached per active version: after an update, the next
/// screen that opens gets the new content; open screens are not disturbed.
class GuideRepository implements GuideModuleRepository {
  GuideRepository(this.kind, {required this.local, required this.versions});

  final GuideModuleKind kind;
  final LocalDataSource local;
  final ContentVersionManager versions;

  int? _cachedVersion;
  Future<GuideModuleContent>? _cache;

  @override
  Future<GuideModuleContent> load() {
    final v = versions.active?.version;
    if (v == null) return Future.error(StateError('No content version installed'));
    if (_cache == null || _cachedVersion != v) {
      _cachedVersion = v;
      _cache = local.readModule(v, kind);
    }
    return _cache!;
  }
}

/// Supplication library and general content from the local database.
class SupplicationRepository implements ContentRepository {
  SupplicationRepository({required this.local, required this.versions});

  final LocalDataSource local;
  final ContentVersionManager versions;

  int? _cachedVersion;
  Future<ContentLibrary>? _cache;

  @override
  Future<ContentLibrary> load() {
    final v = versions.active?.version;
    if (v == null) return Future.error(StateError('No content version installed'));
    if (_cache == null || _cachedVersion != v) {
      _cachedVersion = v;
      _cache = local.readLibrary(v);
    }
    return _cache!;
  }
}
