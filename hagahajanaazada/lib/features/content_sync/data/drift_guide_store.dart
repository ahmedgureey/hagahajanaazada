import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../content/domain/content_enums.dart';
import '../../guide_module/data/guide_progress_store.dart';
import '../../guide_module/domain/guide_module_content.dart';

/// Guide progress and checklists in the local database.
class DriftGuideStore implements GuideProgressStore {
  DriftGuideStore(this.db);

  final AppDatabase db;

  static const String migratedKey = 'progress.migratedFromPreferences';

  /// One-time migration: copies progress and checklists saved by earlier
  /// versions (SharedPreferences) into the database, so nobody loses their
  /// place when updating the app. Safe to call on every start.
  Future<void> migrateFrom(GuideProgressStore legacy) async {
    final done = await (db.select(
      db.keyValues,
    )..where((k) => k.key.equals(migratedKey))).getSingleOrNull();
    if (done != null) return;
    await db.transaction(() async {
      for (final m in GuideModuleKind.values) {
        for (final g in DeceasedGender.values) {
          final p = await legacy.readProgress(m, g);
          if (p != null && await readProgress(m, g) == null) await writeProgress(m, g, p);
          final c = await legacy.readChecklist(m, g);
          if (c.isNotEmpty && (await readChecklist(m, g)).isEmpty) await writeChecklist(m, g, c);
        }
      }
      await db
          .into(db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(key: migratedKey, value: DateTime.now().toIso8601String()),
          );
    });
  }

  @override
  Future<GuideProgress?> readProgress(GuideModuleKind m, DeceasedGender g) async {
    final row = await (db.select(
      db.guideProgressEntries,
    )..where((p) => p.module.equals(m.key) & p.gender.equals(g.key))).getSingleOrNull();
    if (row == null || row.stepIndex < 0) return null;
    return GuideProgress(stepIndex: row.stepIndex, completed: row.completed, stepId: row.stepId);
  }

  @override
  Future<void> writeProgress(GuideModuleKind m, DeceasedGender g, GuideProgress p) => db
      .into(db.guideProgressEntries)
      .insertOnConflictUpdate(
        GuideProgressEntriesCompanion.insert(
          module: m.key,
          gender: g.key,
          stepIndex: p.stepIndex,
          stepId: Value(p.stepId),
          completed: Value(p.completed),
          updatedAt: DateTime.now(),
        ),
      );

  @override
  Future<void> clearProgress(GuideModuleKind m, DeceasedGender g) => (db.delete(
    db.guideProgressEntries,
  )..where((p) => p.module.equals(m.key) & p.gender.equals(g.key))).go();

  @override
  Future<Set<String>> readChecklist(GuideModuleKind m, DeceasedGender g) async {
    final rows = await (db.select(
      db.checklistEntries,
    )..where((c) => c.module.equals(m.key) & c.gender.equals(g.key))).get();
    return rows.map((r) => r.itemId).toSet();
  }

  @override
  Future<void> writeChecklist(GuideModuleKind m, DeceasedGender g, Set<String> ids) =>
      db.transaction(() async {
        await (db.delete(
          db.checklistEntries,
        )..where((c) => c.module.equals(m.key) & c.gender.equals(g.key))).go();
        await db.batch((b) {
          for (final id in ids) {
            b.insert(
              db.checklistEntries,
              ChecklistEntriesCompanion.insert(module: m.key, gender: g.key, itemId: id),
            );
          }
        });
      });
}
