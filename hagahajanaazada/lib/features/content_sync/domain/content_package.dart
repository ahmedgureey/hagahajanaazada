import 'dart:convert';

import '../../content/data/content_repository.dart';
import '../../content/domain/content_item.dart';
import '../../guide_module/data/guide_module_repository.dart';
import '../../guide_module/domain/guide_module_content.dart';

/// One illustration referenced by a package.
class PackageMedia {
  const PackageMedia({
    required this.id,
    required this.path,
    required this.sha256,
    required this.size,
  });

  /// Value used in an item's `illustration` field.
  final String id;

  /// Bundled asset path (baseline) or Storage object path (remote).
  final String path;
  final String sha256;
  final int size;

  String get extension {
    final dot = path.lastIndexOf('.');
    return dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  }

  static PackageMedia fromJson(Map<String, dynamic> json) {
    final id = json['id'], path = json['path'], sha = json['sha256'], size = json['size'];
    if (id is! String || id.isEmpty || path is! String || path.isEmpty) {
      throw const FormatException('media needs "id" and "path"');
    }
    if (sha is! String || !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
      throw FormatException('media "$id": invalid sha256');
    }
    if (size is! int || size <= 0) throw FormatException('media "$id": invalid size');
    return PackageMedia(id: id, path: path, sha256: sha, size: size);
  }

  Map<String, Object> toJson() => {'id': id, 'path': path, 'sha256': sha256, 'size': size};
}

/// A complete, parsed content release: the general content library, the
/// three guide modules and the media they use.
///
/// The same structure is used for the bundled baseline and for releases
/// downloaded from Supabase, and it reuses the existing parsers, so both
/// go through exactly the same validation.
class ContentPackage {
  ContentPackage({
    required this.version,
    required this.library,
    required this.modules,
    required this.media,
  });

  static const String format = 'hagaha-content-package';
  static const int supportedSchemaVersion = 1;

  /// Document names inside a package.
  static const String libraryDocument = 'content';

  final int version;
  final ContentLibrary library;
  final Map<GuideModuleKind, GuideModuleContent> modules;
  final List<PackageMedia> media;

  Iterable<ContentItem> get allItems => [
    ...library.items,
    for (final m in modules.values) ...m.items,
  ];

  /// Parses a package from its documents (already-decoded JSON objects).
  /// Throws [FormatException] if anything is structurally wrong.
  static ContentPackage fromDocuments({
    required int version,
    required Map<String, Object?> documents,
    required List<PackageMedia> media,
  }) {
    final library = documents[libraryDocument];
    if (library is! Map) throw const FormatException('package has no "content" document');
    final modules = <GuideModuleKind, GuideModuleContent>{};
    for (final kind in GuideModuleKind.values) {
      final doc = documents[kind.key];
      if (doc is! Map) throw FormatException('package has no "${kind.key}" document');
      modules[kind] = GuideModuleParser.parse(jsonEncode(doc), kind);
    }
    return ContentPackage(
      version: version,
      library: ContentParser.parse(jsonEncode(library)),
      modules: modules,
      media: media,
    );
  }

  /// Parses a downloaded package file:
  /// `{"format", "schemaVersion", "version", "documents": {...}, "media": [...]}`.
  static ContentPackage parseRelease(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) throw const FormatException('package must be an object');
    if (decoded['format'] != format) throw const FormatException('not a Hagaha content package');
    if (decoded['schemaVersion'] != supportedSchemaVersion) {
      throw FormatException('unsupported package schemaVersion ${decoded['schemaVersion']}');
    }
    final version = decoded['version'];
    if (version is! int || version < 1) throw const FormatException('invalid package version');
    final docs = decoded['documents'];
    if (docs is! Map<String, dynamic>) throw const FormatException('"documents" missing');
    final media = [
      for (final m in (decoded['media'] as List? ?? const []))
        PackageMedia.fromJson(m as Map<String, dynamic>),
    ];
    return fromDocuments(version: version, documents: docs, media: media);
  }
}
