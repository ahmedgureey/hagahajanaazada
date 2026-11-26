import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../content/data/content_repository.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../domain/guide_module_content.dart';

abstract interface class GuideModuleRepository {
  Future<GuideModuleContent> load();
}

/// Loads one module from the app bundle — fully offline.
class AssetGuideModuleRepository implements GuideModuleRepository {
  AssetGuideModuleRepository(this.kind, {AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final GuideModuleKind kind;
  final AssetBundle _bundle;
  Future<GuideModuleContent>? _cache;

  @override
  Future<GuideModuleContent> load() => _cache ??= _bundle
      .loadString(kind.assetPath, cache: false)
      .then((raw) => GuideModuleParser.parse(raw, kind));
}

/// Validates a module JSON file. Invalid materials or items are skipped and
/// reported, never shown half-complete. Only the module's own categories
/// are accepted.
abstract final class GuideModuleParser {
  static const int supportedSchemaVersion = 1;

  static GuideModuleContent parse(String rawJson, GuideModuleKind kind) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Module content root must be an object.');
    }
    if (decoded['schemaVersion'] != supportedSchemaVersion) {
      throw FormatException('Unsupported schemaVersion: ${decoded['schemaVersion']}');
    }
    if (decoded['module'] != kind.key) {
      throw FormatException('"module" must be "${kind.key}", got "${decoded['module']}".');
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
    final allowed = kind.categories;
    final moduleItems = <ContentItem>[];
    for (final item in items) {
      if (!allowed.contains(item.category)) {
        errors.add(ContentParseError(item.id, 'category ${item.category.key} not allowed here'));
      } else if (!seen.add(item.id)) {
        errors.add(ContentParseError(item.id, 'duplicate id "${item.id}"'));
      } else {
        moduleItems.add(item);
      }
    }

    if (errors.isNotEmpty) debugPrint('${kind.key} content: ${errors.length} problem(s): $errors');
    return GuideModuleContent(
      kind: kind,
      productionReady: decoded['productionReady'] == true,
      equipment: equipment,
      items: moduleItems,
      errors: errors,
    );
  }

  static EquipmentItem _equipment(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) throw const FormatException('"id" is required');
    final name = ContentParser.localized(json['name']);
    if (name.availableLanguages.isEmpty) throw const FormatException('"name" is required');
    T parse<T>(String key, T? Function(String?) f, {T? fallback}) {
      final raw = json[key] as String?;
      if (raw == null && fallback != null) return fallback;
      return f(raw) ?? (throw FormatException('"$key" has unknown value "$raw"'));
    }

    final quantity = json['quantity'];
    if (quantity != null && (quantity is! int || quantity < 1)) {
      throw const FormatException('"quantity" must be a positive integer');
    }
    return EquipmentItem(
      id: id,
      icon: json['icon'] as String? ?? '',
      classification: parse('classification', EquipmentClass.tryParse),
      ruling: parse('ruling', Ruling.tryParse),
      name: name,
      description: ContentParser.localized(json['description']),
      verification: parse('verification', VerificationStatus.tryParse),
      gender: parse('gender', ContentGender.tryParse, fallback: ContentGender.both),
      kind: parse('kind', MaterialKind.tryParse, fallback: MaterialKind.tool),
      quantity: quantity as int?,
      illustrationAsset: json['illustration'] as String?,
      sourceId: json['sourceId'] as String?,
    );
  }
}
