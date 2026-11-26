import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_language.dart';
import '../domain/content_enums.dart';
import '../domain/content_item.dart';

/// All religious content bundled with the app.
class ContentLibrary {
  ContentLibrary({
    required this.schemaVersion,
    required List<ContentItem> items,
    this.errors = const [],
  }) : items = List.unmodifiable(items);

  final int schemaVersion;
  final List<ContentItem> items;

  /// Problems found while parsing. Items with errors are left out entirely
  /// rather than shown half-complete.
  final List<ContentParseError> errors;

  ContentItem? byId(String id) => items.where((i) => i.id == id).firstOrNull;

  List<ContentItem> where({required ContentCategory category, DeceasedGender? gender}) {
    final result =
        items
            .where((i) => i.category == category)
            .where((i) => gender == null || i.gender.appliesTo(gender))
            .toList()
          ..sort((a, b) => a.step.compareTo(b.step));
    return result;
  }
}

class ContentParseError {
  const ContentParseError(this.itemId, this.message);
  final String? itemId;
  final String message;

  @override
  String toString() => 'ContentParseError(${itemId ?? '?'}): $message';
}

abstract interface class ContentRepository {
  Future<ContentLibrary> load();
}

/// Loads content from the app bundle. Works fully offline.
class AssetContentRepository implements ContentRepository {
  AssetContentRepository({AssetBundle? bundle, this.assetPath = defaultAssetPath})
    : _bundle = bundle ?? rootBundle;

  static const String defaultAssetPath = 'assets/content/content.json';

  final AssetBundle _bundle;
  final String assetPath;
  Future<ContentLibrary>? _cache;

  @override
  Future<ContentLibrary> load() => _cache ??= _load();

  Future<ContentLibrary> _load() async {
    final raw = await _bundle.loadString(assetPath, cache: false);
    return ContentParser.parse(raw);
  }
}

/// Parses and validates the content JSON. Strings are copied exactly as
/// written — no trimming, normalisation or diacritic changes.
abstract final class ContentParser {
  static const int supportedSchemaVersion = 1;

  static ContentLibrary parse(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Content root must be a JSON object.');
    }
    final version = decoded['schemaVersion'];
    if (version != supportedSchemaVersion) {
      throw FormatException('Unsupported content schemaVersion: $version');
    }
    final rawItems = decoded['items'];
    if (rawItems is! List) {
      throw const FormatException('"items" must be a list.');
    }
    final (items, errors) = parseItems(rawItems);
    return ContentLibrary(schemaVersion: version as int, items: items, errors: errors);
  }

  /// Parses a list of raw item objects. Invalid items are skipped and
  /// reported; duplicate IDs are rejected. Reused by feature modules
  /// (e.g. washing) that keep their content in their own JSON file.
  static (List<ContentItem>, List<ContentParseError>) parseItems(List<dynamic> rawItems) {
    final items = <ContentItem>[];
    final errors = <ContentParseError>[];
    final seenIds = <String>{};

    for (final raw in rawItems) {
      final id = raw is Map ? raw['id'] as String? : null;
      try {
        if (raw is! Map<String, dynamic>) {
          throw const FormatException('item must be an object');
        }
        final item = _parseItem(raw);
        if (!seenIds.add(item.id)) {
          throw FormatException('duplicate id "${item.id}"');
        }
        items.add(item);
      } on FormatException catch (e) {
        errors.add(ContentParseError(id, e.message));
      } on TypeError catch (e) {
        errors.add(ContentParseError(id, 'wrong field type: $e'));
      }
    }

    if (errors.isNotEmpty) {
      debugPrint('Content: ${errors.length} invalid item(s) skipped: $errors');
    }
    return (items, errors);
  }

  static ContentItem _parseItem(Map<String, dynamic> json) {
    final id = _requiredString(json, 'id');
    final step = json['step'];
    if (step is! int || step < 1) {
      throw const FormatException('"step" must be a positive integer');
    }
    final arabic = json['arabicOriginal'];
    if (arabic != null && arabic is! String) {
      throw const FormatException('"arabicOriginal" must be a string');
    }
    final translation = _localized(json['translation']);
    if (translation.has(AppLanguage.arabic)) {
      throw const FormatException(
        '"translation" must not contain "ar" — Arabic readers see the original',
      );
    }

    return ContentItem(
      id: id,
      step: step,
      category: _enum(json, 'category', ContentCategory.tryParse),
      gender: _enum(json, 'gender', ContentGender.tryParse),
      title: _localized(json['title']),
      arabicOriginal: arabic as String?,
      explanation: _localized(json['explanation']),
      translation: translation,
      ruling: _enum(json, 'ruling', Ruling.tryParse),
      references: _references(json['references']),
      illustrationAsset: json['illustration'] as String?,
      precautions: _localized(json['precautions']),
      sourceId: json['sourceId'] as String?,
      verification: _enum(json, 'verification', VerificationStatus.tryParse),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('"$key" is required');
    }
    return value;
  }

  static T _enum<T>(Map<String, dynamic> json, String key, T? Function(String?) parse) {
    final value = parse(json[key] as String?);
    if (value == null) {
      throw FormatException('"$key" has unknown value "${json[key]}"');
    }
    return value;
  }

  /// Parses a per-language text object (`{"so": …, "ar": …, "en": …}`).
  static LocalizedText localized(Object? raw) => _localized(raw);

  static LocalizedText _localized(Object? raw) {
    if (raw == null) return LocalizedText.empty;
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('localized text must be an object');
    }
    return LocalizedText({for (final entry in raw.entries) entry.key: entry.value as String});
  }

  static List<ReligiousReference> _references(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List) throw const FormatException('"references" must be a list');
    return [
      for (final r in raw.cast<Map<String, dynamic>>())
        ReligiousReference(source: _localized(r['source']), detail: _detail(r['detail'])),
    ];
  }

  /// `detail` is normally a per-language object. A plain string (older
  /// content) is treated as Latin-script text for Somali and English only,
  /// so it is never shown inside an Arabic line.
  static LocalizedText _detail(Object? raw) {
    if (raw is String) return LocalizedText({'so': raw, 'en': raw});
    return _localized(raw);
  }
}
