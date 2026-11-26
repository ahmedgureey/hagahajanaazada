import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/localization/app_language.dart';
import '../../content/data/content_repository.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../../guide_module/domain/guide_module_content.dart';
import '../domain/content_package.dart';

/// Installed version info shown in Settings and used by the sync engine.
class InstalledVersion {
  const InstalledVersion({
    required this.version,
    required this.source,
    required this.checksum,
    required this.installedAt,
  });
  final int version;
  final String source; // bundled | remote
  final String checksum;
  final DateTime installedAt;
}

/// Everything the app reads from or writes to the local database.
class LocalDataSource {
  LocalDataSource(this.db);

  final AppDatabase db;

  static const String statusActive = 'active';
  static const String statusPrevious = 'previous';
  static const String statusStaged = 'staged';

  // ------------------------------------------------------------ versions

  Future<InstalledVersion?> versionWithStatus(String status) async {
    final row = await (db.select(
      db.contentVersions,
    )..where((v) => v.status.equals(status))).getSingleOrNull();
    if (row == null) return null;
    return InstalledVersion(
      version: row.version,
      source: row.source,
      checksum: row.checksum,
      installedAt: row.installedAt,
    );
  }

  Future<InstalledVersion?> activeVersion() => versionWithStatus(statusActive);
  Future<InstalledVersion?> previousVersion() => versionWithStatus(statusPrevious);

  /// Removes leftovers of an install that was interrupted (app killed).
  Future<int> discardStaged() =>
      (db.delete(db.contentVersions)..where((v) => v.status.equals(statusStaged))).go();

  /// Writes [package] and makes it the active version in ONE transaction.
  /// The current active version becomes `previous` (kept for rollback); the
  /// older previous version is deleted. If anything fails, nothing changes.
  ///
  /// [mediaPaths] maps media id → local path (asset path or file path).
  Future<void> installAndActivate(
    ContentPackage package, {
    required String source,
    required String checksum,
    String? signature,
    required Map<String, String> mediaPaths,
    DateTime? now,
  }) {
    return db.transaction(() async {
      final v = package.version;
      // A stale row with the same number (e.g. re-install) is replaced.
      await (db.delete(db.contentVersions)..where((t) => t.version.equals(v))).go();
      await db
          .into(db.contentVersions)
          .insert(
            ContentVersionsCompanion.insert(
              version: Value(v),
              status: statusStaged,
              source: source,
              checksum: checksum,
              signature: Value(signature),
              installedAt: now ?? DateTime.now(),
            ),
          );
      await _writeContent(package, mediaPaths);

      await (db.delete(db.contentVersions)..where((t) => t.status.equals(statusPrevious))).go();
      await (db.update(db.contentVersions)..where((t) => t.status.equals(statusActive))).write(
        const ContentVersionsCompanion(status: Value(statusPrevious)),
      );
      await (db.update(db.contentVersions)..where((t) => t.version.equals(v))).write(
        const ContentVersionsCompanion(status: Value(statusActive)),
      );
    });
  }

  /// Swaps active and previous. Returns false when there is no previous version.
  Future<bool> rollback() {
    return db.transaction(() async {
      final previous = await previousVersion();
      final active = await activeVersion();
      if (previous == null) return false;
      if (active != null) {
        await (db.update(db.contentVersions)..where((t) => t.version.equals(active.version))).write(
          const ContentVersionsCompanion(status: Value(statusStaged)),
        );
      }
      await (db.update(db.contentVersions)..where((t) => t.version.equals(previous.version))).write(
        const ContentVersionsCompanion(status: Value(statusActive)),
      );
      if (active != null) {
        await (db.update(db.contentVersions)..where((t) => t.version.equals(active.version))).write(
          const ContentVersionsCompanion(status: Value(statusPrevious)),
        );
      }
      return true;
    });
  }

