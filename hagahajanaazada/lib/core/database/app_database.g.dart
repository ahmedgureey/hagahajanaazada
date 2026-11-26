// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContentVersionsTable extends ContentVersions
    with TableInfo<$ContentVersionsTable, ContentVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta('checksum');
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureMeta = const VerificationMeta('signature');
  @override
  late final GeneratedColumn<String> signature = GeneratedColumn<String>(
    'signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta('installedAt');
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, status, source, checksum, signature, installedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
        _signatureMeta,
        signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(data['installed_at']!, _installedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version};
  @override
  ContentVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentVersion(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
      signature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature'],
      ),
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $ContentVersionsTable createAlias(String alias) {
    return $ContentVersionsTable(attachedDatabase, alias);
  }
}

class ContentVersion extends DataClass implements Insertable<ContentVersion> {
  final int version;
  final String status;
  final String source;
  final String checksum;
  final String? signature;
  final DateTime installedAt;
  const ContentVersion({
    required this.version,
    required this.status,
    required this.source,
    required this.checksum,
    this.signature,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['status'] = Variable<String>(status);
    map['source'] = Variable<String>(source);
    map['checksum'] = Variable<String>(checksum);
    if (!nullToAbsent || signature != null) {
      map['signature'] = Variable<String>(signature);
    }
    map['installed_at'] = Variable<DateTime>(installedAt);
    return map;
  }

  ContentVersionsCompanion toCompanion(bool nullToAbsent) {
    return ContentVersionsCompanion(
      version: Value(version),
      status: Value(status),
      source: Value(source),
      checksum: Value(checksum),
      signature: signature == null && nullToAbsent ? const Value.absent() : Value(signature),
      installedAt: Value(installedAt),
    );
  }

  factory ContentVersion.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentVersion(
      version: serializer.fromJson<int>(json['version']),
      status: serializer.fromJson<String>(json['status']),
      source: serializer.fromJson<String>(json['source']),
      checksum: serializer.fromJson<String>(json['checksum']),
      signature: serializer.fromJson<String?>(json['signature']),
      installedAt: serializer.fromJson<DateTime>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'status': serializer.toJson<String>(status),
      'source': serializer.toJson<String>(source),
      'checksum': serializer.toJson<String>(checksum),
      'signature': serializer.toJson<String?>(signature),
      'installedAt': serializer.toJson<DateTime>(installedAt),
    };
  }

