import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../content/data/content_repository.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../domain/washing_module.dart';

abstract interface class WashingRepository {
  Future<WashingModule> load();
}

/// Loads the washing module from the app bundle — fully offline.
class AssetWashingRepository implements WashingRepository {
  AssetWashingRepository({AssetBundle? bundle, this.assetPath = defaultAssetPath})
    : _bundle = bundle ?? rootBundle;

  static const String defaultAssetPath = 'assets/content/washing.json';

  final AssetBundle _bundle;
  final String assetPath;
  Future<WashingModule>? _cache;

  @override
  Future<WashingModule> load() =>
      _cache ??= _bundle.loadString(assetPath, cache: false).then(WashingContentParser.parse);
}

/// Validates `washing.json`. Invalid equipment or items are skipped and
/// reported, never shown half-complete. Only content of the washing
/// categories is accepted here.
abstract final class WashingContentParser {
  static const int supportedSchemaVersion = 1;

  static WashingModule parse(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Washing content root must be an object.');
    }
    if (decoded['schemaVersion'] != supportedSchemaVersion) {
      throw FormatException('Unsupported washing schemaVersion: ${decoded['schemaVersion']}');
    }
    if (decoded['module'] != 'washing') {
      throw const FormatException('"module" must be "washing".');
    }

    final errors = <ContentParseError>[];
    final equipment = <EquipmentItem>[];
    final seen = <String>{};
    for (final raw in (decoded['equipment'] as List? ?? const [])) {
      final id = raw is Map ? raw['id'] as String? : null;
      try {
        final item = _equipment(raw as Map<String, dynamic>);
        if (!seen.add(item.id)) throw FormatException('duplicate id "${item.id}"');
        equipment.add(item);
      } on FormatException catch (e) {
        errors.add(ContentParseError(id, e.message));
      } on TypeError catch (e) {
        errors.add(ContentParseError(id, 'wrong field type: $e'));
      }
    }

    final (items, itemErrors) = ContentParser.parseItems(decoded['items'] as List? ?? const []);
    errors.addAll(itemErrors);
    final washingItems = <ContentItem>[];
    for (final item in items) {
      if (item.category != ContentCategory.washing &&
          item.category != ContentCategory.washingPreparation) {
        errors.add(ContentParseError(item.id, 'category ${item.category.key} not allowed here'));
      } else if (!seen.add(item.id)) {
        errors.add(ContentParseError(item.id, 'duplicate id "${item.id}"'));
      } else {
        washingItems.add(item);
      }
    }

    if (errors.isNotEmpty) debugPrint('Washing content: ${errors.length} problem(s): $errors');
    return WashingModule(
      productionReady: decoded['productionReady'] == true,
      equipment: equipment,
      items: washingItems,
      errors: errors,
    );
  }

  static EquipmentItem _equipment(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) throw const FormatException('"id" is required');
    final name = ContentParser.localized(json['name']);
    if (name.availableLanguages.isEmpty) throw const FormatException('"name" is required');
    T parse<T>(String key, T? Function(String?) f) =>
        f(json[key] as String?) ??
        (throw FormatException('"$key" has unknown value "${json[key]}"'));
    return EquipmentItem(
      id: id,
      icon: json['icon'] as String? ?? '',
      classification: parse('classification', EquipmentClass.tryParse),
      ruling: parse('ruling', Ruling.tryParse),
      name: name,
      description: ContentParser.localized(json['description']),
      verification: parse('verification', VerificationStatus.tryParse),
      sourceId: json['sourceId'] as String?,
    );
  }
}