  Future<void> _writeContent(ContentPackage package, Map<String, String> mediaPaths) async {
    final v = package.version;
    await db.batch((b) {
      var order = 0;
      for (final kind in GuideModuleKind.values) {
        final module = package.modules[kind]!;
        b.insert(
          db.contentModules,
          ContentModulesCompanion.insert(
            version: v,
            module: kind.key,
            productionReady: module.productionReady,
          ),
        );
        for (final category in kind.categories) {
          b.insert(
            db.guideCategories,
            GuideCategoriesCompanion.insert(
              version: v,
              id: category.key,
              module: kind.key,
              displayOrder: order++,
            ),
          );
        }
        _items(b, v, kind.key, module.items);
        var i = 0;
        for (final e in module.equipment) {
          b.insert(
            db.equipmentItems,
            EquipmentItemsCompanion.insert(
              version: v,
              id: e.id,
              module: kind.key,
              ordinal: i++,
              icon: e.icon,
              classification: e.classification.key,
              ruling: e.ruling.key,
              verification: e.verification.key,
              gender: e.gender.key,
              kind: e.kind.key,
              quantity: Value(e.quantity),
              illustration: Value(e.illustrationAsset),
              sourceId: Value(e.sourceId),
              nameJson: jsonEncode(e.name.values),
              descriptionJson: jsonEncode(e.description.values),
            ),
          );
        }
      }
      _items(b, v, ContentPackage.libraryDocument, package.library.items);
      for (final m in package.media) {
        b.insert(
          db.mediaAssets,
          MediaAssetsCompanion.insert(
            version: v,
            assetId: m.id,
            sha256: m.sha256,
            size: m.size,
            localPath: mediaPaths[m.id] ?? (throw StateError('no local file for ${m.id}')),
          ),
        );
      }
    });
  }

  void _items(Batch b, int v, String document, List<ContentItem> items) {
    var ordinal = 0;
    for (final item in items) {
      b.insert(
        db.contentItems,
        ContentItemsCompanion.insert(
          version: v,
          id: item.id,
          document: document,
          ordinal: ordinal++,
          category: item.category.key,
          gender: item.gender.key,
          step: item.step,
          ruling: item.ruling.key,
          verification: item.verification.key,
          arabicOriginal: Value(item.arabicOriginal),
          illustration: Value(item.illustrationAsset),
          sourceId: Value(item.sourceId),
        ),
      );
      for (final lang in AppLanguage.values) {
        final code = lang.code;
        final row = ItemTranslationsCompanion.insert(
          version: v,
          itemId: item.id,
          language: code,
          title: Value(item.title.values[code]),
          explanation: Value(item.explanation.values[code]),
          translation: Value(lang == AppLanguage.arabic ? null : item.translation.values[code]),
          precautions: Value(item.precautions.values[code]),
        );
        b.insert(db.itemTranslations, row);
      }
      var r = 0;
      for (final ref in item.references) {
        b.insert(
          db.itemReferences,
          ItemReferencesCompanion.insert(
            version: v,
            itemId: item.id,
            ordinal: r++,
            sourceJson: jsonEncode(ref.source.values),
            detailJson: jsonEncode(ref.detail.values),
          ),
        );
      }
    }
  }

  // ------------------------------------------------------------- reading

  Future<Map<String, String>> _mediaPaths(int v) async {
    final rows = await (db.select(db.mediaAssets)..where((m) => m.version.equals(v))).get();
    return {for (final r in rows) r.assetId: r.localPath};
  }

  Future<List<ContentItem>> _readItems(int v, String document) async {
    final rows =
        await (db.select(db.contentItems)
              ..where((i) => i.version.equals(v) & i.document.equals(document))
              ..orderBy([(i) => OrderingTerm(expression: i.ordinal)]))
            .get();
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final translations = await (db.select(
      db.itemTranslations,
    )..where((t) => t.version.equals(v) & t.itemId.isIn(ids))).get();
    final references =
        await (db.select(db.itemReferences)
              ..where((t) => t.version.equals(v) & t.itemId.isIn(ids))
              ..orderBy([(t) => OrderingTerm(expression: t.ordinal)]))
            .get();
    final media = await _mediaPaths(v);

    LocalizedText text(String id, String? Function(ItemTranslation) f) => LocalizedText({
      for (final t in translations.where((t) => t.itemId == id))
        if (f(t) != null) t.language: f(t)!,
    });

    return [
      for (final r in rows)
        ContentItem(
          id: r.id,
          step: r.step,
          category: ContentCategory.tryParse(r.category)!,
          gender: ContentGender.tryParse(r.gender)!,
          title: text(r.id, (t) => t.title),
          arabicOriginal: r.arabicOriginal,
          explanation: text(r.id, (t) => t.explanation),
          translation: text(r.id, (t) => t.translation),
          precautions: text(r.id, (t) => t.precautions),
          ruling: Ruling.tryParse(r.ruling)!,
          verification: VerificationStatus.tryParse(r.verification)!,
          sourceId: r.sourceId,
          illustrationAsset: r.illustration == null
              ? null
              : media[r.illustration] ?? r.illustration,
          references: [
            for (final ref in references.where((x) => x.itemId == r.id))
              ReligiousReference(
                source: _localized(ref.sourceJson),
                detail: _localized(ref.detailJson),
              ),
          ],
        ),
    ];
  }