  ContentVersion copyWith({
    int? version,
    String? status,
    String? source,
    String? checksum,
    Value<String?> signature = const Value.absent(),
    DateTime? installedAt,
  }) => ContentVersion(
    version: version ?? this.version,
    status: status ?? this.status,
    source: source ?? this.source,
    checksum: checksum ?? this.checksum,
    signature: signature.present ? signature.value : this.signature,
    installedAt: installedAt ?? this.installedAt,
  );
  ContentVersion copyWithCompanion(ContentVersionsCompanion data) {
    return ContentVersion(
      version: data.version.present ? data.version.value : this.version,
      status: data.status.present ? data.status.value : this.status,
      source: data.source.present ? data.source.value : this.source,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      signature: data.signature.present ? data.signature.value : this.signature,
      installedAt: data.installedAt.present ? data.installedAt.value : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersion(')
          ..write('version: $version, ')
          ..write('status: $status, ')
          ..write('source: $source, ')
          ..write('checksum: $checksum, ')
          ..write('signature: $signature, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, status, source, checksum, signature, installedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentVersion &&
          other.version == this.version &&
          other.status == this.status &&
          other.source == this.source &&
          other.checksum == this.checksum &&
          other.signature == this.signature &&
          other.installedAt == this.installedAt);
}

class ContentVersionsCompanion extends UpdateCompanion<ContentVersion> {
  final Value<int> version;
  final Value<String> status;
  final Value<String> source;
  final Value<String> checksum;
  final Value<String?> signature;
  final Value<DateTime> installedAt;
  const ContentVersionsCompanion({
    this.version = const Value.absent(),
    this.status = const Value.absent(),
    this.source = const Value.absent(),
    this.checksum = const Value.absent(),
    this.signature = const Value.absent(),
    this.installedAt = const Value.absent(),
  });
  ContentVersionsCompanion.insert({
    this.version = const Value.absent(),
    required String status,
    required String source,
    required String checksum,
    this.signature = const Value.absent(),
    required DateTime installedAt,
  }) : status = Value(status),
       source = Value(source),
       checksum = Value(checksum),
       installedAt = Value(installedAt);
  static Insertable<ContentVersion> custom({
    Expression<int>? version,
    Expression<String>? status,
    Expression<String>? source,
    Expression<String>? checksum,
    Expression<String>? signature,
    Expression<DateTime>? installedAt,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (status != null) 'status': status,
      if (source != null) 'source': source,
      if (checksum != null) 'checksum': checksum,
      if (signature != null) 'signature': signature,
      if (installedAt != null) 'installed_at': installedAt,
    });
  }

  ContentVersionsCompanion copyWith({
    Value<int>? version,
    Value<String>? status,
    Value<String>? source,
    Value<String>? checksum,
    Value<String?>? signature,
    Value<DateTime>? installedAt,
  }) {
    return ContentVersionsCompanion(
      version: version ?? this.version,
      status: status ?? this.status,
      source: source ?? this.source,
      checksum: checksum ?? this.checksum,
      signature: signature ?? this.signature,
      installedAt: installedAt ?? this.installedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (signature.present) {
      map['signature'] = Variable<String>(signature.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentVersionsCompanion(')
          ..write('version: $version, ')
          ..write('status: $status, ')
          ..write('source: $source, ')
          ..write('checksum: $checksum, ')
          ..write('signature: $signature, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }
}

class $ContentModulesTable extends ContentModules
    with TableInfo<$ContentModulesTable, ContentModule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentModulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES content_versions (version) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productionReadyMeta = const VerificationMeta('productionReady');
  @override
  late final GeneratedColumn<bool> productionReady = GeneratedColumn<bool>(
    'production_ready',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("production_ready" IN (0, 1))'),
  );
  @override
  List<GeneratedColumn> get $columns => [version, module, productionReady];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_modules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentModule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('module')) {
      context.handle(_moduleMeta, module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('production_ready')) {
      context.handle(
        _productionReadyMeta,
        productionReady.isAcceptableOrUnknown(data['production_ready']!, _productionReadyMeta),
      );
    } else if (isInserting) {
      context.missing(_productionReadyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, module};
  @override
  ContentModule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentModule(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      productionReady: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}production_ready'],
      )!,
    );
  }

  @override
  $ContentModulesTable createAlias(String alias) {
    return $ContentModulesTable(attachedDatabase, alias);
  }
}

class ContentModule extends DataClass implements Insertable<ContentModule> {
  final int version;
  final String module;
  final bool productionReady;
  const ContentModule({required this.version, required this.module, required this.productionReady});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['module'] = Variable<String>(module);
    map['production_ready'] = Variable<bool>(productionReady);
    return map;
  }

  ContentModulesCompanion toCompanion(bool nullToAbsent) {
    return ContentModulesCompanion(
      version: Value(version),
      module: Value(module),
      productionReady: Value(productionReady),
    );
  }

  factory ContentModule.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentModule(
      version: serializer.fromJson<int>(json['version']),
      module: serializer.fromJson<String>(json['module']),
      productionReady: serializer.fromJson<bool>(json['productionReady']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'module': serializer.toJson<String>(module),
      'productionReady': serializer.toJson<bool>(productionReady),
    };
  }

  ContentModule copyWith({int? version, String? module, bool? productionReady}) => ContentModule(
    version: version ?? this.version,
    module: module ?? this.module,
    productionReady: productionReady ?? this.productionReady,
  );
  ContentModule copyWithCompanion(ContentModulesCompanion data) {
    return ContentModule(
      version: data.version.present ? data.version.value : this.version,
      module: data.module.present ? data.module.value : this.module,
      productionReady: data.productionReady.present
          ? data.productionReady.value
          : this.productionReady,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentModule(')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('productionReady: $productionReady')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, module, productionReady);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentModule &&
          other.version == this.version &&
          other.module == this.module &&
          other.productionReady == this.productionReady);
}

class ContentModulesCompanion extends UpdateCompanion<ContentModule> {
  final Value<int> version;
  final Value<String> module;
  final Value<bool> productionReady;
  final Value<int> rowid;
  const ContentModulesCompanion({
    this.version = const Value.absent(),
    this.module = const Value.absent(),
    this.productionReady = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentModulesCompanion.insert({
    required int version,
    required String module,
    required bool productionReady,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       module = Value(module),
       productionReady = Value(productionReady);
  static Insertable<ContentModule> custom({
    Expression<int>? version,
    Expression<String>? module,
    Expression<bool>? productionReady,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (module != null) 'module': module,
      if (productionReady != null) 'production_ready': productionReady,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentModulesCompanion copyWith({
    Value<int>? version,
    Value<String>? module,
    Value<bool>? productionReady,
    Value<int>? rowid,
  }) {
    return ContentModulesCompanion(
      version: version ?? this.version,
      module: module ?? this.module,
      productionReady: productionReady ?? this.productionReady,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (productionReady.present) {
      map['production_ready'] = Variable<bool>(productionReady.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentModulesCompanion(')
          ..write('version: $version, ')
          ..write('module: $module, ')
          ..write('productionReady: $productionReady, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideCategoriesTable extends GuideCategories
    with TableInfo<$GuideCategoriesTable, GuideCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES content_versions (version) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta('displayOrder');
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, id, module, displayOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('module')) {
      context.handle(_moduleMeta, module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(data['display_order']!, _displayOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, id};
  @override
  GuideCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideCategory(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $GuideCategoriesTable createAlias(String alias) {
    return $GuideCategoriesTable(attachedDatabase, alias);
  }
}

class GuideCategory extends DataClass implements Insertable<GuideCategory> {
  final int version;
  final String id;
  final String module;
  final int displayOrder;
  const GuideCategory({
    required this.version,
    required this.id,
    required this.module,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['id'] = Variable<String>(id);
    map['module'] = Variable<String>(module);
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  GuideCategoriesCompanion toCompanion(bool nullToAbsent) {
    return GuideCategoriesCompanion(
      version: Value(version),
      id: Value(id),
      module: Value(module),
      displayOrder: Value(displayOrder),
    );
  }

  factory GuideCategory.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideCategory(
      version: serializer.fromJson<int>(json['version']),
      id: serializer.fromJson<String>(json['id']),
      module: serializer.fromJson<String>(json['module']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'id': serializer.toJson<String>(id),
      'module': serializer.toJson<String>(module),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  GuideCategory copyWith({int? version, String? id, String? module, int? displayOrder}) =>
      GuideCategory(
        version: version ?? this.version,
        id: id ?? this.id,
        module: module ?? this.module,
        displayOrder: displayOrder ?? this.displayOrder,
      );
  GuideCategory copyWithCompanion(GuideCategoriesCompanion data) {
    return GuideCategory(
      version: data.version.present ? data.version.value : this.version,
      id: data.id.present ? data.id.value : this.id,
      module: data.module.present ? data.module.value : this.module,
      displayOrder: data.displayOrder.present ? data.displayOrder.value : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideCategory(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, id, module, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideCategory &&
          other.version == this.version &&
          other.id == this.id &&
          other.module == this.module &&
          other.displayOrder == this.displayOrder);
}

class GuideCategoriesCompanion extends UpdateCompanion<GuideCategory> {
  final Value<int> version;
  final Value<String> id;
  final Value<String> module;
  final Value<int> displayOrder;
  final Value<int> rowid;
  const GuideCategoriesCompanion({
    this.version = const Value.absent(),
    this.id = const Value.absent(),
    this.module = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideCategoriesCompanion.insert({
    required int version,
    required String id,
    required String module,
    required int displayOrder,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       id = Value(id),
       module = Value(module),
       displayOrder = Value(displayOrder);
  static Insertable<GuideCategory> custom({
    Expression<int>? version,
    Expression<String>? id,
    Expression<String>? module,
    Expression<int>? displayOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (id != null) 'id': id,
      if (module != null) 'module': module,
      if (displayOrder != null) 'display_order': displayOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideCategoriesCompanion copyWith({
    Value<int>? version,
    Value<String>? id,
    Value<String>? module,
    Value<int>? displayOrder,
    Value<int>? rowid,
  }) {
    return GuideCategoriesCompanion(
      version: version ?? this.version,
      id: id ?? this.id,
      module: module ?? this.module,
      displayOrder: displayOrder ?? this.displayOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideCategoriesCompanion(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContentItemsTable extends ContentItems with TableInfo<$ContentItemsTable, DbContentItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES content_versions (version) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentMeta = const VerificationMeta('document');
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta('ordinal');
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulingMeta = const VerificationMeta('ruling');
  @override
  late final GeneratedColumn<String> ruling = GeneratedColumn<String>(
    'ruling',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta('verification');
  @override
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arabicOriginalMeta = const VerificationMeta('arabicOriginal');
  @override
  late final GeneratedColumn<String> arabicOriginal = GeneratedColumn<String>(
    'arabic_original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _illustrationMeta = const VerificationMeta('illustration');
  @override
  late final GeneratedColumn<String> illustration = GeneratedColumn<String>(
    'illustration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    id,
    document,
    ordinal,
    category,
    gender,
    step,
    ruling,
    verification,
    arabicOriginal,
    illustration,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbContentItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    } else if (isInserting) {
      context.missing(_documentMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(_ordinalMeta, ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta));
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('step')) {
      context.handle(_stepMeta, step.isAcceptableOrUnknown(data['step']!, _stepMeta));
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('ruling')) {
      context.handle(_rulingMeta, ruling.isAcceptableOrUnknown(data['ruling']!, _rulingMeta));
    } else if (isInserting) {
      context.missing(_rulingMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(data['verification']!, _verificationMeta),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('arabic_original')) {
      context.handle(
        _arabicOriginalMeta,
        arabicOriginal.isAcceptableOrUnknown(data['arabic_original']!, _arabicOriginalMeta),
      );
    }
    if (data.containsKey('illustration')) {
      context.handle(
        _illustrationMeta,
        illustration.isAcceptableOrUnknown(data['illustration']!, _illustrationMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, id};
  @override
  DbContentItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbContentItem(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      step: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}step'])!,
      ruling: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruling'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      arabicOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic_original'],
      ),
      illustration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}illustration'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
    );
  }

  @override
  $ContentItemsTable createAlias(String alias) {
    return $ContentItemsTable(attachedDatabase, alias);
  }
}

class DbContentItem extends DataClass implements Insertable<DbContentItem> {
  final int version;
  final String id;

  /// Package document the item came from: content | washing | shrouding | prayer.
  final String document;
  final int ordinal;
  final String category;
  final String gender;
  final int step;
  final String ruling;
  final String verification;
  final String? arabicOriginal;
  final String? illustration;
  final String? sourceId;
  const DbContentItem({
    required this.version,
    required this.id,
    required this.document,
    required this.ordinal,
    required this.category,
    required this.gender,
    required this.step,
    required this.ruling,
    required this.verification,
    this.arabicOriginal,
    this.illustration,
    this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['id'] = Variable<String>(id);
    map['document'] = Variable<String>(document);
    map['ordinal'] = Variable<int>(ordinal);
    map['category'] = Variable<String>(category);
    map['gender'] = Variable<String>(gender);
    map['step'] = Variable<int>(step);
    map['ruling'] = Variable<String>(ruling);
    map['verification'] = Variable<String>(verification);
    if (!nullToAbsent || arabicOriginal != null) {
      map['arabic_original'] = Variable<String>(arabicOriginal);
    }
    if (!nullToAbsent || illustration != null) {
      map['illustration'] = Variable<String>(illustration);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    return map;
  }

  ContentItemsCompanion toCompanion(bool nullToAbsent) {
    return ContentItemsCompanion(
      version: Value(version),
      id: Value(id),
      document: Value(document),
      ordinal: Value(ordinal),
      category: Value(category),
      gender: Value(gender),
      step: Value(step),
      ruling: Value(ruling),
      verification: Value(verification),
      arabicOriginal: arabicOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(arabicOriginal),
      illustration: illustration == null && nullToAbsent
          ? const Value.absent()
          : Value(illustration),
      sourceId: sourceId == null && nullToAbsent ? const Value.absent() : Value(sourceId),
    );
  }

  factory DbContentItem.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbContentItem(
      version: serializer.fromJson<int>(json['version']),
      id: serializer.fromJson<String>(json['id']),
      document: serializer.fromJson<String>(json['document']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      category: serializer.fromJson<String>(json['category']),
      gender: serializer.fromJson<String>(json['gender']),
      step: serializer.fromJson<int>(json['step']),
      ruling: serializer.fromJson<String>(json['ruling']),
      verification: serializer.fromJson<String>(json['verification']),
      arabicOriginal: serializer.fromJson<String?>(json['arabicOriginal']),
      illustration: serializer.fromJson<String?>(json['illustration']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'id': serializer.toJson<String>(id),
      'document': serializer.toJson<String>(document),
      'ordinal': serializer.toJson<int>(ordinal),
      'category': serializer.toJson<String>(category),
      'gender': serializer.toJson<String>(gender),
      'step': serializer.toJson<int>(step),
      'ruling': serializer.toJson<String>(ruling),
      'verification': serializer.toJson<String>(verification),
      'arabicOriginal': serializer.toJson<String?>(arabicOriginal),
      'illustration': serializer.toJson<String?>(illustration),
      'sourceId': serializer.toJson<String?>(sourceId),
    };
  }

  DbContentItem copyWith({
    int? version,
    String? id,
    String? document,
    int? ordinal,
    String? category,
    String? gender,
    int? step,
    String? ruling,
    String? verification,
    Value<String?> arabicOriginal = const Value.absent(),
    Value<String?> illustration = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
  }) => DbContentItem(
    version: version ?? this.version,
    id: id ?? this.id,
    document: document ?? this.document,
    ordinal: ordinal ?? this.ordinal,
    category: category ?? this.category,
    gender: gender ?? this.gender,
    step: step ?? this.step,
    ruling: ruling ?? this.ruling,
    verification: verification ?? this.verification,
    arabicOriginal: arabicOriginal.present ? arabicOriginal.value : this.arabicOriginal,
    illustration: illustration.present ? illustration.value : this.illustration,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
  );
  DbContentItem copyWithCompanion(ContentItemsCompanion data) {
    return DbContentItem(
      version: data.version.present ? data.version.value : this.version,
      id: data.id.present ? data.id.value : this.id,
      document: data.document.present ? data.document.value : this.document,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      category: data.category.present ? data.category.value : this.category,
      gender: data.gender.present ? data.gender.value : this.gender,
      step: data.step.present ? data.step.value : this.step,
      ruling: data.ruling.present ? data.ruling.value : this.ruling,
      verification: data.verification.present ? data.verification.value : this.verification,
      arabicOriginal: data.arabicOriginal.present ? data.arabicOriginal.value : this.arabicOriginal,
      illustration: data.illustration.present ? data.illustration.value : this.illustration,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbContentItem(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('ordinal: $ordinal, ')
          ..write('category: $category, ')
          ..write('gender: $gender, ')
          ..write('step: $step, ')
          ..write('ruling: $ruling, ')
          ..write('verification: $verification, ')
          ..write('arabicOriginal: $arabicOriginal, ')
          ..write('illustration: $illustration, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    version,
    id,
    document,
    ordinal,
    category,
    gender,
    step,
    ruling,
    verification,
    arabicOriginal,
    illustration,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbContentItem &&
          other.version == this.version &&
          other.id == this.id &&
          other.document == this.document &&
          other.ordinal == this.ordinal &&
          other.category == this.category &&
          other.gender == this.gender &&
          other.step == this.step &&
          other.ruling == this.ruling &&
          other.verification == this.verification &&
          other.arabicOriginal == this.arabicOriginal &&
          other.illustration == this.illustration &&
          other.sourceId == this.sourceId);
}

class ContentItemsCompanion extends UpdateCompanion<DbContentItem> {
  final Value<int> version;
  final Value<String> id;
  final Value<String> document;
  final Value<int> ordinal;
  final Value<String> category;
  final Value<String> gender;
  final Value<int> step;
  final Value<String> ruling;
  final Value<String> verification;
  final Value<String?> arabicOriginal;
  final Value<String?> illustration;
  final Value<String?> sourceId;
  final Value<int> rowid;
  const ContentItemsCompanion({
    this.version = const Value.absent(),
    this.id = const Value.absent(),
    this.document = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.category = const Value.absent(),
    this.gender = const Value.absent(),
    this.step = const Value.absent(),
    this.ruling = const Value.absent(),
    this.verification = const Value.absent(),
    this.arabicOriginal = const Value.absent(),
    this.illustration = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentItemsCompanion.insert({
    required int version,
    required String id,
    required String document,
    required int ordinal,
    required String category,
    required String gender,
    required int step,
    required String ruling,
    required String verification,
    this.arabicOriginal = const Value.absent(),
    this.illustration = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       id = Value(id),
       document = Value(document),
       ordinal = Value(ordinal),
       category = Value(category),
       gender = Value(gender),
       step = Value(step),
       ruling = Value(ruling),
       verification = Value(verification);
  static Insertable<DbContentItem> custom({
    Expression<int>? version,
    Expression<String>? id,
    Expression<String>? document,
    Expression<int>? ordinal,
    Expression<String>? category,
    Expression<String>? gender,
    Expression<int>? step,
    Expression<String>? ruling,
    Expression<String>? verification,
    Expression<String>? arabicOriginal,
    Expression<String>? illustration,
    Expression<String>? sourceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (id != null) 'id': id,
      if (document != null) 'document': document,
      if (ordinal != null) 'ordinal': ordinal,
      if (category != null) 'category': category,
      if (gender != null) 'gender': gender,
      if (step != null) 'step': step,
      if (ruling != null) 'ruling': ruling,
      if (verification != null) 'verification': verification,
      if (arabicOriginal != null) 'arabic_original': arabicOriginal,
      if (illustration != null) 'illustration': illustration,
      if (sourceId != null) 'source_id': sourceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentItemsCompanion copyWith({
    Value<int>? version,
    Value<String>? id,
    Value<String>? document,
    Value<int>? ordinal,
    Value<String>? category,
    Value<String>? gender,
    Value<int>? step,
    Value<String>? ruling,
    Value<String>? verification,
    Value<String?>? arabicOriginal,
    Value<String?>? illustration,
    Value<String?>? sourceId,
    Value<int>? rowid,
  }) {
    return ContentItemsCompanion(
      version: version ?? this.version,
      id: id ?? this.id,
      document: document ?? this.document,
      ordinal: ordinal ?? this.ordinal,
      category: category ?? this.category,
      gender: gender ?? this.gender,
      step: step ?? this.step,
      ruling: ruling ?? this.ruling,
      verification: verification ?? this.verification,
      arabicOriginal: arabicOriginal ?? this.arabicOriginal,
      illustration: illustration ?? this.illustration,
      sourceId: sourceId ?? this.sourceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (ruling.present) {
      map['ruling'] = Variable<String>(ruling.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (arabicOriginal.present) {
      map['arabic_original'] = Variable<String>(arabicOriginal.value);
    }
    if (illustration.present) {
      map['illustration'] = Variable<String>(illustration.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentItemsCompanion(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('document: $document, ')
          ..write('ordinal: $ordinal, ')
          ..write('category: $category, ')
          ..write('gender: $gender, ')
          ..write('step: $step, ')
          ..write('ruling: $ruling, ')
          ..write('verification: $verification, ')
          ..write('arabicOriginal: $arabicOriginal, ')
          ..write('illustration: $illustration, ')
          ..write('sourceId: $sourceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemTranslationsTable extends ItemTranslations
    with TableInfo<$ItemTranslationsTable, ItemTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta('language');
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta('explanation');
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta('translation');
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precautionsMeta = const VerificationMeta('precautions');
  @override
  late final GeneratedColumn<String> precautions = GeneratedColumn<String>(
    'precautions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    itemId,
    language,
    title,
    explanation,
    translation,
    precautions,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta, itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(data['explanation']!, _explanationMeta),
      );
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(data['translation']!, _translationMeta),
      );
    }
    if (data.containsKey('precautions')) {
      context.handle(
        _precautionsMeta,
        precautions.isAcceptableOrUnknown(data['precautions']!, _precautionsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, itemId, language};
  @override
  ItemTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemTranslation(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      ),
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      precautions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}precautions'],
      ),
    );
  }

  @override
  $ItemTranslationsTable createAlias(String alias) {
    return $ItemTranslationsTable(attachedDatabase, alias);
  }
}

class ItemTranslation extends DataClass implements Insertable<ItemTranslation> {
  final int version;
  final String itemId;
  final String language;
  final String? title;
  final String? explanation;
  final String? translation;
  final String? precautions;
  const ItemTranslation({
    required this.version,
    required this.itemId,
    required this.language,
    this.title,
    this.explanation,
    this.translation,
    this.precautions,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['item_id'] = Variable<String>(itemId);
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || explanation != null) {
      map['explanation'] = Variable<String>(explanation);
    }
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    if (!nullToAbsent || precautions != null) {
      map['precautions'] = Variable<String>(precautions);
    }
    return map;
  }

  ItemTranslationsCompanion toCompanion(bool nullToAbsent) {
    return ItemTranslationsCompanion(
      version: Value(version),
      itemId: Value(itemId),
      language: Value(language),
      title: title == null && nullToAbsent ? const Value.absent() : Value(title),
      explanation: explanation == null && nullToAbsent ? const Value.absent() : Value(explanation),
      translation: translation == null && nullToAbsent ? const Value.absent() : Value(translation),
      precautions: precautions == null && nullToAbsent ? const Value.absent() : Value(precautions),
    );
  }

  factory ItemTranslation.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemTranslation(
      version: serializer.fromJson<int>(json['version']),
      itemId: serializer.fromJson<String>(json['itemId']),
      language: serializer.fromJson<String>(json['language']),
      title: serializer.fromJson<String?>(json['title']),
      explanation: serializer.fromJson<String?>(json['explanation']),
      translation: serializer.fromJson<String?>(json['translation']),
      precautions: serializer.fromJson<String?>(json['precautions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'itemId': serializer.toJson<String>(itemId),
      'language': serializer.toJson<String>(language),
      'title': serializer.toJson<String?>(title),
      'explanation': serializer.toJson<String?>(explanation),
      'translation': serializer.toJson<String?>(translation),
      'precautions': serializer.toJson<String?>(precautions),
    };
  }

  ItemTranslation copyWith({
    int? version,
    String? itemId,
    String? language,
    Value<String?> title = const Value.absent(),
    Value<String?> explanation = const Value.absent(),
    Value<String?> translation = const Value.absent(),
    Value<String?> precautions = const Value.absent(),
  }) => ItemTranslation(
    version: version ?? this.version,
    itemId: itemId ?? this.itemId,
    language: language ?? this.language,
    title: title.present ? title.value : this.title,
    explanation: explanation.present ? explanation.value : this.explanation,
    translation: translation.present ? translation.value : this.translation,
    precautions: precautions.present ? precautions.value : this.precautions,
  );
  ItemTranslation copyWithCompanion(ItemTranslationsCompanion data) {
    return ItemTranslation(
      version: data.version.present ? data.version.value : this.version,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      language: data.language.present ? data.language.value : this.language,
      title: data.title.present ? data.title.value : this.title,
      explanation: data.explanation.present ? data.explanation.value : this.explanation,
      translation: data.translation.present ? data.translation.value : this.translation,
      precautions: data.precautions.present ? data.precautions.value : this.precautions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemTranslation(')
          ..write('version: $version, ')
          ..write('itemId: $itemId, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('explanation: $explanation, ')
          ..write('translation: $translation, ')
          ..write('precautions: $precautions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(version, itemId, language, title, explanation, translation, precautions);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemTranslation &&
          other.version == this.version &&
          other.itemId == this.itemId &&
          other.language == this.language &&
          other.title == this.title &&
          other.explanation == this.explanation &&
          other.translation == this.translation &&
          other.precautions == this.precautions);
}

class ItemTranslationsCompanion extends UpdateCompanion<ItemTranslation> {
  final Value<int> version;
  final Value<String> itemId;
  final Value<String> language;
  final Value<String?> title;
  final Value<String?> explanation;
  final Value<String?> translation;
  final Value<String?> precautions;
  final Value<int> rowid;
  const ItemTranslationsCompanion({
    this.version = const Value.absent(),
    this.itemId = const Value.absent(),
    this.language = const Value.absent(),
    this.title = const Value.absent(),
    this.explanation = const Value.absent(),
    this.translation = const Value.absent(),
    this.precautions = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemTranslationsCompanion.insert({
    required int version,
    required String itemId,
    required String language,
    this.title = const Value.absent(),
    this.explanation = const Value.absent(),
    this.translation = const Value.absent(),
    this.precautions = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       itemId = Value(itemId),
       language = Value(language);
  static Insertable<ItemTranslation> custom({
    Expression<int>? version,
    Expression<String>? itemId,
    Expression<String>? language,
    Expression<String>? title,
    Expression<String>? explanation,
    Expression<String>? translation,
    Expression<String>? precautions,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (itemId != null) 'item_id': itemId,
      if (language != null) 'language': language,
      if (title != null) 'title': title,
      if (explanation != null) 'explanation': explanation,
      if (translation != null) 'translation': translation,
      if (precautions != null) 'precautions': precautions,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemTranslationsCompanion copyWith({
    Value<int>? version,
    Value<String>? itemId,
    Value<String>? language,
    Value<String?>? title,
    Value<String?>? explanation,
    Value<String?>? translation,
    Value<String?>? precautions,
    Value<int>? rowid,
  }) {
    return ItemTranslationsCompanion(
      version: version ?? this.version,
      itemId: itemId ?? this.itemId,
      language: language ?? this.language,
      title: title ?? this.title,
      explanation: explanation ?? this.explanation,
      translation: translation ?? this.translation,
      precautions: precautions ?? this.precautions,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (precautions.present) {
      map['precautions'] = Variable<String>(precautions.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemTranslationsCompanion(')
          ..write('version: $version, ')
          ..write('itemId: $itemId, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('explanation: $explanation, ')
          ..write('translation: $translation, ')
          ..write('precautions: $precautions, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemReferencesTable extends ItemReferences
    with TableInfo<$ItemReferencesTable, ItemReference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemReferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta('ordinal');
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceJsonMeta = const VerificationMeta('sourceJson');
  @override
  late final GeneratedColumn<String> sourceJson = GeneratedColumn<String>(
    'source_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailJsonMeta = const VerificationMeta('detailJson');
  @override
  late final GeneratedColumn<String> detailJson = GeneratedColumn<String>(
    'detail_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, itemId, ordinal, sourceJson, detailJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemReference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta, itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(_ordinalMeta, ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta));
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('source_json')) {
      context.handle(
        _sourceJsonMeta,
        sourceJson.isAcceptableOrUnknown(data['source_json']!, _sourceJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceJsonMeta);
    }
    if (data.containsKey('detail_json')) {
      context.handle(
        _detailJsonMeta,
        detailJson.isAcceptableOrUnknown(data['detail_json']!, _detailJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_detailJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, itemId, ordinal};
  @override
  ItemReference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemReference(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      sourceJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_json'],
      )!,
      detailJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail_json'],
      )!,
    );
  }

  @override
  $ItemReferencesTable createAlias(String alias) {
    return $ItemReferencesTable(attachedDatabase, alias);
  }
}

class ItemReference extends DataClass implements Insertable<ItemReference> {
  final int version;
  final String itemId;
  final int ordinal;
  final String sourceJson;
  final String detailJson;
  const ItemReference({
    required this.version,
    required this.itemId,
    required this.ordinal,
    required this.sourceJson,
    required this.detailJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['item_id'] = Variable<String>(itemId);
    map['ordinal'] = Variable<int>(ordinal);
    map['source_json'] = Variable<String>(sourceJson);
    map['detail_json'] = Variable<String>(detailJson);
    return map;
  }

  ItemReferencesCompanion toCompanion(bool nullToAbsent) {
    return ItemReferencesCompanion(
      version: Value(version),
      itemId: Value(itemId),
      ordinal: Value(ordinal),
      sourceJson: Value(sourceJson),
      detailJson: Value(detailJson),
    );
  }

  factory ItemReference.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemReference(
      version: serializer.fromJson<int>(json['version']),
      itemId: serializer.fromJson<String>(json['itemId']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      sourceJson: serializer.fromJson<String>(json['sourceJson']),
      detailJson: serializer.fromJson<String>(json['detailJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'itemId': serializer.toJson<String>(itemId),
      'ordinal': serializer.toJson<int>(ordinal),
      'sourceJson': serializer.toJson<String>(sourceJson),
      'detailJson': serializer.toJson<String>(detailJson),
    };
  }

  ItemReference copyWith({
    int? version,
    String? itemId,
    int? ordinal,
    String? sourceJson,
    String? detailJson,
  }) => ItemReference(
    version: version ?? this.version,
    itemId: itemId ?? this.itemId,
    ordinal: ordinal ?? this.ordinal,
    sourceJson: sourceJson ?? this.sourceJson,
    detailJson: detailJson ?? this.detailJson,
  );
  ItemReference copyWithCompanion(ItemReferencesCompanion data) {
    return ItemReference(
      version: data.version.present ? data.version.value : this.version,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      sourceJson: data.sourceJson.present ? data.sourceJson.value : this.sourceJson,
      detailJson: data.detailJson.present ? data.detailJson.value : this.detailJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemReference(')
          ..write('version: $version, ')
          ..write('itemId: $itemId, ')
          ..write('ordinal: $ordinal, ')
          ..write('sourceJson: $sourceJson, ')
          ..write('detailJson: $detailJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, itemId, ordinal, sourceJson, detailJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemReference &&
          other.version == this.version &&
          other.itemId == this.itemId &&
          other.ordinal == this.ordinal &&
          other.sourceJson == this.sourceJson &&
          other.detailJson == this.detailJson);
}

class ItemReferencesCompanion extends UpdateCompanion<ItemReference> {
  final Value<int> version;
  final Value<String> itemId;
  final Value<int> ordinal;
  final Value<String> sourceJson;
  final Value<String> detailJson;
  final Value<int> rowid;
  const ItemReferencesCompanion({
    this.version = const Value.absent(),
    this.itemId = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.sourceJson = const Value.absent(),
    this.detailJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemReferencesCompanion.insert({
    required int version,
    required String itemId,
    required int ordinal,
    required String sourceJson,
    required String detailJson,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       itemId = Value(itemId),
       ordinal = Value(ordinal),
       sourceJson = Value(sourceJson),
       detailJson = Value(detailJson);
  static Insertable<ItemReference> custom({
    Expression<int>? version,
    Expression<String>? itemId,
    Expression<int>? ordinal,
    Expression<String>? sourceJson,
    Expression<String>? detailJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (itemId != null) 'item_id': itemId,
      if (ordinal != null) 'ordinal': ordinal,
      if (sourceJson != null) 'source_json': sourceJson,
      if (detailJson != null) 'detail_json': detailJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemReferencesCompanion copyWith({
    Value<int>? version,
    Value<String>? itemId,
    Value<int>? ordinal,
    Value<String>? sourceJson,
    Value<String>? detailJson,
    Value<int>? rowid,
  }) {
    return ItemReferencesCompanion(
      version: version ?? this.version,
      itemId: itemId ?? this.itemId,
      ordinal: ordinal ?? this.ordinal,
      sourceJson: sourceJson ?? this.sourceJson,
      detailJson: detailJson ?? this.detailJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (sourceJson.present) {
      map['source_json'] = Variable<String>(sourceJson.value);
    }
    if (detailJson.present) {
      map['detail_json'] = Variable<String>(detailJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemReferencesCompanion(')
          ..write('version: $version, ')
          ..write('itemId: $itemId, ')
          ..write('ordinal: $ordinal, ')
          ..write('sourceJson: $sourceJson, ')
          ..write('detailJson: $detailJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EquipmentItemsTable extends EquipmentItems
    with TableInfo<$EquipmentItemsTable, DbEquipmentItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EquipmentItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES content_versions (version) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordinalMeta = const VerificationMeta('ordinal');
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
    'ordinal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classificationMeta = const VerificationMeta('classification');
  @override
  late final GeneratedColumn<String> classification = GeneratedColumn<String>(
    'classification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rulingMeta = const VerificationMeta('ruling');
  @override
  late final GeneratedColumn<String> ruling = GeneratedColumn<String>(
    'ruling',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta('verification');
  @override
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _illustrationMeta = const VerificationMeta('illustration');
  @override
  late final GeneratedColumn<String> illustration = GeneratedColumn<String>(
    'illustration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameJsonMeta = const VerificationMeta('nameJson');
  @override
  late final GeneratedColumn<String> nameJson = GeneratedColumn<String>(
    'name_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionJsonMeta = const VerificationMeta('descriptionJson');
  @override
  late final GeneratedColumn<String> descriptionJson = GeneratedColumn<String>(
    'description_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    version,
    id,
    module,
    ordinal,
    icon,
    classification,
    ruling,
    verification,
    gender,
    kind,
    quantity,
    illustration,
    sourceId,
    nameJson,
    descriptionJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'equipment_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbEquipmentItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('module')) {
      context.handle(_moduleMeta, module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(_ordinalMeta, ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta));
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(_iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('classification')) {
      context.handle(
        _classificationMeta,
        classification.isAcceptableOrUnknown(data['classification']!, _classificationMeta),
      );
    } else if (isInserting) {
      context.missing(_classificationMeta);
    }
    if (data.containsKey('ruling')) {
      context.handle(_rulingMeta, ruling.isAcceptableOrUnknown(data['ruling']!, _rulingMeta));
    } else if (isInserting) {
      context.missing(_rulingMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(data['verification']!, _verificationMeta),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('illustration')) {
      context.handle(
        _illustrationMeta,
        illustration.isAcceptableOrUnknown(data['illustration']!, _illustrationMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('name_json')) {
      context.handle(
        _nameJsonMeta,
        nameJson.isAcceptableOrUnknown(data['name_json']!, _nameJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_nameJsonMeta);
    }
    if (data.containsKey('description_json')) {
      context.handle(
        _descriptionJsonMeta,
        descriptionJson.isAcceptableOrUnknown(data['description_json']!, _descriptionJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_descriptionJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, id};
  @override
  DbEquipmentItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbEquipmentItem(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      ordinal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordinal'],
      )!,
      icon: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      classification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}classification'],
      )!,
      ruling: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruling'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      ),
      illustration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}illustration'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      nameJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_json'],
      )!,
      descriptionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_json'],
      )!,
    );
  }

  @override
  $EquipmentItemsTable createAlias(String alias) {
    return $EquipmentItemsTable(attachedDatabase, alias);
  }
}

class DbEquipmentItem extends DataClass implements Insertable<DbEquipmentItem> {
  final int version;
  final String id;
  final String module;
  final int ordinal;
  final String icon;
  final String classification;
  final String ruling;
  final String verification;
  final String gender;
  final String kind;
  final int? quantity;
  final String? illustration;
  final String? sourceId;
  final String nameJson;
  final String descriptionJson;
  const DbEquipmentItem({
    required this.version,
    required this.id,
    required this.module,
    required this.ordinal,
    required this.icon,
    required this.classification,
    required this.ruling,
    required this.verification,
    required this.gender,
    required this.kind,
    this.quantity,
    this.illustration,
    this.sourceId,
    required this.nameJson,
    required this.descriptionJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['id'] = Variable<String>(id);
    map['module'] = Variable<String>(module);
    map['ordinal'] = Variable<int>(ordinal);
    map['icon'] = Variable<String>(icon);
    map['classification'] = Variable<String>(classification);
    map['ruling'] = Variable<String>(ruling);
    map['verification'] = Variable<String>(verification);
    map['gender'] = Variable<String>(gender);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<int>(quantity);
    }
    if (!nullToAbsent || illustration != null) {
      map['illustration'] = Variable<String>(illustration);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['name_json'] = Variable<String>(nameJson);
    map['description_json'] = Variable<String>(descriptionJson);
    return map;
  }

  EquipmentItemsCompanion toCompanion(bool nullToAbsent) {
    return EquipmentItemsCompanion(
      version: Value(version),
      id: Value(id),
      module: Value(module),
      ordinal: Value(ordinal),
      icon: Value(icon),
      classification: Value(classification),
      ruling: Value(ruling),
      verification: Value(verification),
      gender: Value(gender),
      kind: Value(kind),
      quantity: quantity == null && nullToAbsent ? const Value.absent() : Value(quantity),
      illustration: illustration == null && nullToAbsent
          ? const Value.absent()
          : Value(illustration),
      sourceId: sourceId == null && nullToAbsent ? const Value.absent() : Value(sourceId),
      nameJson: Value(nameJson),
      descriptionJson: Value(descriptionJson),
    );
  }

  factory DbEquipmentItem.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbEquipmentItem(
      version: serializer.fromJson<int>(json['version']),
      id: serializer.fromJson<String>(json['id']),
      module: serializer.fromJson<String>(json['module']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
      icon: serializer.fromJson<String>(json['icon']),
      classification: serializer.fromJson<String>(json['classification']),
      ruling: serializer.fromJson<String>(json['ruling']),
      verification: serializer.fromJson<String>(json['verification']),
      gender: serializer.fromJson<String>(json['gender']),
      kind: serializer.fromJson<String>(json['kind']),
      quantity: serializer.fromJson<int?>(json['quantity']),
      illustration: serializer.fromJson<String?>(json['illustration']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      nameJson: serializer.fromJson<String>(json['nameJson']),
      descriptionJson: serializer.fromJson<String>(json['descriptionJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'id': serializer.toJson<String>(id),
      'module': serializer.toJson<String>(module),
      'ordinal': serializer.toJson<int>(ordinal),
      'icon': serializer.toJson<String>(icon),
      'classification': serializer.toJson<String>(classification),
      'ruling': serializer.toJson<String>(ruling),
      'verification': serializer.toJson<String>(verification),
      'gender': serializer.toJson<String>(gender),
      'kind': serializer.toJson<String>(kind),
      'quantity': serializer.toJson<int?>(quantity),
      'illustration': serializer.toJson<String?>(illustration),
      'sourceId': serializer.toJson<String?>(sourceId),
      'nameJson': serializer.toJson<String>(nameJson),
      'descriptionJson': serializer.toJson<String>(descriptionJson),
    };
  }

  DbEquipmentItem copyWith({
    int? version,
    String? id,
    String? module,
    int? ordinal,
    String? icon,
    String? classification,
    String? ruling,
    String? verification,
    String? gender,
    String? kind,
    Value<int?> quantity = const Value.absent(),
    Value<String?> illustration = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    String? nameJson,
    String? descriptionJson,
  }) => DbEquipmentItem(
    version: version ?? this.version,
    id: id ?? this.id,
    module: module ?? this.module,
    ordinal: ordinal ?? this.ordinal,
    icon: icon ?? this.icon,
    classification: classification ?? this.classification,
    ruling: ruling ?? this.ruling,
    verification: verification ?? this.verification,
    gender: gender ?? this.gender,
    kind: kind ?? this.kind,
    quantity: quantity.present ? quantity.value : this.quantity,
    illustration: illustration.present ? illustration.value : this.illustration,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    nameJson: nameJson ?? this.nameJson,
    descriptionJson: descriptionJson ?? this.descriptionJson,
  );
  DbEquipmentItem copyWithCompanion(EquipmentItemsCompanion data) {
    return DbEquipmentItem(
      version: data.version.present ? data.version.value : this.version,
      id: data.id.present ? data.id.value : this.id,
      module: data.module.present ? data.module.value : this.module,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
      icon: data.icon.present ? data.icon.value : this.icon,
      classification: data.classification.present ? data.classification.value : this.classification,
      ruling: data.ruling.present ? data.ruling.value : this.ruling,
      verification: data.verification.present ? data.verification.value : this.verification,
      gender: data.gender.present ? data.gender.value : this.gender,
      kind: data.kind.present ? data.kind.value : this.kind,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      illustration: data.illustration.present ? data.illustration.value : this.illustration,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      nameJson: data.nameJson.present ? data.nameJson.value : this.nameJson,
      descriptionJson: data.descriptionJson.present
          ? data.descriptionJson.value
          : this.descriptionJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbEquipmentItem(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('ordinal: $ordinal, ')
          ..write('icon: $icon, ')
          ..write('classification: $classification, ')
          ..write('ruling: $ruling, ')
          ..write('verification: $verification, ')
          ..write('gender: $gender, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('illustration: $illustration, ')
          ..write('sourceId: $sourceId, ')
          ..write('nameJson: $nameJson, ')
          ..write('descriptionJson: $descriptionJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    version,
    id,
    module,
    ordinal,
    icon,
    classification,
    ruling,
    verification,
    gender,
    kind,
    quantity,
    illustration,
    sourceId,
    nameJson,
    descriptionJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbEquipmentItem &&
          other.version == this.version &&
          other.id == this.id &&
          other.module == this.module &&
          other.ordinal == this.ordinal &&
          other.icon == this.icon &&
          other.classification == this.classification &&
          other.ruling == this.ruling &&
          other.verification == this.verification &&
          other.gender == this.gender &&
          other.kind == this.kind &&
          other.quantity == this.quantity &&
          other.illustration == this.illustration &&
          other.sourceId == this.sourceId &&
          other.nameJson == this.nameJson &&
          other.descriptionJson == this.descriptionJson);
}

class EquipmentItemsCompanion extends UpdateCompanion<DbEquipmentItem> {
  final Value<int> version;
  final Value<String> id;
  final Value<String> module;
  final Value<int> ordinal;
  final Value<String> icon;
  final Value<String> classification;
  final Value<String> ruling;
  final Value<String> verification;
  final Value<String> gender;
  final Value<String> kind;
  final Value<int?> quantity;
  final Value<String?> illustration;
  final Value<String?> sourceId;
  final Value<String> nameJson;
  final Value<String> descriptionJson;
  final Value<int> rowid;
  const EquipmentItemsCompanion({
    this.version = const Value.absent(),
    this.id = const Value.absent(),
    this.module = const Value.absent(),
    this.ordinal = const Value.absent(),
    this.icon = const Value.absent(),
    this.classification = const Value.absent(),
    this.ruling = const Value.absent(),
    this.verification = const Value.absent(),
    this.gender = const Value.absent(),
    this.kind = const Value.absent(),
    this.quantity = const Value.absent(),
    this.illustration = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.nameJson = const Value.absent(),
    this.descriptionJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EquipmentItemsCompanion.insert({
    required int version,
    required String id,
    required String module,
    required int ordinal,
    required String icon,
    required String classification,
    required String ruling,
    required String verification,
    required String gender,
    required String kind,
    this.quantity = const Value.absent(),
    this.illustration = const Value.absent(),
    this.sourceId = const Value.absent(),
    required String nameJson,
    required String descriptionJson,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       id = Value(id),
       module = Value(module),
       ordinal = Value(ordinal),
       icon = Value(icon),
       classification = Value(classification),
       ruling = Value(ruling),
       verification = Value(verification),
       gender = Value(gender),
       kind = Value(kind),
       nameJson = Value(nameJson),
       descriptionJson = Value(descriptionJson);
  static Insertable<DbEquipmentItem> custom({
    Expression<int>? version,
    Expression<String>? id,
    Expression<String>? module,
    Expression<int>? ordinal,
    Expression<String>? icon,
    Expression<String>? classification,
    Expression<String>? ruling,
    Expression<String>? verification,
    Expression<String>? gender,
    Expression<String>? kind,
    Expression<int>? quantity,
    Expression<String>? illustration,
    Expression<String>? sourceId,
    Expression<String>? nameJson,
    Expression<String>? descriptionJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (id != null) 'id': id,
      if (module != null) 'module': module,
      if (ordinal != null) 'ordinal': ordinal,
      if (icon != null) 'icon': icon,
      if (classification != null) 'classification': classification,
      if (ruling != null) 'ruling': ruling,
      if (verification != null) 'verification': verification,
      if (gender != null) 'gender': gender,
      if (kind != null) 'kind': kind,
      if (quantity != null) 'quantity': quantity,
      if (illustration != null) 'illustration': illustration,
      if (sourceId != null) 'source_id': sourceId,
      if (nameJson != null) 'name_json': nameJson,
      if (descriptionJson != null) 'description_json': descriptionJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EquipmentItemsCompanion copyWith({
    Value<int>? version,
    Value<String>? id,
    Value<String>? module,
    Value<int>? ordinal,
    Value<String>? icon,
    Value<String>? classification,
    Value<String>? ruling,
    Value<String>? verification,
    Value<String>? gender,
    Value<String>? kind,
    Value<int?>? quantity,
    Value<String?>? illustration,
    Value<String?>? sourceId,
    Value<String>? nameJson,
    Value<String>? descriptionJson,
    Value<int>? rowid,
  }) {
    return EquipmentItemsCompanion(
      version: version ?? this.version,
      id: id ?? this.id,
      module: module ?? this.module,
      ordinal: ordinal ?? this.ordinal,
      icon: icon ?? this.icon,
      classification: classification ?? this.classification,
      ruling: ruling ?? this.ruling,
      verification: verification ?? this.verification,
      gender: gender ?? this.gender,
      kind: kind ?? this.kind,
      quantity: quantity ?? this.quantity,
      illustration: illustration ?? this.illustration,
      sourceId: sourceId ?? this.sourceId,
      nameJson: nameJson ?? this.nameJson,
      descriptionJson: descriptionJson ?? this.descriptionJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (classification.present) {
      map['classification'] = Variable<String>(classification.value);
    }
    if (ruling.present) {
      map['ruling'] = Variable<String>(ruling.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (illustration.present) {
      map['illustration'] = Variable<String>(illustration.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (nameJson.present) {
      map['name_json'] = Variable<String>(nameJson.value);
    }
    if (descriptionJson.present) {
      map['description_json'] = Variable<String>(descriptionJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EquipmentItemsCompanion(')
          ..write('version: $version, ')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('ordinal: $ordinal, ')
          ..write('icon: $icon, ')
          ..write('classification: $classification, ')
          ..write('ruling: $ruling, ')
          ..write('verification: $verification, ')
          ..write('gender: $gender, ')
          ..write('kind: $kind, ')
          ..write('quantity: $quantity, ')
          ..write('illustration: $illustration, ')
          ..write('sourceId: $sourceId, ')
          ..write('nameJson: $nameJson, ')
          ..write('descriptionJson: $descriptionJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaAssetsTable extends MediaAssets with TableInfo<$MediaAssetsTable, MediaAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES content_versions (version) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta('assetId');
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta('localPath');
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [version, assetId, sha256, size, localPath];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(_assetIdMeta, assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta));
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta, sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('size')) {
      context.handle(_sizeMeta, size.isAcceptableOrUnknown(data['size']!, _sizeMeta));
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {version, assetId};
  @override
  MediaAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAsset(
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      size: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size'])!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
    );
  }

  @override
  $MediaAssetsTable createAlias(String alias) {
    return $MediaAssetsTable(attachedDatabase, alias);
  }
}

class MediaAsset extends DataClass implements Insertable<MediaAsset> {
  final int version;
  final String assetId;
  final String sha256;
  final int size;
  final String localPath;
  const MediaAsset({
    required this.version,
    required this.assetId,
    required this.sha256,
    required this.size,
    required this.localPath,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['version'] = Variable<int>(version);
    map['asset_id'] = Variable<String>(assetId);
    map['sha256'] = Variable<String>(sha256);
    map['size'] = Variable<int>(size);
    map['local_path'] = Variable<String>(localPath);
    return map;
  }

  MediaAssetsCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetsCompanion(
      version: Value(version),
      assetId: Value(assetId),
      sha256: Value(sha256),
      size: Value(size),
      localPath: Value(localPath),
    );
  }

  factory MediaAsset.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAsset(
      version: serializer.fromJson<int>(json['version']),
      assetId: serializer.fromJson<String>(json['assetId']),
      sha256: serializer.fromJson<String>(json['sha256']),
      size: serializer.fromJson<int>(json['size']),
      localPath: serializer.fromJson<String>(json['localPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'version': serializer.toJson<int>(version),
      'assetId': serializer.toJson<String>(assetId),
      'sha256': serializer.toJson<String>(sha256),
      'size': serializer.toJson<int>(size),
      'localPath': serializer.toJson<String>(localPath),
    };
  }

  MediaAsset copyWith({
    int? version,
    String? assetId,
    String? sha256,
    int? size,
    String? localPath,
  }) => MediaAsset(
    version: version ?? this.version,
    assetId: assetId ?? this.assetId,
    sha256: sha256 ?? this.sha256,
    size: size ?? this.size,
    localPath: localPath ?? this.localPath,
  );
  MediaAsset copyWithCompanion(MediaAssetsCompanion data) {
    return MediaAsset(
      version: data.version.present ? data.version.value : this.version,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      size: data.size.present ? data.size.value : this.size,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAsset(')
          ..write('version: $version, ')
          ..write('assetId: $assetId, ')
          ..write('sha256: $sha256, ')
          ..write('size: $size, ')
          ..write('localPath: $localPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(version, assetId, sha256, size, localPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAsset &&
          other.version == this.version &&
          other.assetId == this.assetId &&
          other.sha256 == this.sha256 &&
          other.size == this.size &&
          other.localPath == this.localPath);
}

class MediaAssetsCompanion extends UpdateCompanion<MediaAsset> {
  final Value<int> version;
  final Value<String> assetId;
  final Value<String> sha256;
  final Value<int> size;
  final Value<String> localPath;
  final Value<int> rowid;
  const MediaAssetsCompanion({
    this.version = const Value.absent(),
    this.assetId = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.size = const Value.absent(),
    this.localPath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetsCompanion.insert({
    required int version,
    required String assetId,
    required String sha256,
    required int size,
    required String localPath,
    this.rowid = const Value.absent(),
  }) : version = Value(version),
       assetId = Value(assetId),
       sha256 = Value(sha256),
       size = Value(size),
       localPath = Value(localPath);
  static Insertable<MediaAsset> custom({
    Expression<int>? version,
    Expression<String>? assetId,
    Expression<String>? sha256,
    Expression<int>? size,
    Expression<String>? localPath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (version != null) 'version': version,
      if (assetId != null) 'asset_id': assetId,
      if (sha256 != null) 'sha256': sha256,
      if (size != null) 'size': size,
      if (localPath != null) 'local_path': localPath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetsCompanion copyWith({
    Value<int>? version,
    Value<String>? assetId,
    Value<String>? sha256,
    Value<int>? size,
    Value<String>? localPath,
    Value<int>? rowid,
  }) {
    return MediaAssetsCompanion(
      version: version ?? this.version,
      assetId: assetId ?? this.assetId,
      sha256: sha256 ?? this.sha256,
      size: size ?? this.size,
      localPath: localPath ?? this.localPath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetsCompanion(')
          ..write('version: $version, ')
          ..write('assetId: $assetId, ')
          ..write('sha256: $sha256, ')
          ..write('size: $size, ')
          ..write('localPath: $localPath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideProgressEntriesTable extends GuideProgressEntries
    with TableInfo<$GuideProgressEntriesTable, GuideProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta('stepIndex');
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<String> stepId = GeneratedColumn<String>(
    'step_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [module, gender, stepIndex, stepId, completed, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_progress_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideProgressEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('module')) {
      context.handle(_moduleMeta, module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('step_index')) {
      context.handle(
        _stepIndexMeta,
        stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIndexMeta);
    }
    if (data.containsKey('step_id')) {
      context.handle(_stepIdMeta, stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta));
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {module, gender};
  @override
  GuideProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideProgressEntry(
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      stepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_index'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_id'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $GuideProgressEntriesTable createAlias(String alias) {
    return $GuideProgressEntriesTable(attachedDatabase, alias);
  }
}

class GuideProgressEntry extends DataClass implements Insertable<GuideProgressEntry> {
  final String module;
  final String gender;
  final int stepIndex;
  final String? stepId;
  final bool completed;
  final DateTime updatedAt;
  const GuideProgressEntry({
    required this.module,
    required this.gender,
    required this.stepIndex,
    this.stepId,
    required this.completed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['module'] = Variable<String>(module);
    map['gender'] = Variable<String>(gender);
    map['step_index'] = Variable<int>(stepIndex);
    if (!nullToAbsent || stepId != null) {
      map['step_id'] = Variable<String>(stepId);
    }
    map['completed'] = Variable<bool>(completed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  GuideProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return GuideProgressEntriesCompanion(
      module: Value(module),
      gender: Value(gender),
      stepIndex: Value(stepIndex),
      stepId: stepId == null && nullToAbsent ? const Value.absent() : Value(stepId),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }

  factory GuideProgressEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideProgressEntry(
      module: serializer.fromJson<String>(json['module']),
      gender: serializer.fromJson<String>(json['gender']),
      stepIndex: serializer.fromJson<int>(json['stepIndex']),
      stepId: serializer.fromJson<String?>(json['stepId']),
      completed: serializer.fromJson<bool>(json['completed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'module': serializer.toJson<String>(module),
      'gender': serializer.toJson<String>(gender),
      'stepIndex': serializer.toJson<int>(stepIndex),
      'stepId': serializer.toJson<String?>(stepId),
      'completed': serializer.toJson<bool>(completed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  GuideProgressEntry copyWith({
    String? module,
    String? gender,
    int? stepIndex,
    Value<String?> stepId = const Value.absent(),
    bool? completed,
    DateTime? updatedAt,
  }) => GuideProgressEntry(
    module: module ?? this.module,
    gender: gender ?? this.gender,
    stepIndex: stepIndex ?? this.stepIndex,
    stepId: stepId.present ? stepId.value : this.stepId,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  GuideProgressEntry copyWithCompanion(GuideProgressEntriesCompanion data) {
    return GuideProgressEntry(
      module: data.module.present ? data.module.value : this.module,
      gender: data.gender.present ? data.gender.value : this.gender,
      stepIndex: data.stepIndex.present ? data.stepIndex.value : this.stepIndex,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      completed: data.completed.present ? data.completed.value : this.completed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideProgressEntry(')
          ..write('module: $module, ')
          ..write('gender: $gender, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('stepId: $stepId, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(module, gender, stepIndex, stepId, completed, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideProgressEntry &&
          other.module == this.module &&
          other.gender == this.gender &&
          other.stepIndex == this.stepIndex &&
          other.stepId == this.stepId &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt);
}

class GuideProgressEntriesCompanion extends UpdateCompanion<GuideProgressEntry> {
  final Value<String> module;
  final Value<String> gender;
  final Value<int> stepIndex;
  final Value<String?> stepId;
  final Value<bool> completed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const GuideProgressEntriesCompanion({
    this.module = const Value.absent(),
    this.gender = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.stepId = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideProgressEntriesCompanion.insert({
    required String module,
    required String gender,
    required int stepIndex,
    this.stepId = const Value.absent(),
    this.completed = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : module = Value(module),
       gender = Value(gender),
       stepIndex = Value(stepIndex),
       updatedAt = Value(updatedAt);
  static Insertable<GuideProgressEntry> custom({
    Expression<String>? module,
    Expression<String>? gender,
    Expression<int>? stepIndex,
    Expression<String>? stepId,
    Expression<bool>? completed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (module != null) 'module': module,
      if (gender != null) 'gender': gender,
      if (stepIndex != null) 'step_index': stepIndex,
      if (stepId != null) 'step_id': stepId,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideProgressEntriesCompanion copyWith({
    Value<String>? module,
    Value<String>? gender,
    Value<int>? stepIndex,
    Value<String?>? stepId,
    Value<bool>? completed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return GuideProgressEntriesCompanion(
      module: module ?? this.module,
      gender: gender ?? this.gender,
      stepIndex: stepIndex ?? this.stepIndex,
      stepId: stepId ?? this.stepId,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<String>(stepId.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideProgressEntriesCompanion(')
          ..write('module: $module, ')
          ..write('gender: $gender, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('stepId: $stepId, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistEntriesTable extends ChecklistEntries
    with TableInfo<$ChecklistEntriesTable, ChecklistEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [module, gender, itemId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('module')) {
      context.handle(_moduleMeta, module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta, gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta, itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {module, gender, itemId};
  @override
  ChecklistEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistEntry(
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
    );
  }

  @override
  $ChecklistEntriesTable createAlias(String alias) {
    return $ChecklistEntriesTable(attachedDatabase, alias);
  }
}

class ChecklistEntry extends DataClass implements Insertable<ChecklistEntry> {
  final String module;
  final String gender;
  final String itemId;
  const ChecklistEntry({required this.module, required this.gender, required this.itemId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['module'] = Variable<String>(module);
    map['gender'] = Variable<String>(gender);
    map['item_id'] = Variable<String>(itemId);
    return map;
  }

  ChecklistEntriesCompanion toCompanion(bool nullToAbsent) {
    return ChecklistEntriesCompanion(
      module: Value(module),
      gender: Value(gender),
      itemId: Value(itemId),
    );
  }

  factory ChecklistEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistEntry(
      module: serializer.fromJson<String>(json['module']),
      gender: serializer.fromJson<String>(json['gender']),
      itemId: serializer.fromJson<String>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'module': serializer.toJson<String>(module),
      'gender': serializer.toJson<String>(gender),
      'itemId': serializer.toJson<String>(itemId),
    };
  }

  ChecklistEntry copyWith({String? module, String? gender, String? itemId}) => ChecklistEntry(
    module: module ?? this.module,
    gender: gender ?? this.gender,
    itemId: itemId ?? this.itemId,
  );
  ChecklistEntry copyWithCompanion(ChecklistEntriesCompanion data) {
    return ChecklistEntry(
      module: data.module.present ? data.module.value : this.module,
      gender: data.gender.present ? data.gender.value : this.gender,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistEntry(')
          ..write('module: $module, ')
          ..write('gender: $gender, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(module, gender, itemId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistEntry &&
          other.module == this.module &&
          other.gender == this.gender &&
          other.itemId == this.itemId);
}

class ChecklistEntriesCompanion extends UpdateCompanion<ChecklistEntry> {
  final Value<String> module;
  final Value<String> gender;
  final Value<String> itemId;
  final Value<int> rowid;
  const ChecklistEntriesCompanion({
    this.module = const Value.absent(),
    this.gender = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistEntriesCompanion.insert({
    required String module,
    required String gender,
    required String itemId,
    this.rowid = const Value.absent(),
  }) : module = Value(module),
       gender = Value(gender),
       itemId = Value(itemId);
  static Insertable<ChecklistEntry> custom({
    Expression<String>? module,
    Expression<String>? gender,
    Expression<String>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (module != null) 'module': module,
      if (gender != null) 'gender': gender,
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistEntriesCompanion copyWith({
    Value<String>? module,
    Value<String>? gender,
    Value<String>? itemId,
    Value<int>? rowid,
  }) {
    return ChecklistEntriesCompanion(
      module: module ?? this.module,
      gender: gender ?? this.gender,
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistEntriesCompanion(')
          ..write('module: $module, ')
          ..write('gender: $gender, ')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogEntriesTable extends SyncLogEntries
    with TableInfo<$SyncLogEntriesTable, SyncLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta('outcome');
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteVersionMeta = const VerificationMeta('remoteVersion');
  @override
  late final GeneratedColumn<int> remoteVersion = GeneratedColumn<int>(
    'remote_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    finishedAt,
    outcome,
    remoteVersion,
    message,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(_outcomeMeta, outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta));
    } else if (isInserting) {
      context.missing(_outcomeMeta);
    }
    if (data.containsKey('remote_version')) {
      context.handle(
        _remoteVersionMeta,
        remoteVersion.isAcceptableOrUnknown(data['remote_version']!, _remoteVersionMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta, message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogEntry(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      )!,
      remoteVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_version'],
      ),
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      ),
    );
  }

  @override
  $SyncLogEntriesTable createAlias(String alias) {
    return $SyncLogEntriesTable(attachedDatabase, alias);
  }
}

class SyncLogEntry extends DataClass implements Insertable<SyncLogEntry> {
  final int id;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final String outcome;
  final int? remoteVersion;
  final String? message;
  const SyncLogEntry({
    required this.id,
    required this.startedAt,
    this.finishedAt,
    required this.outcome,
    this.remoteVersion,
    this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['outcome'] = Variable<String>(outcome);
    if (!nullToAbsent || remoteVersion != null) {
      map['remote_version'] = Variable<int>(remoteVersion);
    }
    if (!nullToAbsent || message != null) {
      map['message'] = Variable<String>(message);
    }
    return map;
  }

  SyncLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncLogEntriesCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent ? const Value.absent() : Value(finishedAt),
      outcome: Value(outcome),
      remoteVersion: remoteVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteVersion),
      message: message == null && nullToAbsent ? const Value.absent() : Value(message),
    );
  }

  factory SyncLogEntry.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogEntry(
      id: serializer.fromJson<int>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      outcome: serializer.fromJson<String>(json['outcome']),
      remoteVersion: serializer.fromJson<int?>(json['remoteVersion']),
      message: serializer.fromJson<String?>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'outcome': serializer.toJson<String>(outcome),
      'remoteVersion': serializer.toJson<int?>(remoteVersion),
      'message': serializer.toJson<String?>(message),
    };
  }

  SyncLogEntry copyWith({
    int? id,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    String? outcome,
    Value<int?> remoteVersion = const Value.absent(),
    Value<String?> message = const Value.absent(),
  }) => SyncLogEntry(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    outcome: outcome ?? this.outcome,
    remoteVersion: remoteVersion.present ? remoteVersion.value : this.remoteVersion,
    message: message.present ? message.value : this.message,
  );
  SyncLogEntry copyWithCompanion(SyncLogEntriesCompanion data) {
    return SyncLogEntry(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      remoteVersion: data.remoteVersion.present ? data.remoteVersion.value : this.remoteVersion,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogEntry(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('outcome: $outcome, ')
          ..write('remoteVersion: $remoteVersion, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, startedAt, finishedAt, outcome, remoteVersion, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogEntry &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.outcome == this.outcome &&
          other.remoteVersion == this.remoteVersion &&
          other.message == this.message);
}

class SyncLogEntriesCompanion extends UpdateCompanion<SyncLogEntry> {
  final Value<int> id;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<String> outcome;
  final Value<int?> remoteVersion;
  final Value<String?> message;
  const SyncLogEntriesCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.outcome = const Value.absent(),
    this.remoteVersion = const Value.absent(),
    this.message = const Value.absent(),
  });
  SyncLogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    required String outcome,
    this.remoteVersion = const Value.absent(),
    this.message = const Value.absent(),
  }) : startedAt = Value(startedAt),
       outcome = Value(outcome);
  static Insertable<SyncLogEntry> custom({
    Expression<int>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<String>? outcome,
    Expression<int>? remoteVersion,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (outcome != null) 'outcome': outcome,
      if (remoteVersion != null) 'remote_version': remoteVersion,
      if (message != null) 'message': message,
    });
  }

  SyncLogEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<String>? outcome,
    Value<int?>? remoteVersion,
    Value<String?>? message,
  }) {
    return SyncLogEntriesCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      outcome: outcome ?? this.outcome,
      remoteVersion: remoteVersion ?? this.remoteVersion,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (remoteVersion.present) {
      map['remote_version'] = Variable<int>(remoteVersion.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('outcome: $outcome, ')
          ..write('remoteVersion: $remoteVersion, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

class $KeyValuesTable extends KeyValues with TableInfo<$KeyValuesTable, KeyValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_values';
  @override
  VerificationContext validateIntegrity(Insertable<KeyValue> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KeyValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyValue(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KeyValuesTable createAlias(String alias) {
    return $KeyValuesTable(attachedDatabase, alias);
  }
}

class KeyValue extends DataClass implements Insertable<KeyValue> {
  final String key;
  final String value;
  const KeyValue({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KeyValuesCompanion toCompanion(bool nullToAbsent) {
    return KeyValuesCompanion(key: Value(key), value: Value(value));
  }

  factory KeyValue.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyValue(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KeyValue copyWith({String? key, String? value}) =>
      KeyValue(key: key ?? this.key, value: value ?? this.value);
  KeyValue copyWithCompanion(KeyValuesCompanion data) {
    return KeyValue(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyValue(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyValue && other.key == this.key && other.value == this.value);
}

class KeyValuesCompanion extends UpdateCompanion<KeyValue> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KeyValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KeyValue> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyValuesCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return KeyValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContentVersionsTable contentVersions = $ContentVersionsTable(this);
  late final $ContentModulesTable contentModules = $ContentModulesTable(this);
  late final $GuideCategoriesTable guideCategories = $GuideCategoriesTable(this);
  late final $ContentItemsTable contentItems = $ContentItemsTable(this);
  late final $ItemTranslationsTable itemTranslations = $ItemTranslationsTable(this);
  late final $ItemReferencesTable itemReferences = $ItemReferencesTable(this);
  late final $EquipmentItemsTable equipmentItems = $EquipmentItemsTable(this);
  late final $MediaAssetsTable mediaAssets = $MediaAssetsTable(this);
  late final $GuideProgressEntriesTable guideProgressEntries = $GuideProgressEntriesTable(this);
  late final $ChecklistEntriesTable checklistEntries = $ChecklistEntriesTable(this);
  late final $SyncLogEntriesTable syncLogEntries = $SyncLogEntriesTable(this);
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    contentVersions,
    contentModules,
    guideCategories,
    contentItems,
    itemTranslations,
    itemReferences,
    equipmentItems,
    mediaAssets,
    guideProgressEntries,
    checklistEntries,
    syncLogEntries,
    keyValues,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('content_versions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('content_modules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('content_versions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('guide_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('content_versions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('content_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('content_versions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('equipment_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('content_versions', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('media_assets', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ContentVersionsTableCreateCompanionBuilder = ContentVersionsCompanion Function({
  Value<int> version,
  required String status,
  required String source,
  required String checksum,
  Value<String?> signature,
  required DateTime installedAt,
});
typedef $$ContentVersionsTableUpdateCompanionBuilder = ContentVersionsCompanion Function({
  Value<int> version,
  Value<String> status,
  Value<String> source,
  Value<String> checksum,
  Value<String?> signature,
  Value<DateTime> installedAt,
});

final class $$ContentVersionsTableReferences
    extends BaseReferences<_$AppDatabase, $ContentVersionsTable, ContentVersion> {
  $$ContentVersionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ContentModulesTable, List<ContentModule>> _contentModulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.contentModules,
    aliasName: 'content_versions__version__content_modules__version',
  );

  $$ContentModulesTableProcessedTableManager get contentModulesRefs {
    final manager = $$ContentModulesTableTableManager(
      $_db,
      $_db.contentModules,
    ).filter((f) => f.version.version.sqlEquals($_itemColumn<int>('version')!));

    final cache = $_typedResult.readTableOrNull(_contentModulesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$GuideCategoriesTable, List<GuideCategory>> _guideCategoriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.guideCategories,
    aliasName: 'content_versions__version__guide_categories__version',
  );

  $$GuideCategoriesTableProcessedTableManager get guideCategoriesRefs {
    final manager = $$GuideCategoriesTableTableManager(
      $_db,
      $_db.guideCategories,
    ).filter((f) => f.version.version.sqlEquals($_itemColumn<int>('version')!));

    final cache = $_typedResult.readTableOrNull(_guideCategoriesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ContentItemsTable, List<DbContentItem>> _contentItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.contentItems,
    aliasName: 'content_versions__version__content_items__version',
  );

  $$ContentItemsTableProcessedTableManager get contentItemsRefs {
    final manager = $$ContentItemsTableTableManager(
      $_db,
      $_db.contentItems,
    ).filter((f) => f.version.version.sqlEquals($_itemColumn<int>('version')!));

    final cache = $_typedResult.readTableOrNull(_contentItemsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EquipmentItemsTable, List<DbEquipmentItem>> _equipmentItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.equipmentItems,
    aliasName: 'content_versions__version__equipment_items__version',
  );

  $$EquipmentItemsTableProcessedTableManager get equipmentItemsRefs {
    final manager = $$EquipmentItemsTableTableManager(
      $_db,
      $_db.equipmentItems,
    ).filter((f) => f.version.version.sqlEquals($_itemColumn<int>('version')!));

    final cache = $_typedResult.readTableOrNull(_equipmentItemsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MediaAssetsTable, List<MediaAsset>> _mediaAssetsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mediaAssets,
    aliasName: 'content_versions__version__media_assets__version',
  );

  $$MediaAssetsTableProcessedTableManager get mediaAssetsRefs {
    final manager = $$MediaAssetsTableTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.version.version.sqlEquals($_itemColumn<int>('version')!));

    final cache = $_typedResult.readTableOrNull(_mediaAssetsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ContentVersionsTableFilterComposer extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get installedAt =>
      $composableBuilder(column: $table.installedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> contentModulesRefs(
    Expression<bool> Function($$ContentModulesTableFilterComposer f) f,
  ) {
    final $$ContentModulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentModules,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentModulesTableFilterComposer(
            $db: $db,
            $table: $db.contentModules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> guideCategoriesRefs(
    Expression<bool> Function($$GuideCategoriesTableFilterComposer f) f,
  ) {
    final $$GuideCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.guideCategories,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$GuideCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.guideCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contentItemsRefs(
    Expression<bool> Function($$ContentItemsTableFilterComposer f) f,
  ) {
    final $$ContentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentItems,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentItemsTableFilterComposer(
            $db: $db,
            $table: $db.contentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> equipmentItemsRefs(
    Expression<bool> Function($$EquipmentItemsTableFilterComposer f) f,
  ) {
    final $$EquipmentItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.equipmentItems,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EquipmentItemsTableFilterComposer(
            $db: $db,
            $table: $db.equipmentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaAssetsRefs(
    Expression<bool> Function($$MediaAssetsTableFilterComposer f) f,
  ) {
    final $$MediaAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MediaAssetsTableFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContentVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get installedAt =>
      $composableBuilder(column: $table.installedAt, builder: (column) => ColumnOrderings(column));
}

class $$ContentVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentVersionsTable> {
  $$ContentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumn<DateTime> get installedAt =>
      $composableBuilder(column: $table.installedAt, builder: (column) => column);

  Expression<T> contentModulesRefs<T extends Object>(
    Expression<T> Function($$ContentModulesTableAnnotationComposer a) f,
  ) {
    final $$ContentModulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentModules,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentModulesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentModules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> guideCategoriesRefs<T extends Object>(
    Expression<T> Function($$GuideCategoriesTableAnnotationComposer a) f,
  ) {
    final $$GuideCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.guideCategories,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$GuideCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.guideCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> contentItemsRefs<T extends Object>(
    Expression<T> Function($$ContentItemsTableAnnotationComposer a) f,
  ) {
    final $$ContentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentItems,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> equipmentItemsRefs<T extends Object>(
    Expression<T> Function($$EquipmentItemsTableAnnotationComposer a) f,
  ) {
    final $$EquipmentItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.equipmentItems,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$EquipmentItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.equipmentItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mediaAssetsRefs<T extends Object>(
    Expression<T> Function($$MediaAssetsTableAnnotationComposer a) f,
  ) {
    final $$MediaAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MediaAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContentVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentVersionsTable,
          ContentVersion,
          $$ContentVersionsTableFilterComposer,
          $$ContentVersionsTableOrderingComposer,
          $$ContentVersionsTableAnnotationComposer,
          $$ContentVersionsTableCreateCompanionBuilder,
          $$ContentVersionsTableUpdateCompanionBuilder,
          (ContentVersion, $$ContentVersionsTableReferences),
          ContentVersion,
          PrefetchHooks Function({
            bool contentModulesRefs,
            bool guideCategoriesRefs,
            bool contentItemsRefs,
            bool equipmentItemsRefs,
            bool mediaAssetsRefs,
          })
        > {
  $$ContentVersionsTableTableManager(_$AppDatabase db, $ContentVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<String?> signature = const Value.absent(),
                Value<DateTime> installedAt = const Value.absent(),
              }) => ContentVersionsCompanion(
                version: version,
                status: status,
                source: source,
                checksum: checksum,
                signature: signature,
                installedAt: installedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                required String status,
                required String source,
                required String checksum,
                Value<String?> signature = const Value.absent(),
                required DateTime installedAt,
              }) => ContentVersionsCompanion.insert(
                version: version,
                status: status,
                source: source,
                checksum: checksum,
                signature: signature,
                installedAt: installedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentVersionsTable, ContentVersion>(table),
                  $$ContentVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contentModulesRefs = false,
                guideCategoriesRefs = false,
                contentItemsRefs = false,
                equipmentItemsRefs = false,
                mediaAssetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (contentModulesRefs) db.contentModules,
                    if (guideCategoriesRefs) db.guideCategories,
                    if (contentItemsRefs) db.contentItems,
                    if (equipmentItemsRefs) db.equipmentItems,
                    if (mediaAssetsRefs) db.mediaAssets,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (contentModulesRefs)
                        await $_getPrefetchedDataByColumns<
                          ContentVersion,
                          $ContentVersionsTable,
                          ContentModule,
                          $ContentModulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContentVersionsTableReferences
                              ._contentModulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentVersionsTableReferences(db, table, p0).contentModulesRefs,
                          currentColumn: 'version',
                          referencedColumn: 'version',
                          typedResults: items,
                        ),
                      if (guideCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ContentVersion,
                          $ContentVersionsTable,
                          GuideCategory,
                          $GuideCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContentVersionsTableReferences
                              ._guideCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentVersionsTableReferences(db, table, p0).guideCategoriesRefs,
                          currentColumn: 'version',
                          referencedColumn: 'version',
                          typedResults: items,
                        ),
                      if (contentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContentVersion,
                          $ContentVersionsTable,
                          DbContentItem,
                          $ContentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContentVersionsTableReferences._contentItemsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$ContentVersionsTableReferences(db, table, p0).contentItemsRefs,
                          currentColumn: 'version',
                          referencedColumn: 'version',
                          typedResults: items,
                        ),
                      if (equipmentItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContentVersion,
                          $ContentVersionsTable,
                          DbEquipmentItem,
                          $EquipmentItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContentVersionsTableReferences
                              ._equipmentItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentVersionsTableReferences(db, table, p0).equipmentItemsRefs,
                          currentColumn: 'version',
                          referencedColumn: 'version',
                          typedResults: items,
                        ),
                      if (mediaAssetsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContentVersion,
                          $ContentVersionsTable,
                          MediaAsset,
                          $MediaAssetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContentVersionsTableReferences._mediaAssetsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$ContentVersionsTableReferences(db, table, p0).mediaAssetsRefs,
                          currentColumn: 'version',
                          referencedColumn: 'version',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ContentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentVersionsTable,
      ContentVersion,
      $$ContentVersionsTableFilterComposer,
      $$ContentVersionsTableOrderingComposer,
      $$ContentVersionsTableAnnotationComposer,
      $$ContentVersionsTableCreateCompanionBuilder,
      $$ContentVersionsTableUpdateCompanionBuilder,
      (ContentVersion, $$ContentVersionsTableReferences),
      ContentVersion,
      PrefetchHooks Function({
        bool contentModulesRefs,
        bool guideCategoriesRefs,
        bool contentItemsRefs,
        bool equipmentItemsRefs,
        bool mediaAssetsRefs,
      })
    >;
typedef $$ContentModulesTableCreateCompanionBuilder = ContentModulesCompanion Function({
  required int version,
  required String module,
  required bool productionReady,
  Value<int> rowid,
});
typedef $$ContentModulesTableUpdateCompanionBuilder = ContentModulesCompanion Function({
  Value<int> version,
  Value<String> module,
  Value<bool> productionReady,
  Value<int> rowid,
});

final class $$ContentModulesTableReferences
    extends BaseReferences<_$AppDatabase, $ContentModulesTable, ContentModule> {
  $$ContentModulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentVersionsTable _versionTable(_$AppDatabase db) =>
      db.contentVersions.createAlias('content_modules__version__content_versions__version');

  $$ContentVersionsTableProcessedTableManager get version {
    final $_column = $_itemColumn<int>('version')!;

    final manager = $$ContentVersionsTableTableManager(
      $_db,
      $_db.contentVersions,
    ).filter((f) => f.version.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ContentModulesTableFilterComposer extends Composer<_$AppDatabase, $ContentModulesTable> {
  $$ContentModulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get productionReady => $composableBuilder(
    column: $table.productionReady,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentVersionsTableFilterComposer get version {
    final $$ContentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentModulesTableOrderingComposer extends Composer<_$AppDatabase, $ContentModulesTable> {
  $$ContentModulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get productionReady => $composableBuilder(
    column: $table.productionReady,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentVersionsTableOrderingComposer get version {
    final $$ContentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentModulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentModulesTable> {
  $$ContentModulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<bool> get productionReady =>
      $composableBuilder(column: $table.productionReady, builder: (column) => column);

  $$ContentVersionsTableAnnotationComposer get version {
    final $$ContentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentModulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentModulesTable,
          ContentModule,
          $$ContentModulesTableFilterComposer,
          $$ContentModulesTableOrderingComposer,
          $$ContentModulesTableAnnotationComposer,
          $$ContentModulesTableCreateCompanionBuilder,
          $$ContentModulesTableUpdateCompanionBuilder,
          (ContentModule, $$ContentModulesTableReferences),
          ContentModule,
          PrefetchHooks Function({bool version})
        > {
  $$ContentModulesTableTableManager(_$AppDatabase db, $ContentModulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentModulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentModulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentModulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<bool> productionReady = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentModulesCompanion(
                version: version,
                module: module,
                productionReady: productionReady,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String module,
                required bool productionReady,
                Value<int> rowid = const Value.absent(),
              }) => ContentModulesCompanion.insert(
                version: version,
                module: module,
                productionReady: productionReady,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentModulesTable, ContentModule>(table),
                  $$ContentModulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({version = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (version) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.version,
                        referencedTable: $$ContentModulesTableReferences._versionTable(db),
                        referencedColumn: $$ContentModulesTableReferences._versionTable(db).version,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContentModulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentModulesTable,
      ContentModule,
      $$ContentModulesTableFilterComposer,
      $$ContentModulesTableOrderingComposer,
      $$ContentModulesTableAnnotationComposer,
      $$ContentModulesTableCreateCompanionBuilder,
      $$ContentModulesTableUpdateCompanionBuilder,
      (ContentModule, $$ContentModulesTableReferences),
      ContentModule,
      PrefetchHooks Function({bool version})
    >;
typedef $$GuideCategoriesTableCreateCompanionBuilder = GuideCategoriesCompanion Function({
  required int version,
  required String id,
  required String module,
  required int displayOrder,
  Value<int> rowid,
});
typedef $$GuideCategoriesTableUpdateCompanionBuilder = GuideCategoriesCompanion Function({
  Value<int> version,
  Value<String> id,
  Value<String> module,
  Value<int> displayOrder,
  Value<int> rowid,
});

final class $$GuideCategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $GuideCategoriesTable, GuideCategory> {
  $$GuideCategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentVersionsTable _versionTable(_$AppDatabase db) =>
      db.contentVersions.createAlias('guide_categories__version__content_versions__version');

  $$ContentVersionsTableProcessedTableManager get version {
    final $_column = $_itemColumn<int>('version')!;

    final manager = $$ContentVersionsTableTableManager(
      $_db,
      $_db.contentVersions,
    ).filter((f) => f.version.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$GuideCategoriesTableFilterComposer extends Composer<_$AppDatabase, $GuideCategoriesTable> {
  $$GuideCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get displayOrder =>
      $composableBuilder(column: $table.displayOrder, builder: (column) => ColumnFilters(column));

  $$ContentVersionsTableFilterComposer get version {
    final $$ContentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GuideCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $GuideCategoriesTable> {
  $$GuideCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get displayOrder =>
      $composableBuilder(column: $table.displayOrder, builder: (column) => ColumnOrderings(column));

  $$ContentVersionsTableOrderingComposer get version {
    final $$ContentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GuideCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuideCategoriesTable> {
  $$GuideCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<int> get displayOrder =>
      $composableBuilder(column: $table.displayOrder, builder: (column) => column);

  $$ContentVersionsTableAnnotationComposer get version {
    final $$ContentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GuideCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuideCategoriesTable,
          GuideCategory,
          $$GuideCategoriesTableFilterComposer,
          $$GuideCategoriesTableOrderingComposer,
          $$GuideCategoriesTableAnnotationComposer,
          $$GuideCategoriesTableCreateCompanionBuilder,
          $$GuideCategoriesTableUpdateCompanionBuilder,
          (GuideCategory, $$GuideCategoriesTableReferences),
          GuideCategory,
          PrefetchHooks Function({bool version})
        > {
  $$GuideCategoriesTableTableManager(_$AppDatabase db, $GuideCategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideCategoriesCompanion(
                version: version,
                id: id,
                module: module,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String id,
                required String module,
                required int displayOrder,
                Value<int> rowid = const Value.absent(),
              }) => GuideCategoriesCompanion.insert(
                version: version,
                id: id,
                module: module,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideCategoriesTable, GuideCategory>(table),
                  $$GuideCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({version = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (version) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.version,
                        referencedTable: $$GuideCategoriesTableReferences._versionTable(db),
                        referencedColumn: $$GuideCategoriesTableReferences
                            ._versionTable(db)
                            .version,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GuideCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuideCategoriesTable,
      GuideCategory,
      $$GuideCategoriesTableFilterComposer,
      $$GuideCategoriesTableOrderingComposer,
      $$GuideCategoriesTableAnnotationComposer,
      $$GuideCategoriesTableCreateCompanionBuilder,
      $$GuideCategoriesTableUpdateCompanionBuilder,
      (GuideCategory, $$GuideCategoriesTableReferences),
      GuideCategory,
      PrefetchHooks Function({bool version})
    >;
typedef $$ContentItemsTableCreateCompanionBuilder = ContentItemsCompanion Function({
  required int version,
  required String id,
  required String document,
  required int ordinal,
  required String category,
  required String gender,
  required int step,
  required String ruling,
  required String verification,
  Value<String?> arabicOriginal,
  Value<String?> illustration,
  Value<String?> sourceId,
  Value<int> rowid,
});
typedef $$ContentItemsTableUpdateCompanionBuilder = ContentItemsCompanion Function({
  Value<int> version,
  Value<String> id,
  Value<String> document,
  Value<int> ordinal,
  Value<String> category,
  Value<String> gender,
  Value<int> step,
  Value<String> ruling,
  Value<String> verification,
  Value<String?> arabicOriginal,
  Value<String?> illustration,
  Value<String?> sourceId,
  Value<int> rowid,
});

final class $$ContentItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ContentItemsTable, DbContentItem> {
  $$ContentItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentVersionsTable _versionTable(_$AppDatabase db) =>
      db.contentVersions.createAlias('content_items__version__content_versions__version');

  $$ContentVersionsTableProcessedTableManager get version {
    final $_column = $_itemColumn<int>('version')!;

    final manager = $$ContentVersionsTableTableManager(
      $_db,
      $_db.contentVersions,
    ).filter((f) => f.version.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ContentItemsTableFilterComposer extends Composer<_$AppDatabase, $ContentItemsTable> {
  $$ContentItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get arabicOriginal =>
      $composableBuilder(column: $table.arabicOriginal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnFilters(column));

  $$ContentVersionsTableFilterComposer get version {
    final $$ContentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentItemsTableOrderingComposer extends Composer<_$AppDatabase, $ContentItemsTable> {
  $$ContentItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get arabicOriginal => $composableBuilder(
    column: $table.arabicOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  $$ContentVersionsTableOrderingComposer get version {
    final $$ContentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentItemsTableAnnotationComposer extends Composer<_$AppDatabase, $ContentItemsTable> {
  $$ContentItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => column);

  GeneratedColumn<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => column);

  GeneratedColumn<String> get arabicOriginal =>
      $composableBuilder(column: $table.arabicOriginal, builder: (column) => column);

  GeneratedColumn<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  $$ContentVersionsTableAnnotationComposer get version {
    final $$ContentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentItemsTable,
          DbContentItem,
          $$ContentItemsTableFilterComposer,
          $$ContentItemsTableOrderingComposer,
          $$ContentItemsTableAnnotationComposer,
          $$ContentItemsTableCreateCompanionBuilder,
          $$ContentItemsTableUpdateCompanionBuilder,
          (DbContentItem, $$ContentItemsTableReferences),
          DbContentItem,
          PrefetchHooks Function({bool version})
        > {
  $$ContentItemsTableTableManager(_$AppDatabase db, $ContentItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ContentItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ContentItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> document = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<String> ruling = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<String?> arabicOriginal = const Value.absent(),
                Value<String?> illustration = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentItemsCompanion(
                version: version,
                id: id,
                document: document,
                ordinal: ordinal,
                category: category,
                gender: gender,
                step: step,
                ruling: ruling,
                verification: verification,
                arabicOriginal: arabicOriginal,
                illustration: illustration,
                sourceId: sourceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String id,
                required String document,
                required int ordinal,
                required String category,
                required String gender,
                required int step,
                required String ruling,
                required String verification,
                Value<String?> arabicOriginal = const Value.absent(),
                Value<String?> illustration = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentItemsCompanion.insert(
                version: version,
                id: id,
                document: document,
                ordinal: ordinal,
                category: category,
                gender: gender,
                step: step,
                ruling: ruling,
                verification: verification,
                arabicOriginal: arabicOriginal,
                illustration: illustration,
                sourceId: sourceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContentItemsTable, DbContentItem>(table),
                  $$ContentItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({version = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (version) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.version,
                        referencedTable: $$ContentItemsTableReferences._versionTable(db),
                        referencedColumn: $$ContentItemsTableReferences._versionTable(db).version,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContentItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentItemsTable,
      DbContentItem,
      $$ContentItemsTableFilterComposer,
      $$ContentItemsTableOrderingComposer,
      $$ContentItemsTableAnnotationComposer,
      $$ContentItemsTableCreateCompanionBuilder,
      $$ContentItemsTableUpdateCompanionBuilder,
      (DbContentItem, $$ContentItemsTableReferences),
      DbContentItem,
      PrefetchHooks Function({bool version})
    >;
typedef $$ItemTranslationsTableCreateCompanionBuilder = ItemTranslationsCompanion Function({
  required int version,
  required String itemId,
  required String language,
  Value<String?> title,
  Value<String?> explanation,
  Value<String?> translation,
  Value<String?> precautions,
  Value<int> rowid,
});
typedef $$ItemTranslationsTableUpdateCompanionBuilder = ItemTranslationsCompanion Function({
  Value<int> version,
  Value<String> itemId,
  Value<String> language,
  Value<String?> title,
  Value<String?> explanation,
  Value<String?> translation,
  Value<String?> precautions,
  Value<int> rowid,
});

class $$ItemTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get explanation =>
      $composableBuilder(column: $table.explanation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get translation =>
      $composableBuilder(column: $table.translation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get precautions =>
      $composableBuilder(column: $table.precautions, builder: (column) => ColumnFilters(column));
}

class $$ItemTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get explanation =>
      $composableBuilder(column: $table.explanation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get translation =>
      $composableBuilder(column: $table.translation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get precautions =>
      $composableBuilder(column: $table.precautions, builder: (column) => ColumnOrderings(column));
}

class $$ItemTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemTranslationsTable> {
  $$ItemTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get explanation =>
      $composableBuilder(column: $table.explanation, builder: (column) => column);

  GeneratedColumn<String> get translation =>
      $composableBuilder(column: $table.translation, builder: (column) => column);

  GeneratedColumn<String> get precautions =>
      $composableBuilder(column: $table.precautions, builder: (column) => column);
}

class $$ItemTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemTranslationsTable,
          ItemTranslation,
          $$ItemTranslationsTableFilterComposer,
          $$ItemTranslationsTableOrderingComposer,
          $$ItemTranslationsTableAnnotationComposer,
          $$ItemTranslationsTableCreateCompanionBuilder,
          $$ItemTranslationsTableUpdateCompanionBuilder,
          (ItemTranslation, BaseReferences<_$AppDatabase, $ItemTranslationsTable, ItemTranslation>),
          ItemTranslation,
          PrefetchHooks Function()
        > {
  $$ItemTranslationsTableTableManager(_$AppDatabase db, $ItemTranslationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemTranslationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemTranslationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> precautions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemTranslationsCompanion(
                version: version,
                itemId: itemId,
                language: language,
                title: title,
                explanation: explanation,
                translation: translation,
                precautions: precautions,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String itemId,
                required String language,
                Value<String?> title = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<String?> precautions = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemTranslationsCompanion.insert(
                version: version,
                itemId: itemId,
                language: language,
                title: title,
                explanation: explanation,
                translation: translation,
                precautions: precautions,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemTranslationsTable, ItemTranslation>(table),
                  BaseReferences<_$AppDatabase, $ItemTranslationsTable, ItemTranslation>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemTranslationsTable,
      ItemTranslation,
      $$ItemTranslationsTableFilterComposer,
      $$ItemTranslationsTableOrderingComposer,
      $$ItemTranslationsTableAnnotationComposer,
      $$ItemTranslationsTableCreateCompanionBuilder,
      $$ItemTranslationsTableUpdateCompanionBuilder,
      (ItemTranslation, BaseReferences<_$AppDatabase, $ItemTranslationsTable, ItemTranslation>),
      ItemTranslation,
      PrefetchHooks Function()
    >;
typedef $$ItemReferencesTableCreateCompanionBuilder = ItemReferencesCompanion Function({
  required int version,
  required String itemId,
  required int ordinal,
  required String sourceJson,
  required String detailJson,
  Value<int> rowid,
});
typedef $$ItemReferencesTableUpdateCompanionBuilder = ItemReferencesCompanion Function({
  Value<int> version,
  Value<String> itemId,
  Value<int> ordinal,
  Value<String> sourceJson,
  Value<String> detailJson,
  Value<int> rowid,
});

class $$ItemReferencesTableFilterComposer extends Composer<_$AppDatabase, $ItemReferencesTable> {
  $$ItemReferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceJson =>
      $composableBuilder(column: $table.sourceJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get detailJson =>
      $composableBuilder(column: $table.detailJson, builder: (column) => ColumnFilters(column));
}

class $$ItemReferencesTableOrderingComposer extends Composer<_$AppDatabase, $ItemReferencesTable> {
  $$ItemReferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceJson =>
      $composableBuilder(column: $table.sourceJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get detailJson =>
      $composableBuilder(column: $table.detailJson, builder: (column) => ColumnOrderings(column));
}

class $$ItemReferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemReferencesTable> {
  $$ItemReferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get sourceJson =>
      $composableBuilder(column: $table.sourceJson, builder: (column) => column);

  GeneratedColumn<String> get detailJson =>
      $composableBuilder(column: $table.detailJson, builder: (column) => column);
}

class $$ItemReferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemReferencesTable,
          ItemReference,
          $$ItemReferencesTableFilterComposer,
          $$ItemReferencesTableOrderingComposer,
          $$ItemReferencesTableAnnotationComposer,
          $$ItemReferencesTableCreateCompanionBuilder,
          $$ItemReferencesTableUpdateCompanionBuilder,
          (ItemReference, BaseReferences<_$AppDatabase, $ItemReferencesTable, ItemReference>),
          ItemReference,
          PrefetchHooks Function()
        > {
  $$ItemReferencesTableTableManager(_$AppDatabase db, $ItemReferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemReferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemReferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemReferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> sourceJson = const Value.absent(),
                Value<String> detailJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemReferencesCompanion(
                version: version,
                itemId: itemId,
                ordinal: ordinal,
                sourceJson: sourceJson,
                detailJson: detailJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String itemId,
                required int ordinal,
                required String sourceJson,
                required String detailJson,
                Value<int> rowid = const Value.absent(),
              }) => ItemReferencesCompanion.insert(
                version: version,
                itemId: itemId,
                ordinal: ordinal,
                sourceJson: sourceJson,
                detailJson: detailJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemReferencesTable, ItemReference>(table),
                  BaseReferences<_$AppDatabase, $ItemReferencesTable, ItemReference>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemReferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemReferencesTable,
      ItemReference,
      $$ItemReferencesTableFilterComposer,
      $$ItemReferencesTableOrderingComposer,
      $$ItemReferencesTableAnnotationComposer,
      $$ItemReferencesTableCreateCompanionBuilder,
      $$ItemReferencesTableUpdateCompanionBuilder,
      (ItemReference, BaseReferences<_$AppDatabase, $ItemReferencesTable, ItemReference>),
      ItemReference,
      PrefetchHooks Function()
    >;
typedef $$EquipmentItemsTableCreateCompanionBuilder = EquipmentItemsCompanion Function({
  required int version,
  required String id,
  required String module,
  required int ordinal,
  required String icon,
  required String classification,
  required String ruling,
  required String verification,
  required String gender,
  required String kind,
  Value<int?> quantity,
  Value<String?> illustration,
  Value<String?> sourceId,
  required String nameJson,
  required String descriptionJson,
  Value<int> rowid,
});
typedef $$EquipmentItemsTableUpdateCompanionBuilder = EquipmentItemsCompanion Function({
  Value<int> version,
  Value<String> id,
  Value<String> module,
  Value<int> ordinal,
  Value<String> icon,
  Value<String> classification,
  Value<String> ruling,
  Value<String> verification,
  Value<String> gender,
  Value<String> kind,
  Value<int?> quantity,
  Value<String?> illustration,
  Value<String?> sourceId,
  Value<String> nameJson,
  Value<String> descriptionJson,
  Value<int> rowid,
});

final class $$EquipmentItemsTableReferences
    extends BaseReferences<_$AppDatabase, $EquipmentItemsTable, DbEquipmentItem> {
  $$EquipmentItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentVersionsTable _versionTable(_$AppDatabase db) =>
      db.contentVersions.createAlias('equipment_items__version__content_versions__version');

  $$ContentVersionsTableProcessedTableManager get version {
    final $_column = $_itemColumn<int>('version')!;

    final manager = $$ContentVersionsTableTableManager(
      $_db,
      $_db.contentVersions,
    ).filter((f) => f.version.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EquipmentItemsTableFilterComposer extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get classification =>
      $composableBuilder(column: $table.classification, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameJson =>
      $composableBuilder(column: $table.nameJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionJson => $composableBuilder(
    column: $table.descriptionJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentVersionsTableFilterComposer get version {
    final $$ContentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EquipmentItemsTableOrderingComposer extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get classification => $composableBuilder(
    column: $table.classification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameJson =>
      $composableBuilder(column: $table.nameJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionJson => $composableBuilder(
    column: $table.descriptionJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentVersionsTableOrderingComposer get version {
    final $$ContentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EquipmentItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EquipmentItemsTable> {
  $$EquipmentItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get classification =>
      $composableBuilder(column: $table.classification, builder: (column) => column);

  GeneratedColumn<String> get ruling =>
      $composableBuilder(column: $table.ruling, builder: (column) => column);

  GeneratedColumn<String> get verification =>
      $composableBuilder(column: $table.verification, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get nameJson =>
      $composableBuilder(column: $table.nameJson, builder: (column) => column);

  GeneratedColumn<String> get descriptionJson =>
      $composableBuilder(column: $table.descriptionJson, builder: (column) => column);

  $$ContentVersionsTableAnnotationComposer get version {
    final $$ContentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EquipmentItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EquipmentItemsTable,
          DbEquipmentItem,
          $$EquipmentItemsTableFilterComposer,
          $$EquipmentItemsTableOrderingComposer,
          $$EquipmentItemsTableAnnotationComposer,
          $$EquipmentItemsTableCreateCompanionBuilder,
          $$EquipmentItemsTableUpdateCompanionBuilder,
          (DbEquipmentItem, $$EquipmentItemsTableReferences),
          DbEquipmentItem,
          PrefetchHooks Function({bool version})
        > {
  $$EquipmentItemsTableTableManager(_$AppDatabase db, $EquipmentItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EquipmentItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EquipmentItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EquipmentItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<int> ordinal = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> classification = const Value.absent(),
                Value<String> ruling = const Value.absent(),
                Value<String> verification = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> quantity = const Value.absent(),
                Value<String?> illustration = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String> nameJson = const Value.absent(),
                Value<String> descriptionJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EquipmentItemsCompanion(
                version: version,
                id: id,
                module: module,
                ordinal: ordinal,
                icon: icon,
                classification: classification,
                ruling: ruling,
                verification: verification,
                gender: gender,
                kind: kind,
                quantity: quantity,
                illustration: illustration,
                sourceId: sourceId,
                nameJson: nameJson,
                descriptionJson: descriptionJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String id,
                required String module,
                required int ordinal,
                required String icon,
                required String classification,
                required String ruling,
                required String verification,
                required String gender,
                required String kind,
                Value<int?> quantity = const Value.absent(),
                Value<String?> illustration = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                required String nameJson,
                required String descriptionJson,
                Value<int> rowid = const Value.absent(),
              }) => EquipmentItemsCompanion.insert(
                version: version,
                id: id,
                module: module,
                ordinal: ordinal,
                icon: icon,
                classification: classification,
                ruling: ruling,
                verification: verification,
                gender: gender,
                kind: kind,
                quantity: quantity,
                illustration: illustration,
                sourceId: sourceId,
                nameJson: nameJson,
                descriptionJson: descriptionJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EquipmentItemsTable, DbEquipmentItem>(table),
                  $$EquipmentItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({version = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (version) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.version,
                        referencedTable: $$EquipmentItemsTableReferences._versionTable(db),
                        referencedColumn: $$EquipmentItemsTableReferences._versionTable(db).version,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EquipmentItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EquipmentItemsTable,
      DbEquipmentItem,
      $$EquipmentItemsTableFilterComposer,
      $$EquipmentItemsTableOrderingComposer,
      $$EquipmentItemsTableAnnotationComposer,
      $$EquipmentItemsTableCreateCompanionBuilder,
      $$EquipmentItemsTableUpdateCompanionBuilder,
      (DbEquipmentItem, $$EquipmentItemsTableReferences),
      DbEquipmentItem,
      PrefetchHooks Function({bool version})
    >;
typedef $$MediaAssetsTableCreateCompanionBuilder = MediaAssetsCompanion Function({
  required int version,
  required String assetId,
  required String sha256,
  required int size,
  required String localPath,
  Value<int> rowid,
});
typedef $$MediaAssetsTableUpdateCompanionBuilder = MediaAssetsCompanion Function({
  Value<int> version,
  Value<String> assetId,
  Value<String> sha256,
  Value<int> size,
  Value<String> localPath,
  Value<int> rowid,
});

final class $$MediaAssetsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaAssetsTable, MediaAsset> {
  $$MediaAssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentVersionsTable _versionTable(_$AppDatabase db) =>
      db.contentVersions.createAlias('media_assets__version__content_versions__version');

  $$ContentVersionsTableProcessedTableManager get version {
    final $_column = $_itemColumn<int>('version')!;

    final manager = $$ContentVersionsTableTableManager(
      $_db,
      $_db.contentVersions,
    ).filter((f) => f.version.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_versionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MediaAssetsTableFilterComposer extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => ColumnFilters(column));

  $$ContentVersionsTableFilterComposer get version {
    final $$ContentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableOrderingComposer extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => ColumnOrderings(column));

  $$ContentVersionsTableOrderingComposer get version {
    final $$ContentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableAnnotationComposer extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  $$ContentVersionsTableAnnotationComposer get version {
    final $$ContentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.version,
      referencedTable: $db.contentVersions,
      getReferencedColumn: (t) => t.version,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ContentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaAssetsTable,
          MediaAsset,
          $$MediaAssetsTableFilterComposer,
          $$MediaAssetsTableOrderingComposer,
          $$MediaAssetsTableAnnotationComposer,
          $$MediaAssetsTableCreateCompanionBuilder,
          $$MediaAssetsTableUpdateCompanionBuilder,
          (MediaAsset, $$MediaAssetsTableReferences),
          MediaAsset,
          PrefetchHooks Function({bool version})
        > {
  $$MediaAssetsTableTableManager(_$AppDatabase db, $MediaAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MediaAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MediaAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> version = const Value.absent(),
                Value<String> assetId = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion(
                version: version,
                assetId: assetId,
                sha256: sha256,
                size: size,
                localPath: localPath,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int version,
                required String assetId,
                required String sha256,
                required int size,
                required String localPath,
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion.insert(
                version: version,
                assetId: assetId,
                sha256: sha256,
                size: size,
                localPath: localPath,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaAssetsTable, MediaAsset>(table),
                  $$MediaAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({version = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (version) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.version,
                        referencedTable: $$MediaAssetsTableReferences._versionTable(db),
                        referencedColumn: $$MediaAssetsTableReferences._versionTable(db).version,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MediaAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaAssetsTable,
      MediaAsset,
      $$MediaAssetsTableFilterComposer,
      $$MediaAssetsTableOrderingComposer,
      $$MediaAssetsTableAnnotationComposer,
      $$MediaAssetsTableCreateCompanionBuilder,
      $$MediaAssetsTableUpdateCompanionBuilder,
      (MediaAsset, $$MediaAssetsTableReferences),
      MediaAsset,
      PrefetchHooks Function({bool version})
    >;
typedef $$GuideProgressEntriesTableCreateCompanionBuilder = GuideProgressEntriesCompanion Function({
  required String module,
  required String gender,
  required int stepIndex,
  Value<String?> stepId,
  Value<bool> completed,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$GuideProgressEntriesTableUpdateCompanionBuilder = GuideProgressEntriesCompanion Function({
  Value<String> module,
  Value<String> gender,
  Value<int> stepIndex,
  Value<String?> stepId,
  Value<bool> completed,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$GuideProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $GuideProgressEntriesTable> {
  $$GuideProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stepId =>
      $composableBuilder(column: $table.stepId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$GuideProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $GuideProgressEntriesTable> {
  $$GuideProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stepId =>
      $composableBuilder(column: $table.stepId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$GuideProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GuideProgressEntriesTable> {
  $$GuideProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<String> get stepId =>
      $composableBuilder(column: $table.stepId, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$GuideProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GuideProgressEntriesTable,
          GuideProgressEntry,
          $$GuideProgressEntriesTableFilterComposer,
          $$GuideProgressEntriesTableOrderingComposer,
          $$GuideProgressEntriesTableAnnotationComposer,
          $$GuideProgressEntriesTableCreateCompanionBuilder,
          $$GuideProgressEntriesTableUpdateCompanionBuilder,
          (
            GuideProgressEntry,
            BaseReferences<_$AppDatabase, $GuideProgressEntriesTable, GuideProgressEntry>,
          ),
          GuideProgressEntry,
          PrefetchHooks Function()
        > {
  $$GuideProgressEntriesTableTableManager(_$AppDatabase db, $GuideProgressEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideProgressEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideProgressEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> module = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<String?> stepId = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideProgressEntriesCompanion(
                module: module,
                gender: gender,
                stepIndex: stepIndex,
                stepId: stepId,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String module,
                required String gender,
                required int stepIndex,
                Value<String?> stepId = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => GuideProgressEntriesCompanion.insert(
                module: module,
                gender: gender,
                stepIndex: stepIndex,
                stepId: stepId,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideProgressEntriesTable, GuideProgressEntry>(table),
                  BaseReferences<_$AppDatabase, $GuideProgressEntriesTable, GuideProgressEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GuideProgressEntriesTable,
      GuideProgressEntry,
      $$GuideProgressEntriesTableFilterComposer,
      $$GuideProgressEntriesTableOrderingComposer,
      $$GuideProgressEntriesTableAnnotationComposer,
      $$GuideProgressEntriesTableCreateCompanionBuilder,
      $$GuideProgressEntriesTableUpdateCompanionBuilder,
      (
        GuideProgressEntry,
        BaseReferences<_$AppDatabase, $GuideProgressEntriesTable, GuideProgressEntry>,
      ),
      GuideProgressEntry,
      PrefetchHooks Function()
    >;
typedef $$ChecklistEntriesTableCreateCompanionBuilder = ChecklistEntriesCompanion Function({
  required String module,
  required String gender,
  required String itemId,
  Value<int> rowid,
});
typedef $$ChecklistEntriesTableUpdateCompanionBuilder = ChecklistEntriesCompanion Function({
  Value<String> module,
  Value<String> gender,
  Value<String> itemId,
  Value<int> rowid,
});

class $$ChecklistEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ChecklistEntriesTable> {
  $$ChecklistEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnFilters(column));
}

class $$ChecklistEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecklistEntriesTable> {
  $$ChecklistEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => ColumnOrderings(column));
}

class $$ChecklistEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecklistEntriesTable> {
  $$ChecklistEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$ChecklistEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecklistEntriesTable,
          ChecklistEntry,
          $$ChecklistEntriesTableFilterComposer,
          $$ChecklistEntriesTableOrderingComposer,
          $$ChecklistEntriesTableAnnotationComposer,
          $$ChecklistEntriesTableCreateCompanionBuilder,
          $$ChecklistEntriesTableUpdateCompanionBuilder,
          (ChecklistEntry, BaseReferences<_$AppDatabase, $ChecklistEntriesTable, ChecklistEntry>),
          ChecklistEntry,
          PrefetchHooks Function()
        > {
  $$ChecklistEntriesTableTableManager(_$AppDatabase db, $ChecklistEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> module = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistEntriesCompanion(
                module: module,
                gender: gender,
                itemId: itemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String module,
                required String gender,
                required String itemId,
                Value<int> rowid = const Value.absent(),
              }) => ChecklistEntriesCompanion.insert(
                module: module,
                gender: gender,
                itemId: itemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChecklistEntriesTable, ChecklistEntry>(table),
                  BaseReferences<_$AppDatabase, $ChecklistEntriesTable, ChecklistEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChecklistEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecklistEntriesTable,
      ChecklistEntry,
      $$ChecklistEntriesTableFilterComposer,
      $$ChecklistEntriesTableOrderingComposer,
      $$ChecklistEntriesTableAnnotationComposer,
      $$ChecklistEntriesTableCreateCompanionBuilder,
      $$ChecklistEntriesTableUpdateCompanionBuilder,
      (ChecklistEntry, BaseReferences<_$AppDatabase, $ChecklistEntriesTable, ChecklistEntry>),
      ChecklistEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncLogEntriesTableCreateCompanionBuilder = SyncLogEntriesCompanion Function({
  Value<int> id,
  required DateTime startedAt,
  Value<DateTime?> finishedAt,
  required String outcome,
  Value<int?> remoteVersion,
  Value<String?> message,
});
typedef $$SyncLogEntriesTableUpdateCompanionBuilder = SyncLogEntriesCompanion Function({
  Value<int> id,
  Value<DateTime> startedAt,
  Value<DateTime?> finishedAt,
  Value<String> outcome,
  Value<int?> remoteVersion,
  Value<String?> message,
});

class $$SyncLogEntriesTableFilterComposer extends Composer<_$AppDatabase, $SyncLogEntriesTable> {
  $$SyncLogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remoteVersion =>
      $composableBuilder(column: $table.remoteVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnFilters(column));
}

class $$SyncLogEntriesTableOrderingComposer extends Composer<_$AppDatabase, $SyncLogEntriesTable> {
  $$SyncLogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remoteVersion => $composableBuilder(
    column: $table.remoteVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => ColumnOrderings(column));
}

class $$SyncLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogEntriesTable> {
  $$SyncLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get remoteVersion =>
      $composableBuilder(column: $table.remoteVersion, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$SyncLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogEntriesTable,
          SyncLogEntry,
          $$SyncLogEntriesTableFilterComposer,
          $$SyncLogEntriesTableOrderingComposer,
          $$SyncLogEntriesTableAnnotationComposer,
          $$SyncLogEntriesTableCreateCompanionBuilder,
          $$SyncLogEntriesTableUpdateCompanionBuilder,
          (SyncLogEntry, BaseReferences<_$AppDatabase, $SyncLogEntriesTable, SyncLogEntry>),
          SyncLogEntry,
          PrefetchHooks Function()
        > {
  $$SyncLogEntriesTableTableManager(_$AppDatabase db, $SyncLogEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<String> outcome = const Value.absent(),
                Value<int?> remoteVersion = const Value.absent(),
                Value<String?> message = const Value.absent(),
              }) => SyncLogEntriesCompanion(
                id: id,
                startedAt: startedAt,
                finishedAt: finishedAt,
                outcome: outcome,
                remoteVersion: remoteVersion,
                message: message,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                required String outcome,
                Value<int?> remoteVersion = const Value.absent(),
                Value<String?> message = const Value.absent(),
              }) => SyncLogEntriesCompanion.insert(
                id: id,
                startedAt: startedAt,
                finishedAt: finishedAt,
                outcome: outcome,
                remoteVersion: remoteVersion,
                message: message,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncLogEntriesTable, SyncLogEntry>(table),
                  BaseReferences<_$AppDatabase, $SyncLogEntriesTable, SyncLogEntry>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogEntriesTable,
      SyncLogEntry,
      $$SyncLogEntriesTableFilterComposer,
      $$SyncLogEntriesTableOrderingComposer,
      $$SyncLogEntriesTableAnnotationComposer,
      $$SyncLogEntriesTableCreateCompanionBuilder,
      $$SyncLogEntriesTableUpdateCompanionBuilder,
      (SyncLogEntry, BaseReferences<_$AppDatabase, $SyncLogEntriesTable, SyncLogEntry>),
      SyncLogEntry,
      PrefetchHooks Function()
    >;
typedef $$KeyValuesTableCreateCompanionBuilder = KeyValuesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KeyValuesTableUpdateCompanionBuilder = KeyValuesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KeyValuesTableFilterComposer extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$KeyValuesTableOrderingComposer extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$KeyValuesTableAnnotationComposer extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KeyValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeyValuesTable,
          KeyValue,
          $$KeyValuesTableFilterComposer,
          $$KeyValuesTableOrderingComposer,
          $$KeyValuesTableAnnotationComposer,
          $$KeyValuesTableCreateCompanionBuilder,
          $$KeyValuesTableUpdateCompanionBuilder,
          (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
          KeyValue,
          PrefetchHooks Function()
        > {
  $$KeyValuesTableTableManager(_$AppDatabase db, $KeyValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KeyValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KeyValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeyValuesTable, KeyValue>(table),
                  BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeyValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeyValuesTable,
      KeyValue,
      $$KeyValuesTableFilterComposer,
      $$KeyValuesTableOrderingComposer,
      $$KeyValuesTableAnnotationComposer,
      $$KeyValuesTableCreateCompanionBuilder,
      $$KeyValuesTableUpdateCompanionBuilder,
      (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
      KeyValue,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContentVersionsTableTableManager get contentVersions =>
      $$ContentVersionsTableTableManager(_db, _db.contentVersions);
  $$ContentModulesTableTableManager get contentModules =>
      $$ContentModulesTableTableManager(_db, _db.contentModules);
  $$GuideCategoriesTableTableManager get guideCategories =>
      $$GuideCategoriesTableTableManager(_db, _db.guideCategories);
  $$ContentItemsTableTableManager get contentItems =>
      $$ContentItemsTableTableManager(_db, _db.contentItems);
  $$ItemTranslationsTableTableManager get itemTranslations =>
      $$ItemTranslationsTableTableManager(_db, _db.itemTranslations);
  $$ItemReferencesTableTableManager get itemReferences =>
      $$ItemReferencesTableTableManager(_db, _db.itemReferences);
  $$EquipmentItemsTableTableManager get equipmentItems =>
      $$EquipmentItemsTableTableManager(_db, _db.equipmentItems);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db, _db.mediaAssets);
  $$GuideProgressEntriesTableTableManager get guideProgressEntries =>
      $$GuideProgressEntriesTableTableManager(_db, _db.guideProgressEntries);
  $$ChecklistEntriesTableTableManager get checklistEntries =>
      $$ChecklistEntriesTableTableManager(_db, _db.checklistEntries);
  $$SyncLogEntriesTableTableManager get syncLogEntries =>
      $$SyncLogEntriesTableTableManager(_db, _db.syncLogEntries);
  $$KeyValuesTableTableManager get keyValues => $$KeyValuesTableTableManager(_db, _db.keyValues);
}
