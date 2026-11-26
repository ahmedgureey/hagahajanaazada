import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift): the app's source of truth for displayed content
/// and for the user's learning progress.
///
/// Content rows are scoped by `version`. The active version and the previous
/// one (for rollback) are kept. A new version is written as `staged` and
/// made `active` in a single transaction only after it has been fully
/// validated, so a crash or failed download never leaves partial content.

// ------------------------------------------------------------------ content

/// Installed content packages. Status: staged → active → previous → (deleted).
class ContentVersions extends Table {
  IntColumn get version => integer()();
  TextColumn get status => text()(); // staged | active | previous
  TextColumn get source => text()(); // bundled | remote
  TextColumn get checksum => text()();
  TextColumn get signature => text().nullable()();
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {version};
}

/// Per-module flags of a content version (e.g. productionReady).
class ContentModules extends Table {
  IntColumn get version =>
      integer().references(ContentVersions, #version, onDelete: KeyAction.cascade)();
  TextColumn get module => text()();
  BoolColumn get productionReady => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {version, module};
}

/// Guide categories (washing, washing_preparation, …) and their order.
class GuideCategories extends Table {
  IntColumn get version =>
      integer().references(ContentVersions, #version, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get module => text()();
  IntColumn get displayOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {version, id};
}

/// One step, preparation topic or supplication. Language-neutral fields only;
/// the original Arabic is stored exactly as published.
@DataClassName('DbContentItem')
class ContentItems extends Table {
  IntColumn get version =>
      integer().references(ContentVersions, #version, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();

  /// Package document the item came from: content | washing | shrouding | prayer.
  TextColumn get document => text()();
  IntColumn get ordinal => integer()(); // position in the document
  TextColumn get category => text()();
  TextColumn get gender => text()();
  IntColumn get step => integer()();
  TextColumn get ruling => text()();
  TextColumn get verification => text()();
  TextColumn get arabicOriginal => text().nullable()();
  TextColumn get illustration => text().nullable()(); // media id
  TextColumn get sourceId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {version, id};
}

/// Somali / Arabic / English text of an item (one row per language).
class ItemTranslations extends Table {
  IntColumn get version => integer()();
  TextColumn get itemId => text()();
  TextColumn get language => text()(); // so | ar | en
  TextColumn get title => text().nullable()();
  TextColumn get explanation => text().nullable()();
  TextColumn get translation => text().nullable()(); // never for 'ar'
  TextColumn get precautions => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {version, itemId, language};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (version, item_id) REFERENCES content_items (version, id) ON DELETE CASCADE',
    "CHECK (language IN ('so', 'ar', 'en'))",
    "CHECK (language <> 'ar' OR translation IS NULL)",
  ];
}

/// Religious references of an item. Source and detail are per-language JSON.
class ItemReferences extends Table {
  IntColumn get version => integer()();
  TextColumn get itemId => text()();
  IntColumn get ordinal => integer()();
  TextColumn get sourceJson => text()();
  TextColumn get detailJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {version, itemId, ordinal};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (version, item_id) REFERENCES content_items (version, id) ON DELETE CASCADE',
  ];
}

/// Washing / shrouding checklist materials.
@DataClassName('DbEquipmentItem')
class EquipmentItems extends Table {
  IntColumn get version =>
      integer().references(ContentVersions, #version, onDelete: KeyAction.cascade)();
  TextColumn get id => text()();
  TextColumn get module => text()();
  IntColumn get ordinal => integer()();
  TextColumn get icon => text()();
  TextColumn get classification => text()();
  TextColumn get ruling => text()();
  TextColumn get verification => text()();
  TextColumn get gender => text()();
  TextColumn get kind => text()();
  IntColumn get quantity => integer().nullable()();
  TextColumn get illustration => text().nullable()();
  TextColumn get sourceId => text().nullable()();
  TextColumn get nameJson => text()();
  TextColumn get descriptionJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {version, id};
}

/// Illustration metadata. `localPath` is a bundled asset path
/// (`assets/...`) or an absolute path in the app's storage directory.
class MediaAssets extends Table {
  IntColumn get version =>
      integer().references(ContentVersions, #version, onDelete: KeyAction.cascade)();
  TextColumn get assetId => text()();
  TextColumn get sha256 => text()();
  IntColumn get size => integer()();
  TextColumn get localPath => text()();

  @override
  Set<Column<Object>> get primaryKey => {version, assetId};
}

// ------------------------------------------------------------ user data

/// Learning progress per module and gender, keyed by stable step IDs so it
/// survives content updates.
class GuideProgressEntries extends Table {
  TextColumn get module => text()();
  TextColumn get gender => text()();
  IntColumn get stepIndex => integer()();
  TextColumn get stepId => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {module, gender};
}

/// Ticked checklist materials.
class ChecklistEntries extends Table {
  TextColumn get module => text()();
  TextColumn get gender => text()();
  TextColumn get itemId => text()();

  @override
  Set<Column<Object>> get primaryKey => {module, gender, itemId};
}

// ------------------------------------------------------------- sync data

class SyncLogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get outcome => text()(); // success | up_to_date | failed | offline | disabled
  IntColumn get remoteVersion => integer().nullable()();
  TextColumn get message => text().nullable()();
}

/// Small settings such as the last successful check.
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    ContentVersions,
    ContentModules,
    GuideCategories,
    ContentItems,
    ItemTranslations,
    ItemReferences,
    EquipmentItems,
    MediaAssets,
    GuideProgressEntries,
    ChecklistEntries,
    SyncLogEntries,
    KeyValues,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Bump when tables change and add a step to [migration]. Each step must
  /// keep user progress, checklists and the installed content.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX content_items_lookup ON content_items (version, category, step)',
      );
      await customStatement('CREATE INDEX content_versions_status ON content_versions (status)');
    },
    onUpgrade: (m, from, to) async {
      // Future schema changes go here, e.g.
      // if (from < 2) await m.addColumn(contentItems, contentItems.someNewColumn);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