  static LocalizedText _localized(String json) =>
      LocalizedText((jsonDecode(json) as Map<String, dynamic>).cast<String, String>());

  Future<ContentLibrary> readLibrary(int v) async =>
      ContentLibrary(schemaVersion: 1, items: await _readItems(v, ContentPackage.libraryDocument));

  Future<GuideModuleContent> readModule(int v, GuideModuleKind kind) async {
    final flags = await (db.select(
      db.contentModules,
    )..where((m) => m.version.equals(v) & m.module.equals(kind.key))).getSingleOrNull();
    final media = await _mediaPaths(v);
    final equipmentRows =
        await (db.select(db.equipmentItems)
              ..where((e) => e.version.equals(v) & e.module.equals(kind.key))
              ..orderBy([(e) => OrderingTerm(expression: e.ordinal)]))
            .get();
    return GuideModuleContent(
      kind: kind,
      productionReady: flags?.productionReady ?? false,
      items: await _readItems(v, kind.key),
      equipment: [
        for (final e in equipmentRows)
          EquipmentItem(
            id: e.id,
            icon: e.icon,
            classification: EquipmentClass.tryParse(e.classification)!,
            ruling: Ruling.tryParse(e.ruling)!,
            name: _localized(e.nameJson),
            description: _localized(e.descriptionJson),
            verification: VerificationStatus.tryParse(e.verification)!,
            gender: ContentGender.tryParse(e.gender)!,
            kind: MaterialKind.tryParse(e.kind)!,
            quantity: e.quantity,
            illustrationAsset: e.illustration == null
                ? null
                : media[e.illustration] ?? e.illustration,
            sourceId: e.sourceId,
          ),
      ],
    );
  }

  /// Local file paths used by the active and previous versions. Files not
  /// in this set may be deleted after a successful update.
  Future<Set<String>> mediaPathsInUse() async {
    final versions = await (db.select(
      db.contentVersions,
    )..where((v) => v.status.isIn([statusActive, statusPrevious]))).get();
    final rows = await (db.select(
      db.mediaAssets,
    )..where((m) => m.version.isIn(versions.map((v) => v.version)))).get();
    return rows.map((r) => r.localPath).toSet();
  }

  // ------------------------------------------------------- sync metadata

  Future<void> logSync({
    required DateTime startedAt,
    required String outcome,
    int? remoteVersion,
    String? message,
  }) async {
    await db
        .into(db.syncLogEntries)
        .insert(
          SyncLogEntriesCompanion.insert(
            startedAt: startedAt,
            finishedAt: Value(DateTime.now()),
            outcome: outcome,
            remoteVersion: Value(remoteVersion),
            message: Value(message),
          ),
        );
    // Keep the log small.
    await db.customStatement(
      'DELETE FROM sync_log_entries WHERE id NOT IN '
      '(SELECT id FROM sync_log_entries ORDER BY id DESC LIMIT 50)',
    );
  }

  Future<DateTime?> lastSuccessfulSync() async {
    final row =
        await (db.select(db.syncLogEntries)
              ..where((s) => s.outcome.isIn(['success', 'up_to_date']))
              ..orderBy([(s) => OrderingTerm.desc(s.id)])
              ..limit(1))
            .getSingleOrNull();
    return row?.finishedAt;
  }

  Future<String?> readValue(String key) async =>
      (await (db.select(db.keyValues)..where((k) => k.key.equals(key))).getSingleOrNull())?.value;

  Future<void> writeValue(String key, String value) => db
      .into(db.keyValues)
      .insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));
}
