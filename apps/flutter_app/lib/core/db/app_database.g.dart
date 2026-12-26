// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AtlasRegionsTable extends AtlasRegions
    with TableInfo<$AtlasRegionsTable, AtlasRegion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AtlasRegionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('explore'),
  );
  static const VerificationMeta _accentTokenMeta = const VerificationMeta(
    'accentToken',
  );
  @override
  late final GeneratedColumn<String> accentToken = GeneratedColumn<String>(
    'accent_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<int> archivedAtUtc = GeneratedColumn<int>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    iconKey,
    accentToken,
    sortOrder,
    archivedAtUtc,
    source,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'atlas_regions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AtlasRegion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('accent_token')) {
      context.handle(
        _accentTokenMeta,
        accentToken.isAcceptableOrUnknown(
          data['accent_token']!,
          _accentTokenMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AtlasRegion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AtlasRegion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      accentToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_token'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at_utc'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $AtlasRegionsTable createAlias(String alias) {
    return $AtlasRegionsTable(attachedDatabase, alias);
  }
}

class AtlasRegion extends DataClass implements Insertable<AtlasRegion> {
  final String id;
  final String name;
  final String description;
  final String iconKey;
  final String? accentToken;
  final int sortOrder;
  final int? archivedAtUtc;
  final String source;
  final String updatedHlc;
  final int? deletedAtUtc;
  const AtlasRegion({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    this.accentToken,
    required this.sortOrder,
    this.archivedAtUtc,
    required this.source,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['icon_key'] = Variable<String>(iconKey);
    if (!nullToAbsent || accentToken != null) {
      map['accent_token'] = Variable<String>(accentToken);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<int>(archivedAtUtc);
    }
    map['source'] = Variable<String>(source);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  AtlasRegionsCompanion toCompanion(bool nullToAbsent) {
    return AtlasRegionsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      iconKey: Value(iconKey),
      accentToken: accentToken == null && nullToAbsent
          ? const Value.absent()
          : Value(accentToken),
      sortOrder: Value(sortOrder),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      source: Value(source),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory AtlasRegion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AtlasRegion(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      accentToken: serializer.fromJson<String?>(json['accentToken']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archivedAtUtc: serializer.fromJson<int?>(json['archivedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'iconKey': serializer.toJson<String>(iconKey),
      'accentToken': serializer.toJson<String?>(accentToken),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archivedAtUtc': serializer.toJson<int?>(archivedAtUtc),
      'source': serializer.toJson<String>(source),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  AtlasRegion copyWith({
    String? id,
    String? name,
    String? description,
    String? iconKey,
    Value<String?> accentToken = const Value.absent(),
    int? sortOrder,
    Value<int?> archivedAtUtc = const Value.absent(),
    String? source,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => AtlasRegion(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    iconKey: iconKey ?? this.iconKey,
    accentToken: accentToken.present ? accentToken.value : this.accentToken,
    sortOrder: sortOrder ?? this.sortOrder,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    source: source ?? this.source,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  AtlasRegion copyWithCompanion(AtlasRegionsCompanion data) {
    return AtlasRegion(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      accentToken: data.accentToken.present
          ? data.accentToken.value
          : this.accentToken,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AtlasRegion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentToken: $accentToken, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    iconKey,
    accentToken,
    sortOrder,
    archivedAtUtc,
    source,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AtlasRegion &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.iconKey == this.iconKey &&
          other.accentToken == this.accentToken &&
          other.sortOrder == this.sortOrder &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.source == this.source &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class AtlasRegionsCompanion extends UpdateCompanion<AtlasRegion> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> iconKey;
  final Value<String?> accentToken;
  final Value<int> sortOrder;
  final Value<int?> archivedAtUtc;
  final Value<String> source;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const AtlasRegionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentToken = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AtlasRegionsCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.accentToken = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       updatedHlc = Value(updatedHlc);
  static Insertable<AtlasRegion> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? iconKey,
    Expression<String>? accentToken,
    Expression<int>? sortOrder,
    Expression<int>? archivedAtUtc,
    Expression<String>? source,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (iconKey != null) 'icon_key': iconKey,
      if (accentToken != null) 'accent_token': accentToken,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (source != null) 'source': source,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AtlasRegionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? iconKey,
    Value<String?>? accentToken,
    Value<int>? sortOrder,
    Value<int?>? archivedAtUtc,
    Value<String>? source,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return AtlasRegionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      accentToken: accentToken ?? this.accentToken,
      sortOrder: sortOrder ?? this.sortOrder,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      source: source ?? this.source,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (accentToken.present) {
      map['accent_token'] = Variable<String>(accentToken.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<int>(archivedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AtlasRegionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('iconKey: $iconKey, ')
          ..write('accentToken: $accentToken, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AtlasErasTable extends AtlasEras
    with TableInfo<$AtlasErasTable, AtlasEra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AtlasErasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _regionIdMeta = const VerificationMeta(
    'regionId',
  );
  @override
  late final GeneratedColumn<String> regionId = GeneratedColumn<String>(
    'region_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES atlas_regions (id)',
    ),
  );
  static const VerificationMeta _notesMdMeta = const VerificationMeta(
    'notesMd',
  );
  @override
  late final GeneratedColumn<String> notesMd = GeneratedColumn<String>(
    'notes_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    subtitle,
    startDate,
    endDate,
    regionId,
    notesMd,
    source,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'atlas_eras';
  @override
  VerificationContext validateIntegrity(
    Insertable<AtlasEra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('region_id')) {
      context.handle(
        _regionIdMeta,
        regionId.isAcceptableOrUnknown(data['region_id']!, _regionIdMeta),
      );
    }
    if (data.containsKey('notes_md')) {
      context.handle(
        _notesMdMeta,
        notesMd.isAcceptableOrUnknown(data['notes_md']!, _notesMdMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AtlasEra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AtlasEra(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      regionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_id'],
      ),
      notesMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_md'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $AtlasErasTable createAlias(String alias) {
    return $AtlasErasTable(attachedDatabase, alias);
  }
}

class AtlasEra extends DataClass implements Insertable<AtlasEra> {
  final String id;
  final String title;
  final String subtitle;
  final String startDate;
  final String? endDate;
  final String? regionId;
  final String notesMd;
  final String source;
  final String updatedHlc;
  final int? deletedAtUtc;
  const AtlasEra({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.startDate,
    this.endDate,
    this.regionId,
    required this.notesMd,
    required this.source,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || regionId != null) {
      map['region_id'] = Variable<String>(regionId);
    }
    map['notes_md'] = Variable<String>(notesMd);
    map['source'] = Variable<String>(source);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  AtlasErasCompanion toCompanion(bool nullToAbsent) {
    return AtlasErasCompanion(
      id: Value(id),
      title: Value(title),
      subtitle: Value(subtitle),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      regionId: regionId == null && nullToAbsent
          ? const Value.absent()
          : Value(regionId),
      notesMd: Value(notesMd),
      source: Value(source),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory AtlasEra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AtlasEra(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      regionId: serializer.fromJson<String?>(json['regionId']),
      notesMd: serializer.fromJson<String>(json['notesMd']),
      source: serializer.fromJson<String>(json['source']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'regionId': serializer.toJson<String?>(regionId),
      'notesMd': serializer.toJson<String>(notesMd),
      'source': serializer.toJson<String>(source),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  AtlasEra copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    Value<String?> regionId = const Value.absent(),
    String? notesMd,
    String? source,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => AtlasEra(
    id: id ?? this.id,
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    regionId: regionId.present ? regionId.value : this.regionId,
    notesMd: notesMd ?? this.notesMd,
    source: source ?? this.source,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  AtlasEra copyWithCompanion(AtlasErasCompanion data) {
    return AtlasEra(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      regionId: data.regionId.present ? data.regionId.value : this.regionId,
      notesMd: data.notesMd.present ? data.notesMd.value : this.notesMd,
      source: data.source.present ? data.source.value : this.source,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AtlasEra(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('regionId: $regionId, ')
          ..write('notesMd: $notesMd, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    subtitle,
    startDate,
    endDate,
    regionId,
    notesMd,
    source,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AtlasEra &&
          other.id == this.id &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.regionId == this.regionId &&
          other.notesMd == this.notesMd &&
          other.source == this.source &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class AtlasErasCompanion extends UpdateCompanion<AtlasEra> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String?> regionId;
  final Value<String> notesMd;
  final Value<String> source;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const AtlasErasCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.regionId = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AtlasErasCompanion.insert({
    required String id,
    required String title,
    this.subtitle = const Value.absent(),
    required String startDate,
    this.endDate = const Value.absent(),
    this.regionId = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.source = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       startDate = Value(startDate),
       updatedHlc = Value(updatedHlc);
  static Insertable<AtlasEra> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? regionId,
    Expression<String>? notesMd,
    Expression<String>? source,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (regionId != null) 'region_id': regionId,
      if (notesMd != null) 'notes_md': notesMd,
      if (source != null) 'source': source,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AtlasErasCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? subtitle,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<String?>? regionId,
    Value<String>? notesMd,
    Value<String>? source,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return AtlasErasCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      regionId: regionId ?? this.regionId,
      notesMd: notesMd ?? this.notesMd,
      source: source ?? this.source,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (regionId.present) {
      map['region_id'] = Variable<String>(regionId.value);
    }
    if (notesMd.present) {
      map['notes_md'] = Variable<String>(notesMd.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AtlasErasCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('regionId: $regionId, ')
          ..write('notesMd: $notesMd, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AtlasGoalsTable extends AtlasGoals
    with TableInfo<$AtlasGoalsTable, AtlasGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AtlasGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionIdMeta = const VerificationMeta(
    'regionId',
  );
  @override
  late final GeneratedColumn<String> regionId = GeneratedColumn<String>(
    'region_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES atlas_regions (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMdMeta = const VerificationMeta(
    'descriptionMd',
  );
  @override
  late final GeneratedColumn<String> descriptionMd = GeneratedColumn<String>(
    'description_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _achievedAtUtcMeta = const VerificationMeta(
    'achievedAtUtc',
  );
  @override
  late final GeneratedColumn<int> achievedAtUtc = GeneratedColumn<int>(
    'achieved_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressModeMeta = const VerificationMeta(
    'progressMode',
  );
  @override
  late final GeneratedColumn<String> progressMode = GeneratedColumn<String>(
    'progress_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _manualProgressPctMeta = const VerificationMeta(
    'manualProgressPct',
  );
  @override
  late final GeneratedColumn<double> manualProgressPct =
      GeneratedColumn<double>(
        'manual_progress_pct',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _metricRuleJsonMeta = const VerificationMeta(
    'metricRuleJson',
  );
  @override
  late final GeneratedColumn<String> metricRuleJson = GeneratedColumn<String>(
    'metric_rule_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    regionId,
    title,
    descriptionMd,
    status,
    targetDate,
    achievedAtUtc,
    progressMode,
    manualProgressPct,
    metricRuleJson,
    isPrivate,
    source,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'atlas_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AtlasGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('region_id')) {
      context.handle(
        _regionIdMeta,
        regionId.isAcceptableOrUnknown(data['region_id']!, _regionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_regionIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description_md')) {
      context.handle(
        _descriptionMdMeta,
        descriptionMd.isAcceptableOrUnknown(
          data['description_md']!,
          _descriptionMdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('achieved_at_utc')) {
      context.handle(
        _achievedAtUtcMeta,
        achievedAtUtc.isAcceptableOrUnknown(
          data['achieved_at_utc']!,
          _achievedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('progress_mode')) {
      context.handle(
        _progressModeMeta,
        progressMode.isAcceptableOrUnknown(
          data['progress_mode']!,
          _progressModeMeta,
        ),
      );
    }
    if (data.containsKey('manual_progress_pct')) {
      context.handle(
        _manualProgressPctMeta,
        manualProgressPct.isAcceptableOrUnknown(
          data['manual_progress_pct']!,
          _manualProgressPctMeta,
        ),
      );
    }
    if (data.containsKey('metric_rule_json')) {
      context.handle(
        _metricRuleJsonMeta,
        metricRuleJson.isAcceptableOrUnknown(
          data['metric_rule_json']!,
          _metricRuleJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AtlasGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AtlasGoal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      regionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      descriptionMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_md'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      achievedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}achieved_at_utc'],
      ),
      progressMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress_mode'],
      )!,
      manualProgressPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_progress_pct'],
      )!,
      metricRuleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_rule_json'],
      ),
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $AtlasGoalsTable createAlias(String alias) {
    return $AtlasGoalsTable(attachedDatabase, alias);
  }
}

class AtlasGoal extends DataClass implements Insertable<AtlasGoal> {
  final String id;
  final String regionId;
  final String title;
  final String descriptionMd;
  final String status;
  final String? targetDate;
  final int? achievedAtUtc;
  final String progressMode;
  final double manualProgressPct;
  final String? metricRuleJson;
  final bool isPrivate;
  final String source;
  final String updatedHlc;
  final int? deletedAtUtc;
  const AtlasGoal({
    required this.id,
    required this.regionId,
    required this.title,
    required this.descriptionMd,
    required this.status,
    this.targetDate,
    this.achievedAtUtc,
    required this.progressMode,
    required this.manualProgressPct,
    this.metricRuleJson,
    required this.isPrivate,
    required this.source,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['region_id'] = Variable<String>(regionId);
    map['title'] = Variable<String>(title);
    map['description_md'] = Variable<String>(descriptionMd);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || achievedAtUtc != null) {
      map['achieved_at_utc'] = Variable<int>(achievedAtUtc);
    }
    map['progress_mode'] = Variable<String>(progressMode);
    map['manual_progress_pct'] = Variable<double>(manualProgressPct);
    if (!nullToAbsent || metricRuleJson != null) {
      map['metric_rule_json'] = Variable<String>(metricRuleJson);
    }
    map['is_private'] = Variable<bool>(isPrivate);
    map['source'] = Variable<String>(source);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  AtlasGoalsCompanion toCompanion(bool nullToAbsent) {
    return AtlasGoalsCompanion(
      id: Value(id),
      regionId: Value(regionId),
      title: Value(title),
      descriptionMd: Value(descriptionMd),
      status: Value(status),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      achievedAtUtc: achievedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedAtUtc),
      progressMode: Value(progressMode),
      manualProgressPct: Value(manualProgressPct),
      metricRuleJson: metricRuleJson == null && nullToAbsent
          ? const Value.absent()
          : Value(metricRuleJson),
      isPrivate: Value(isPrivate),
      source: Value(source),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory AtlasGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AtlasGoal(
      id: serializer.fromJson<String>(json['id']),
      regionId: serializer.fromJson<String>(json['regionId']),
      title: serializer.fromJson<String>(json['title']),
      descriptionMd: serializer.fromJson<String>(json['descriptionMd']),
      status: serializer.fromJson<String>(json['status']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      achievedAtUtc: serializer.fromJson<int?>(json['achievedAtUtc']),
      progressMode: serializer.fromJson<String>(json['progressMode']),
      manualProgressPct: serializer.fromJson<double>(json['manualProgressPct']),
      metricRuleJson: serializer.fromJson<String?>(json['metricRuleJson']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      source: serializer.fromJson<String>(json['source']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'regionId': serializer.toJson<String>(regionId),
      'title': serializer.toJson<String>(title),
      'descriptionMd': serializer.toJson<String>(descriptionMd),
      'status': serializer.toJson<String>(status),
      'targetDate': serializer.toJson<String?>(targetDate),
      'achievedAtUtc': serializer.toJson<int?>(achievedAtUtc),
      'progressMode': serializer.toJson<String>(progressMode),
      'manualProgressPct': serializer.toJson<double>(manualProgressPct),
      'metricRuleJson': serializer.toJson<String?>(metricRuleJson),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'source': serializer.toJson<String>(source),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  AtlasGoal copyWith({
    String? id,
    String? regionId,
    String? title,
    String? descriptionMd,
    String? status,
    Value<String?> targetDate = const Value.absent(),
    Value<int?> achievedAtUtc = const Value.absent(),
    String? progressMode,
    double? manualProgressPct,
    Value<String?> metricRuleJson = const Value.absent(),
    bool? isPrivate,
    String? source,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => AtlasGoal(
    id: id ?? this.id,
    regionId: regionId ?? this.regionId,
    title: title ?? this.title,
    descriptionMd: descriptionMd ?? this.descriptionMd,
    status: status ?? this.status,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    achievedAtUtc: achievedAtUtc.present
        ? achievedAtUtc.value
        : this.achievedAtUtc,
    progressMode: progressMode ?? this.progressMode,
    manualProgressPct: manualProgressPct ?? this.manualProgressPct,
    metricRuleJson: metricRuleJson.present
        ? metricRuleJson.value
        : this.metricRuleJson,
    isPrivate: isPrivate ?? this.isPrivate,
    source: source ?? this.source,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  AtlasGoal copyWithCompanion(AtlasGoalsCompanion data) {
    return AtlasGoal(
      id: data.id.present ? data.id.value : this.id,
      regionId: data.regionId.present ? data.regionId.value : this.regionId,
      title: data.title.present ? data.title.value : this.title,
      descriptionMd: data.descriptionMd.present
          ? data.descriptionMd.value
          : this.descriptionMd,
      status: data.status.present ? data.status.value : this.status,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      achievedAtUtc: data.achievedAtUtc.present
          ? data.achievedAtUtc.value
          : this.achievedAtUtc,
      progressMode: data.progressMode.present
          ? data.progressMode.value
          : this.progressMode,
      manualProgressPct: data.manualProgressPct.present
          ? data.manualProgressPct.value
          : this.manualProgressPct,
      metricRuleJson: data.metricRuleJson.present
          ? data.metricRuleJson.value
          : this.metricRuleJson,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      source: data.source.present ? data.source.value : this.source,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AtlasGoal(')
          ..write('id: $id, ')
          ..write('regionId: $regionId, ')
          ..write('title: $title, ')
          ..write('descriptionMd: $descriptionMd, ')
          ..write('status: $status, ')
          ..write('targetDate: $targetDate, ')
          ..write('achievedAtUtc: $achievedAtUtc, ')
          ..write('progressMode: $progressMode, ')
          ..write('manualProgressPct: $manualProgressPct, ')
          ..write('metricRuleJson: $metricRuleJson, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    regionId,
    title,
    descriptionMd,
    status,
    targetDate,
    achievedAtUtc,
    progressMode,
    manualProgressPct,
    metricRuleJson,
    isPrivate,
    source,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AtlasGoal &&
          other.id == this.id &&
          other.regionId == this.regionId &&
          other.title == this.title &&
          other.descriptionMd == this.descriptionMd &&
          other.status == this.status &&
          other.targetDate == this.targetDate &&
          other.achievedAtUtc == this.achievedAtUtc &&
          other.progressMode == this.progressMode &&
          other.manualProgressPct == this.manualProgressPct &&
          other.metricRuleJson == this.metricRuleJson &&
          other.isPrivate == this.isPrivate &&
          other.source == this.source &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class AtlasGoalsCompanion extends UpdateCompanion<AtlasGoal> {
  final Value<String> id;
  final Value<String> regionId;
  final Value<String> title;
  final Value<String> descriptionMd;
  final Value<String> status;
  final Value<String?> targetDate;
  final Value<int?> achievedAtUtc;
  final Value<String> progressMode;
  final Value<double> manualProgressPct;
  final Value<String?> metricRuleJson;
  final Value<bool> isPrivate;
  final Value<String> source;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const AtlasGoalsCompanion({
    this.id = const Value.absent(),
    this.regionId = const Value.absent(),
    this.title = const Value.absent(),
    this.descriptionMd = const Value.absent(),
    this.status = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.achievedAtUtc = const Value.absent(),
    this.progressMode = const Value.absent(),
    this.manualProgressPct = const Value.absent(),
    this.metricRuleJson = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AtlasGoalsCompanion.insert({
    required String id,
    required String regionId,
    required String title,
    this.descriptionMd = const Value.absent(),
    this.status = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.achievedAtUtc = const Value.absent(),
    this.progressMode = const Value.absent(),
    this.manualProgressPct = const Value.absent(),
    this.metricRuleJson = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.source = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       regionId = Value(regionId),
       title = Value(title),
       updatedHlc = Value(updatedHlc);
  static Insertable<AtlasGoal> custom({
    Expression<String>? id,
    Expression<String>? regionId,
    Expression<String>? title,
    Expression<String>? descriptionMd,
    Expression<String>? status,
    Expression<String>? targetDate,
    Expression<int>? achievedAtUtc,
    Expression<String>? progressMode,
    Expression<double>? manualProgressPct,
    Expression<String>? metricRuleJson,
    Expression<bool>? isPrivate,
    Expression<String>? source,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (regionId != null) 'region_id': regionId,
      if (title != null) 'title': title,
      if (descriptionMd != null) 'description_md': descriptionMd,
      if (status != null) 'status': status,
      if (targetDate != null) 'target_date': targetDate,
      if (achievedAtUtc != null) 'achieved_at_utc': achievedAtUtc,
      if (progressMode != null) 'progress_mode': progressMode,
      if (manualProgressPct != null) 'manual_progress_pct': manualProgressPct,
      if (metricRuleJson != null) 'metric_rule_json': metricRuleJson,
      if (isPrivate != null) 'is_private': isPrivate,
      if (source != null) 'source': source,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AtlasGoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? regionId,
    Value<String>? title,
    Value<String>? descriptionMd,
    Value<String>? status,
    Value<String?>? targetDate,
    Value<int?>? achievedAtUtc,
    Value<String>? progressMode,
    Value<double>? manualProgressPct,
    Value<String?>? metricRuleJson,
    Value<bool>? isPrivate,
    Value<String>? source,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return AtlasGoalsCompanion(
      id: id ?? this.id,
      regionId: regionId ?? this.regionId,
      title: title ?? this.title,
      descriptionMd: descriptionMd ?? this.descriptionMd,
      status: status ?? this.status,
      targetDate: targetDate ?? this.targetDate,
      achievedAtUtc: achievedAtUtc ?? this.achievedAtUtc,
      progressMode: progressMode ?? this.progressMode,
      manualProgressPct: manualProgressPct ?? this.manualProgressPct,
      metricRuleJson: metricRuleJson ?? this.metricRuleJson,
      isPrivate: isPrivate ?? this.isPrivate,
      source: source ?? this.source,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (regionId.present) {
      map['region_id'] = Variable<String>(regionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (descriptionMd.present) {
      map['description_md'] = Variable<String>(descriptionMd.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (achievedAtUtc.present) {
      map['achieved_at_utc'] = Variable<int>(achievedAtUtc.value);
    }
    if (progressMode.present) {
      map['progress_mode'] = Variable<String>(progressMode.value);
    }
    if (manualProgressPct.present) {
      map['manual_progress_pct'] = Variable<double>(manualProgressPct.value);
    }
    if (metricRuleJson.present) {
      map['metric_rule_json'] = Variable<String>(metricRuleJson.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AtlasGoalsCompanion(')
          ..write('id: $id, ')
          ..write('regionId: $regionId, ')
          ..write('title: $title, ')
          ..write('descriptionMd: $descriptionMd, ')
          ..write('status: $status, ')
          ..write('targetDate: $targetDate, ')
          ..write('achievedAtUtc: $achievedAtUtc, ')
          ..write('progressMode: $progressMode, ')
          ..write('manualProgressPct: $manualProgressPct, ')
          ..write('metricRuleJson: $metricRuleJson, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AtlasMilestonesTable extends AtlasMilestones
    with TableInfo<$AtlasMilestonesTable, AtlasMilestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AtlasMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES atlas_goals (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtUtcMeta = const VerificationMeta(
    'completedAtUtc',
  );
  @override
  late final GeneratedColumn<int> completedAtUtc = GeneratedColumn<int>(
    'completed_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    title,
    description,
    targetDate,
    completedAtUtc,
    sortOrder,
    source,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'atlas_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<AtlasMilestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('completed_at_utc')) {
      context.handle(
        _completedAtUtcMeta,
        completedAtUtc.isAcceptableOrUnknown(
          data['completed_at_utc']!,
          _completedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AtlasMilestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AtlasMilestone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      completedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_utc'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $AtlasMilestonesTable createAlias(String alias) {
    return $AtlasMilestonesTable(attachedDatabase, alias);
  }
}

class AtlasMilestone extends DataClass implements Insertable<AtlasMilestone> {
  final String id;
  final String goalId;
  final String title;
  final String description;
  final String? targetDate;
  final int? completedAtUtc;
  final int sortOrder;
  final String source;
  final String updatedHlc;
  final int? deletedAtUtc;
  const AtlasMilestone({
    required this.id,
    required this.goalId,
    required this.title,
    required this.description,
    this.targetDate,
    this.completedAtUtc,
    required this.sortOrder,
    required this.source,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || completedAtUtc != null) {
      map['completed_at_utc'] = Variable<int>(completedAtUtc);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['source'] = Variable<String>(source);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  AtlasMilestonesCompanion toCompanion(bool nullToAbsent) {
    return AtlasMilestonesCompanion(
      id: Value(id),
      goalId: Value(goalId),
      title: Value(title),
      description: Value(description),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      completedAtUtc: completedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtUtc),
      sortOrder: Value(sortOrder),
      source: Value(source),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory AtlasMilestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AtlasMilestone(
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      completedAtUtc: serializer.fromJson<int?>(json['completedAtUtc']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      source: serializer.fromJson<String>(json['source']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'targetDate': serializer.toJson<String?>(targetDate),
      'completedAtUtc': serializer.toJson<int?>(completedAtUtc),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'source': serializer.toJson<String>(source),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  AtlasMilestone copyWith({
    String? id,
    String? goalId,
    String? title,
    String? description,
    Value<String?> targetDate = const Value.absent(),
    Value<int?> completedAtUtc = const Value.absent(),
    int? sortOrder,
    String? source,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => AtlasMilestone(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    title: title ?? this.title,
    description: description ?? this.description,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    completedAtUtc: completedAtUtc.present
        ? completedAtUtc.value
        : this.completedAtUtc,
    sortOrder: sortOrder ?? this.sortOrder,
    source: source ?? this.source,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  AtlasMilestone copyWithCompanion(AtlasMilestonesCompanion data) {
    return AtlasMilestone(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      completedAtUtc: data.completedAtUtc.present
          ? data.completedAtUtc.value
          : this.completedAtUtc,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      source: data.source.present ? data.source.value : this.source,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AtlasMilestone(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDate: $targetDate, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    goalId,
    title,
    description,
    targetDate,
    completedAtUtc,
    sortOrder,
    source,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AtlasMilestone &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.title == this.title &&
          other.description == this.description &&
          other.targetDate == this.targetDate &&
          other.completedAtUtc == this.completedAtUtc &&
          other.sortOrder == this.sortOrder &&
          other.source == this.source &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class AtlasMilestonesCompanion extends UpdateCompanion<AtlasMilestone> {
  final Value<String> id;
  final Value<String> goalId;
  final Value<String> title;
  final Value<String> description;
  final Value<String?> targetDate;
  final Value<int?> completedAtUtc;
  final Value<int> sortOrder;
  final Value<String> source;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const AtlasMilestonesCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AtlasMilestonesCompanion.insert({
    required String id,
    required String goalId,
    required String title,
    this.description = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.source = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       goalId = Value(goalId),
       title = Value(title),
       updatedHlc = Value(updatedHlc);
  static Insertable<AtlasMilestone> custom({
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? targetDate,
    Expression<int>? completedAtUtc,
    Expression<int>? sortOrder,
    Expression<String>? source,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (targetDate != null) 'target_date': targetDate,
      if (completedAtUtc != null) 'completed_at_utc': completedAtUtc,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (source != null) 'source': source,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AtlasMilestonesCompanion copyWith({
    Value<String>? id,
    Value<String>? goalId,
    Value<String>? title,
    Value<String>? description,
    Value<String?>? targetDate,
    Value<int?>? completedAtUtc,
    Value<int>? sortOrder,
    Value<String>? source,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return AtlasMilestonesCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      sortOrder: sortOrder ?? this.sortOrder,
      source: source ?? this.source,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (completedAtUtc.present) {
      map['completed_at_utc'] = Variable<int>(completedAtUtc.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AtlasMilestonesCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDate: $targetDate, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalDaysTable extends JournalDays
    with TableInfo<$JournalDaysTable, JournalDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMdMeta = const VerificationMeta('bodyMd');
  @override
  late final GeneratedColumn<String> bodyMd = GeneratedColumn<String>(
    'body_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _encryptedPayloadMeta = const VerificationMeta(
    'encryptedPayload',
  );
  @override
  late final GeneratedColumn<String> encryptedPayload = GeneratedColumn<String>(
    'encrypted_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    logicalDate,
    bodyMd,
    isPrivate,
    encryptedPayload,
    wordCount,
    source,
    createdAtUtc,
    updatedAtUtc,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('body_md')) {
      context.handle(
        _bodyMdMeta,
        bodyMd.isAcceptableOrUnknown(data['body_md']!, _bodyMdMeta),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('encrypted_payload')) {
      context.handle(
        _encryptedPayloadMeta,
        encryptedPayload.isAcceptableOrUnknown(
          data['encrypted_payload']!,
          _encryptedPayloadMeta,
        ),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {logicalDate};
  @override
  JournalDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalDay(
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      bodyMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_md'],
      )!,
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      encryptedPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_payload'],
      ),
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $JournalDaysTable createAlias(String alias) {
    return $JournalDaysTable(attachedDatabase, alias);
  }
}

class JournalDay extends DataClass implements Insertable<JournalDay> {
  final String logicalDate;
  final String bodyMd;
  final bool isPrivate;
  final String? encryptedPayload;
  final int wordCount;
  final String source;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String updatedHlc;
  final int? deletedAtUtc;
  const JournalDay({
    required this.logicalDate,
    required this.bodyMd,
    required this.isPrivate,
    this.encryptedPayload,
    required this.wordCount,
    required this.source,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['logical_date'] = Variable<String>(logicalDate);
    map['body_md'] = Variable<String>(bodyMd);
    map['is_private'] = Variable<bool>(isPrivate);
    if (!nullToAbsent || encryptedPayload != null) {
      map['encrypted_payload'] = Variable<String>(encryptedPayload);
    }
    map['word_count'] = Variable<int>(wordCount);
    map['source'] = Variable<String>(source);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  JournalDaysCompanion toCompanion(bool nullToAbsent) {
    return JournalDaysCompanion(
      logicalDate: Value(logicalDate),
      bodyMd: Value(bodyMd),
      isPrivate: Value(isPrivate),
      encryptedPayload: encryptedPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(encryptedPayload),
      wordCount: Value(wordCount),
      source: Value(source),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory JournalDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalDay(
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      bodyMd: serializer.fromJson<String>(json['bodyMd']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      encryptedPayload: serializer.fromJson<String?>(json['encryptedPayload']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      source: serializer.fromJson<String>(json['source']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'logicalDate': serializer.toJson<String>(logicalDate),
      'bodyMd': serializer.toJson<String>(bodyMd),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'encryptedPayload': serializer.toJson<String?>(encryptedPayload),
      'wordCount': serializer.toJson<int>(wordCount),
      'source': serializer.toJson<String>(source),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  JournalDay copyWith({
    String? logicalDate,
    String? bodyMd,
    bool? isPrivate,
    Value<String?> encryptedPayload = const Value.absent(),
    int? wordCount,
    String? source,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => JournalDay(
    logicalDate: logicalDate ?? this.logicalDate,
    bodyMd: bodyMd ?? this.bodyMd,
    isPrivate: isPrivate ?? this.isPrivate,
    encryptedPayload: encryptedPayload.present
        ? encryptedPayload.value
        : this.encryptedPayload,
    wordCount: wordCount ?? this.wordCount,
    source: source ?? this.source,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  JournalDay copyWithCompanion(JournalDaysCompanion data) {
    return JournalDay(
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      bodyMd: data.bodyMd.present ? data.bodyMd.value : this.bodyMd,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      encryptedPayload: data.encryptedPayload.present
          ? data.encryptedPayload.value
          : this.encryptedPayload,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      source: data.source.present ? data.source.value : this.source,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalDay(')
          ..write('logicalDate: $logicalDate, ')
          ..write('bodyMd: $bodyMd, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    logicalDate,
    bodyMd,
    isPrivate,
    encryptedPayload,
    wordCount,
    source,
    createdAtUtc,
    updatedAtUtc,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalDay &&
          other.logicalDate == this.logicalDate &&
          other.bodyMd == this.bodyMd &&
          other.isPrivate == this.isPrivate &&
          other.encryptedPayload == this.encryptedPayload &&
          other.wordCount == this.wordCount &&
          other.source == this.source &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class JournalDaysCompanion extends UpdateCompanion<JournalDay> {
  final Value<String> logicalDate;
  final Value<String> bodyMd;
  final Value<bool> isPrivate;
  final Value<String?> encryptedPayload;
  final Value<int> wordCount;
  final Value<String> source;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const JournalDaysCompanion({
    this.logicalDate = const Value.absent(),
    this.bodyMd = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalDaysCompanion.insert({
    required String logicalDate,
    this.bodyMd = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.source = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : logicalDate = Value(logicalDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<JournalDay> custom({
    Expression<String>? logicalDate,
    Expression<String>? bodyMd,
    Expression<bool>? isPrivate,
    Expression<String>? encryptedPayload,
    Expression<int>? wordCount,
    Expression<String>? source,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (logicalDate != null) 'logical_date': logicalDate,
      if (bodyMd != null) 'body_md': bodyMd,
      if (isPrivate != null) 'is_private': isPrivate,
      if (encryptedPayload != null) 'encrypted_payload': encryptedPayload,
      if (wordCount != null) 'word_count': wordCount,
      if (source != null) 'source': source,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalDaysCompanion copyWith({
    Value<String>? logicalDate,
    Value<String>? bodyMd,
    Value<bool>? isPrivate,
    Value<String?>? encryptedPayload,
    Value<int>? wordCount,
    Value<String>? source,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return JournalDaysCompanion(
      logicalDate: logicalDate ?? this.logicalDate,
      bodyMd: bodyMd ?? this.bodyMd,
      isPrivate: isPrivate ?? this.isPrivate,
      encryptedPayload: encryptedPayload ?? this.encryptedPayload,
      wordCount: wordCount ?? this.wordCount,
      source: source ?? this.source,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (bodyMd.present) {
      map['body_md'] = Variable<String>(bodyMd.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (encryptedPayload.present) {
      map['encrypted_payload'] = Variable<String>(encryptedPayload.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalDaysCompanion(')
          ..write('logicalDate: $logicalDate, ')
          ..write('bodyMd: $bodyMd, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('wordCount: $wordCount, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalConflictsTable extends JournalConflicts
    with TableInfo<$JournalConflictsTable, JournalConflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journal_days (logical_date)',
    ),
  );
  static const VerificationMeta _conflictingBodyMdMeta = const VerificationMeta(
    'conflictingBodyMd',
  );
  @override
  late final GeneratedColumn<String> conflictingBodyMd =
      GeneratedColumn<String>(
        'conflicting_body_md',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceDeviceMeta = const VerificationMeta(
    'sourceDevice',
  );
  @override
  late final GeneratedColumn<String> sourceDevice = GeneratedColumn<String>(
    'source_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceHlcMeta = const VerificationMeta(
    'sourceHlc',
  );
  @override
  late final GeneratedColumn<String> sourceHlc = GeneratedColumn<String>(
    'source_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtUtcMeta = const VerificationMeta(
    'resolvedAtUtc',
  );
  @override
  late final GeneratedColumn<int> resolvedAtUtc = GeneratedColumn<int>(
    'resolved_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    logicalDate,
    conflictingBodyMd,
    sourceDevice,
    sourceHlc,
    resolvedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalConflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('conflicting_body_md')) {
      context.handle(
        _conflictingBodyMdMeta,
        conflictingBodyMd.isAcceptableOrUnknown(
          data['conflicting_body_md']!,
          _conflictingBodyMdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conflictingBodyMdMeta);
    }
    if (data.containsKey('source_device')) {
      context.handle(
        _sourceDeviceMeta,
        sourceDevice.isAcceptableOrUnknown(
          data['source_device']!,
          _sourceDeviceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceDeviceMeta);
    }
    if (data.containsKey('source_hlc')) {
      context.handle(
        _sourceHlcMeta,
        sourceHlc.isAcceptableOrUnknown(data['source_hlc']!, _sourceHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceHlcMeta);
    }
    if (data.containsKey('resolved_at_utc')) {
      context.handle(
        _resolvedAtUtcMeta,
        resolvedAtUtc.isAcceptableOrUnknown(
          data['resolved_at_utc']!,
          _resolvedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalConflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalConflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      conflictingBodyMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conflicting_body_md'],
      )!,
      sourceDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_device'],
      )!,
      sourceHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_hlc'],
      )!,
      resolvedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolved_at_utc'],
      ),
    );
  }

  @override
  $JournalConflictsTable createAlias(String alias) {
    return $JournalConflictsTable(attachedDatabase, alias);
  }
}

class JournalConflict extends DataClass implements Insertable<JournalConflict> {
  final String id;
  final String logicalDate;
  final String conflictingBodyMd;
  final String sourceDevice;
  final String sourceHlc;
  final int? resolvedAtUtc;
  const JournalConflict({
    required this.id,
    required this.logicalDate,
    required this.conflictingBodyMd,
    required this.sourceDevice,
    required this.sourceHlc,
    this.resolvedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['logical_date'] = Variable<String>(logicalDate);
    map['conflicting_body_md'] = Variable<String>(conflictingBodyMd);
    map['source_device'] = Variable<String>(sourceDevice);
    map['source_hlc'] = Variable<String>(sourceHlc);
    if (!nullToAbsent || resolvedAtUtc != null) {
      map['resolved_at_utc'] = Variable<int>(resolvedAtUtc);
    }
    return map;
  }

  JournalConflictsCompanion toCompanion(bool nullToAbsent) {
    return JournalConflictsCompanion(
      id: Value(id),
      logicalDate: Value(logicalDate),
      conflictingBodyMd: Value(conflictingBodyMd),
      sourceDevice: Value(sourceDevice),
      sourceHlc: Value(sourceHlc),
      resolvedAtUtc: resolvedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAtUtc),
    );
  }

  factory JournalConflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalConflict(
      id: serializer.fromJson<String>(json['id']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      conflictingBodyMd: serializer.fromJson<String>(json['conflictingBodyMd']),
      sourceDevice: serializer.fromJson<String>(json['sourceDevice']),
      sourceHlc: serializer.fromJson<String>(json['sourceHlc']),
      resolvedAtUtc: serializer.fromJson<int?>(json['resolvedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'conflictingBodyMd': serializer.toJson<String>(conflictingBodyMd),
      'sourceDevice': serializer.toJson<String>(sourceDevice),
      'sourceHlc': serializer.toJson<String>(sourceHlc),
      'resolvedAtUtc': serializer.toJson<int?>(resolvedAtUtc),
    };
  }

  JournalConflict copyWith({
    String? id,
    String? logicalDate,
    String? conflictingBodyMd,
    String? sourceDevice,
    String? sourceHlc,
    Value<int?> resolvedAtUtc = const Value.absent(),
  }) => JournalConflict(
    id: id ?? this.id,
    logicalDate: logicalDate ?? this.logicalDate,
    conflictingBodyMd: conflictingBodyMd ?? this.conflictingBodyMd,
    sourceDevice: sourceDevice ?? this.sourceDevice,
    sourceHlc: sourceHlc ?? this.sourceHlc,
    resolvedAtUtc: resolvedAtUtc.present
        ? resolvedAtUtc.value
        : this.resolvedAtUtc,
  );
  JournalConflict copyWithCompanion(JournalConflictsCompanion data) {
    return JournalConflict(
      id: data.id.present ? data.id.value : this.id,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      conflictingBodyMd: data.conflictingBodyMd.present
          ? data.conflictingBodyMd.value
          : this.conflictingBodyMd,
      sourceDevice: data.sourceDevice.present
          ? data.sourceDevice.value
          : this.sourceDevice,
      sourceHlc: data.sourceHlc.present ? data.sourceHlc.value : this.sourceHlc,
      resolvedAtUtc: data.resolvedAtUtc.present
          ? data.resolvedAtUtc.value
          : this.resolvedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalConflict(')
          ..write('id: $id, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('conflictingBodyMd: $conflictingBodyMd, ')
          ..write('sourceDevice: $sourceDevice, ')
          ..write('sourceHlc: $sourceHlc, ')
          ..write('resolvedAtUtc: $resolvedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    logicalDate,
    conflictingBodyMd,
    sourceDevice,
    sourceHlc,
    resolvedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalConflict &&
          other.id == this.id &&
          other.logicalDate == this.logicalDate &&
          other.conflictingBodyMd == this.conflictingBodyMd &&
          other.sourceDevice == this.sourceDevice &&
          other.sourceHlc == this.sourceHlc &&
          other.resolvedAtUtc == this.resolvedAtUtc);
}

class JournalConflictsCompanion extends UpdateCompanion<JournalConflict> {
  final Value<String> id;
  final Value<String> logicalDate;
  final Value<String> conflictingBodyMd;
  final Value<String> sourceDevice;
  final Value<String> sourceHlc;
  final Value<int?> resolvedAtUtc;
  final Value<int> rowid;
  const JournalConflictsCompanion({
    this.id = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.conflictingBodyMd = const Value.absent(),
    this.sourceDevice = const Value.absent(),
    this.sourceHlc = const Value.absent(),
    this.resolvedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalConflictsCompanion.insert({
    required String id,
    required String logicalDate,
    required String conflictingBodyMd,
    required String sourceDevice,
    required String sourceHlc,
    this.resolvedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       logicalDate = Value(logicalDate),
       conflictingBodyMd = Value(conflictingBodyMd),
       sourceDevice = Value(sourceDevice),
       sourceHlc = Value(sourceHlc);
  static Insertable<JournalConflict> custom({
    Expression<String>? id,
    Expression<String>? logicalDate,
    Expression<String>? conflictingBodyMd,
    Expression<String>? sourceDevice,
    Expression<String>? sourceHlc,
    Expression<int>? resolvedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (conflictingBodyMd != null) 'conflicting_body_md': conflictingBodyMd,
      if (sourceDevice != null) 'source_device': sourceDevice,
      if (sourceHlc != null) 'source_hlc': sourceHlc,
      if (resolvedAtUtc != null) 'resolved_at_utc': resolvedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalConflictsCompanion copyWith({
    Value<String>? id,
    Value<String>? logicalDate,
    Value<String>? conflictingBodyMd,
    Value<String>? sourceDevice,
    Value<String>? sourceHlc,
    Value<int?>? resolvedAtUtc,
    Value<int>? rowid,
  }) {
    return JournalConflictsCompanion(
      id: id ?? this.id,
      logicalDate: logicalDate ?? this.logicalDate,
      conflictingBodyMd: conflictingBodyMd ?? this.conflictingBodyMd,
      sourceDevice: sourceDevice ?? this.sourceDevice,
      sourceHlc: sourceHlc ?? this.sourceHlc,
      resolvedAtUtc: resolvedAtUtc ?? this.resolvedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (conflictingBodyMd.present) {
      map['conflicting_body_md'] = Variable<String>(conflictingBodyMd.value);
    }
    if (sourceDevice.present) {
      map['source_device'] = Variable<String>(sourceDevice.value);
    }
    if (sourceHlc.present) {
      map['source_hlc'] = Variable<String>(sourceHlc.value);
    }
    if (resolvedAtUtc.present) {
      map['resolved_at_utc'] = Variable<int>(resolvedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalConflictsCompanion(')
          ..write('id: $id, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('conflictingBodyMd: $conflictingBodyMd, ')
          ..write('sourceDevice: $sourceDevice, ')
          ..write('sourceHlc: $sourceHlc, ')
          ..write('resolvedAtUtc: $resolvedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LogSchemasTable extends LogSchemas
    with TableInfo<$LogSchemasTable, LogSchema> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogSchemasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notes'),
  );
  static const VerificationMeta _nodeKindMeta = const VerificationMeta(
    'nodeKind',
  );
  @override
  late final GeneratedColumn<String> nodeKind = GeneratedColumn<String>(
    'node_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('log'),
  );
  static const VerificationMeta _currentVersionMeta = const VerificationMeta(
    'currentVersion',
  );
  @override
  late final GeneratedColumn<int> currentVersion = GeneratedColumn<int>(
    'current_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pinnedQuickAddMeta = const VerificationMeta(
    'pinnedQuickAdd',
  );
  @override
  late final GeneratedColumn<bool> pinnedQuickAdd = GeneratedColumn<bool>(
    'pinned_quick_add',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned_quick_add" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _quickAddOrderMeta = const VerificationMeta(
    'quickAddOrder',
  );
  @override
  late final GeneratedColumn<int> quickAddOrder = GeneratedColumn<int>(
    'quick_add_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _prefillLastValuesMeta = const VerificationMeta(
    'prefillLastValues',
  );
  @override
  late final GeneratedColumn<bool> prefillLastValues = GeneratedColumn<bool>(
    'prefill_last_values',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prefill_last_values" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<int> archivedAtUtc = GeneratedColumn<int>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    name,
    iconKey,
    nodeKind,
    currentVersion,
    pinnedQuickAdd,
    quickAddOrder,
    prefillLastValues,
    archivedAtUtc,
    source,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_schemas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogSchema> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('node_kind')) {
      context.handle(
        _nodeKindMeta,
        nodeKind.isAcceptableOrUnknown(data['node_kind']!, _nodeKindMeta),
      );
    }
    if (data.containsKey('current_version')) {
      context.handle(
        _currentVersionMeta,
        currentVersion.isAcceptableOrUnknown(
          data['current_version']!,
          _currentVersionMeta,
        ),
      );
    }
    if (data.containsKey('pinned_quick_add')) {
      context.handle(
        _pinnedQuickAddMeta,
        pinnedQuickAdd.isAcceptableOrUnknown(
          data['pinned_quick_add']!,
          _pinnedQuickAddMeta,
        ),
      );
    }
    if (data.containsKey('quick_add_order')) {
      context.handle(
        _quickAddOrderMeta,
        quickAddOrder.isAcceptableOrUnknown(
          data['quick_add_order']!,
          _quickAddOrderMeta,
        ),
      );
    }
    if (data.containsKey('prefill_last_values')) {
      context.handle(
        _prefillLastValuesMeta,
        prefillLastValues.isAcceptableOrUnknown(
          data['prefill_last_values']!,
          _prefillLastValuesMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogSchema map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogSchema(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      nodeKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_kind'],
      )!,
      currentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_version'],
      )!,
      pinnedQuickAdd: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned_quick_add'],
      )!,
      quickAddOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quick_add_order'],
      )!,
      prefillLastValues: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prefill_last_values'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at_utc'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $LogSchemasTable createAlias(String alias) {
    return $LogSchemasTable(attachedDatabase, alias);
  }
}

class LogSchema extends DataClass implements Insertable<LogSchema> {
  final String id;
  final String slug;
  final String name;
  final String iconKey;
  final String nodeKind;
  final int currentVersion;
  final bool pinnedQuickAdd;
  final int quickAddOrder;
  final bool prefillLastValues;
  final int? archivedAtUtc;
  final String source;
  final String updatedHlc;
  final int? deletedAtUtc;
  const LogSchema({
    required this.id,
    required this.slug,
    required this.name,
    required this.iconKey,
    required this.nodeKind,
    required this.currentVersion,
    required this.pinnedQuickAdd,
    required this.quickAddOrder,
    required this.prefillLastValues,
    this.archivedAtUtc,
    required this.source,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['node_kind'] = Variable<String>(nodeKind);
    map['current_version'] = Variable<int>(currentVersion);
    map['pinned_quick_add'] = Variable<bool>(pinnedQuickAdd);
    map['quick_add_order'] = Variable<int>(quickAddOrder);
    map['prefill_last_values'] = Variable<bool>(prefillLastValues);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<int>(archivedAtUtc);
    }
    map['source'] = Variable<String>(source);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  LogSchemasCompanion toCompanion(bool nullToAbsent) {
    return LogSchemasCompanion(
      id: Value(id),
      slug: Value(slug),
      name: Value(name),
      iconKey: Value(iconKey),
      nodeKind: Value(nodeKind),
      currentVersion: Value(currentVersion),
      pinnedQuickAdd: Value(pinnedQuickAdd),
      quickAddOrder: Value(quickAddOrder),
      prefillLastValues: Value(prefillLastValues),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      source: Value(source),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory LogSchema.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogSchema(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      nodeKind: serializer.fromJson<String>(json['nodeKind']),
      currentVersion: serializer.fromJson<int>(json['currentVersion']),
      pinnedQuickAdd: serializer.fromJson<bool>(json['pinnedQuickAdd']),
      quickAddOrder: serializer.fromJson<int>(json['quickAddOrder']),
      prefillLastValues: serializer.fromJson<bool>(json['prefillLastValues']),
      archivedAtUtc: serializer.fromJson<int?>(json['archivedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'nodeKind': serializer.toJson<String>(nodeKind),
      'currentVersion': serializer.toJson<int>(currentVersion),
      'pinnedQuickAdd': serializer.toJson<bool>(pinnedQuickAdd),
      'quickAddOrder': serializer.toJson<int>(quickAddOrder),
      'prefillLastValues': serializer.toJson<bool>(prefillLastValues),
      'archivedAtUtc': serializer.toJson<int?>(archivedAtUtc),
      'source': serializer.toJson<String>(source),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  LogSchema copyWith({
    String? id,
    String? slug,
    String? name,
    String? iconKey,
    String? nodeKind,
    int? currentVersion,
    bool? pinnedQuickAdd,
    int? quickAddOrder,
    bool? prefillLastValues,
    Value<int?> archivedAtUtc = const Value.absent(),
    String? source,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => LogSchema(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    nodeKind: nodeKind ?? this.nodeKind,
    currentVersion: currentVersion ?? this.currentVersion,
    pinnedQuickAdd: pinnedQuickAdd ?? this.pinnedQuickAdd,
    quickAddOrder: quickAddOrder ?? this.quickAddOrder,
    prefillLastValues: prefillLastValues ?? this.prefillLastValues,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    source: source ?? this.source,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  LogSchema copyWithCompanion(LogSchemasCompanion data) {
    return LogSchema(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      nodeKind: data.nodeKind.present ? data.nodeKind.value : this.nodeKind,
      currentVersion: data.currentVersion.present
          ? data.currentVersion.value
          : this.currentVersion,
      pinnedQuickAdd: data.pinnedQuickAdd.present
          ? data.pinnedQuickAdd.value
          : this.pinnedQuickAdd,
      quickAddOrder: data.quickAddOrder.present
          ? data.quickAddOrder.value
          : this.quickAddOrder,
      prefillLastValues: data.prefillLastValues.present
          ? data.prefillLastValues.value
          : this.prefillLastValues,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogSchema(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('nodeKind: $nodeKind, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('pinnedQuickAdd: $pinnedQuickAdd, ')
          ..write('quickAddOrder: $quickAddOrder, ')
          ..write('prefillLastValues: $prefillLastValues, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    name,
    iconKey,
    nodeKind,
    currentVersion,
    pinnedQuickAdd,
    quickAddOrder,
    prefillLastValues,
    archivedAtUtc,
    source,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogSchema &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.nodeKind == this.nodeKind &&
          other.currentVersion == this.currentVersion &&
          other.pinnedQuickAdd == this.pinnedQuickAdd &&
          other.quickAddOrder == this.quickAddOrder &&
          other.prefillLastValues == this.prefillLastValues &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.source == this.source &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class LogSchemasCompanion extends UpdateCompanion<LogSchema> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<String> nodeKind;
  final Value<int> currentVersion;
  final Value<bool> pinnedQuickAdd;
  final Value<int> quickAddOrder;
  final Value<bool> prefillLastValues;
  final Value<int?> archivedAtUtc;
  final Value<String> source;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const LogSchemasCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.nodeKind = const Value.absent(),
    this.currentVersion = const Value.absent(),
    this.pinnedQuickAdd = const Value.absent(),
    this.quickAddOrder = const Value.absent(),
    this.prefillLastValues = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LogSchemasCompanion.insert({
    required String id,
    required String slug,
    required String name,
    this.iconKey = const Value.absent(),
    this.nodeKind = const Value.absent(),
    this.currentVersion = const Value.absent(),
    this.pinnedQuickAdd = const Value.absent(),
    this.quickAddOrder = const Value.absent(),
    this.prefillLastValues = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       name = Value(name),
       updatedHlc = Value(updatedHlc);
  static Insertable<LogSchema> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<String>? nodeKind,
    Expression<int>? currentVersion,
    Expression<bool>? pinnedQuickAdd,
    Expression<int>? quickAddOrder,
    Expression<bool>? prefillLastValues,
    Expression<int>? archivedAtUtc,
    Expression<String>? source,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (nodeKind != null) 'node_kind': nodeKind,
      if (currentVersion != null) 'current_version': currentVersion,
      if (pinnedQuickAdd != null) 'pinned_quick_add': pinnedQuickAdd,
      if (quickAddOrder != null) 'quick_add_order': quickAddOrder,
      if (prefillLastValues != null) 'prefill_last_values': prefillLastValues,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (source != null) 'source': source,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LogSchemasCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? name,
    Value<String>? iconKey,
    Value<String>? nodeKind,
    Value<int>? currentVersion,
    Value<bool>? pinnedQuickAdd,
    Value<int>? quickAddOrder,
    Value<bool>? prefillLastValues,
    Value<int?>? archivedAtUtc,
    Value<String>? source,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return LogSchemasCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      nodeKind: nodeKind ?? this.nodeKind,
      currentVersion: currentVersion ?? this.currentVersion,
      pinnedQuickAdd: pinnedQuickAdd ?? this.pinnedQuickAdd,
      quickAddOrder: quickAddOrder ?? this.quickAddOrder,
      prefillLastValues: prefillLastValues ?? this.prefillLastValues,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      source: source ?? this.source,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (nodeKind.present) {
      map['node_kind'] = Variable<String>(nodeKind.value);
    }
    if (currentVersion.present) {
      map['current_version'] = Variable<int>(currentVersion.value);
    }
    if (pinnedQuickAdd.present) {
      map['pinned_quick_add'] = Variable<bool>(pinnedQuickAdd.value);
    }
    if (quickAddOrder.present) {
      map['quick_add_order'] = Variable<int>(quickAddOrder.value);
    }
    if (prefillLastValues.present) {
      map['prefill_last_values'] = Variable<bool>(prefillLastValues.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<int>(archivedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogSchemasCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('nodeKind: $nodeKind, ')
          ..write('currentVersion: $currentVersion, ')
          ..write('pinnedQuickAdd: $pinnedQuickAdd, ')
          ..write('quickAddOrder: $quickAddOrder, ')
          ..write('prefillLastValues: $prefillLastValues, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('source: $source, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LogSchemaVersionsTable extends LogSchemaVersions
    with TableInfo<$LogSchemaVersionsTable, LogSchemaVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogSchemaVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _schemaIdMeta = const VerificationMeta(
    'schemaId',
  );
  @override
  late final GeneratedColumn<String> schemaId = GeneratedColumn<String>(
    'schema_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES log_schemas (id)',
    ),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _definitionJsonMeta = const VerificationMeta(
    'definitionJson',
  );
  @override
  late final GeneratedColumn<String> definitionJson = GeneratedColumn<String>(
    'definition_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    schemaId,
    version,
    definitionJson,
    createdAtUtc,
    updatedHlc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_schema_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogSchemaVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('schema_id')) {
      context.handle(
        _schemaIdMeta,
        schemaId.isAcceptableOrUnknown(data['schema_id']!, _schemaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_schemaIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('definition_json')) {
      context.handle(
        _definitionJsonMeta,
        definitionJson.isAcceptableOrUnknown(
          data['definition_json']!,
          _definitionJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionJsonMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {schemaId, version};
  @override
  LogSchemaVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogSchemaVersion(
      schemaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      definitionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_json'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
    );
  }

  @override
  $LogSchemaVersionsTable createAlias(String alias) {
    return $LogSchemaVersionsTable(attachedDatabase, alias);
  }
}

class LogSchemaVersion extends DataClass
    implements Insertable<LogSchemaVersion> {
  final String schemaId;
  final int version;
  final String definitionJson;
  final int createdAtUtc;
  final String updatedHlc;
  const LogSchemaVersion({
    required this.schemaId,
    required this.version,
    required this.definitionJson,
    required this.createdAtUtc,
    required this.updatedHlc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['schema_id'] = Variable<String>(schemaId);
    map['version'] = Variable<int>(version);
    map['definition_json'] = Variable<String>(definitionJson);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    return map;
  }

  LogSchemaVersionsCompanion toCompanion(bool nullToAbsent) {
    return LogSchemaVersionsCompanion(
      schemaId: Value(schemaId),
      version: Value(version),
      definitionJson: Value(definitionJson),
      createdAtUtc: Value(createdAtUtc),
      updatedHlc: Value(updatedHlc),
    );
  }

  factory LogSchemaVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogSchemaVersion(
      schemaId: serializer.fromJson<String>(json['schemaId']),
      version: serializer.fromJson<int>(json['version']),
      definitionJson: serializer.fromJson<String>(json['definitionJson']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'schemaId': serializer.toJson<String>(schemaId),
      'version': serializer.toJson<int>(version),
      'definitionJson': serializer.toJson<String>(definitionJson),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
    };
  }

  LogSchemaVersion copyWith({
    String? schemaId,
    int? version,
    String? definitionJson,
    int? createdAtUtc,
    String? updatedHlc,
  }) => LogSchemaVersion(
    schemaId: schemaId ?? this.schemaId,
    version: version ?? this.version,
    definitionJson: definitionJson ?? this.definitionJson,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
  );
  LogSchemaVersion copyWithCompanion(LogSchemaVersionsCompanion data) {
    return LogSchemaVersion(
      schemaId: data.schemaId.present ? data.schemaId.value : this.schemaId,
      version: data.version.present ? data.version.value : this.version,
      definitionJson: data.definitionJson.present
          ? data.definitionJson.value
          : this.definitionJson,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogSchemaVersion(')
          ..write('schemaId: $schemaId, ')
          ..write('version: $version, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(schemaId, version, definitionJson, createdAtUtc, updatedHlc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogSchemaVersion &&
          other.schemaId == this.schemaId &&
          other.version == this.version &&
          other.definitionJson == this.definitionJson &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedHlc == this.updatedHlc);
}

class LogSchemaVersionsCompanion extends UpdateCompanion<LogSchemaVersion> {
  final Value<String> schemaId;
  final Value<int> version;
  final Value<String> definitionJson;
  final Value<int> createdAtUtc;
  final Value<String> updatedHlc;
  final Value<int> rowid;
  const LogSchemaVersionsCompanion({
    this.schemaId = const Value.absent(),
    this.version = const Value.absent(),
    this.definitionJson = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LogSchemaVersionsCompanion.insert({
    required String schemaId,
    required int version,
    required String definitionJson,
    required int createdAtUtc,
    required String updatedHlc,
    this.rowid = const Value.absent(),
  }) : schemaId = Value(schemaId),
       version = Value(version),
       definitionJson = Value(definitionJson),
       createdAtUtc = Value(createdAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<LogSchemaVersion> custom({
    Expression<String>? schemaId,
    Expression<int>? version,
    Expression<String>? definitionJson,
    Expression<int>? createdAtUtc,
    Expression<String>? updatedHlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (schemaId != null) 'schema_id': schemaId,
      if (version != null) 'version': version,
      if (definitionJson != null) 'definition_json': definitionJson,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LogSchemaVersionsCompanion copyWith({
    Value<String>? schemaId,
    Value<int>? version,
    Value<String>? definitionJson,
    Value<int>? createdAtUtc,
    Value<String>? updatedHlc,
    Value<int>? rowid,
  }) {
    return LogSchemaVersionsCompanion(
      schemaId: schemaId ?? this.schemaId,
      version: version ?? this.version,
      definitionJson: definitionJson ?? this.definitionJson,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (schemaId.present) {
      map['schema_id'] = Variable<String>(schemaId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (definitionJson.present) {
      map['definition_json'] = Variable<String>(definitionJson.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogSchemaVersionsCompanion(')
          ..write('schemaId: $schemaId, ')
          ..write('version: $version, ')
          ..write('definitionJson: $definitionJson, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LogNodesTable extends LogNodes with TableInfo<$LogNodesTable, LogNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaIdMeta = const VerificationMeta(
    'schemaId',
  );
  @override
  late final GeneratedColumn<String> schemaId = GeneratedColumn<String>(
    'schema_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES log_schemas (id)',
    ),
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeKindMeta = const VerificationMeta(
    'nodeKind',
  );
  @override
  late final GeneratedColumn<String> nodeKind = GeneratedColumn<String>(
    'node_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('log'),
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtUtcMeta = const VerificationMeta(
    'endAtUtc',
  );
  @override
  late final GeneratedColumn<int> endAtUtc = GeneratedColumn<int>(
    'end_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _timezoneOffsetMinMeta = const VerificationMeta(
    'timezoneOffsetMin',
  );
  @override
  late final GeneratedColumn<int> timezoneOffsetMin = GeneratedColumn<int>(
    'timezone_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('logged'),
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
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _notesMdMeta = const VerificationMeta(
    'notesMd',
  );
  @override
  late final GeneratedColumn<String> notesMd = GeneratedColumn<String>(
    'notes_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reminderOffsetsJsonMeta =
      const VerificationMeta('reminderOffsetsJson');
  @override
  late final GeneratedColumn<String> reminderOffsetsJson =
      GeneratedColumn<String>(
        'reminder_offsets_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _encryptedPayloadMeta = const VerificationMeta(
    'encryptedPayload',
  );
  @override
  late final GeneratedColumn<String> encryptedPayload = GeneratedColumn<String>(
    'encrypted_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    schemaId,
    schemaVersion,
    nodeKind,
    logicalDate,
    occurredAtUtc,
    endAtUtc,
    isAllDay,
    timezoneOffsetMin,
    status,
    title,
    payloadJson,
    notesMd,
    reminderOffsetsJson,
    isPrivate,
    encryptedPayload,
    source,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogNode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schema_id')) {
      context.handle(
        _schemaIdMeta,
        schemaId.isAcceptableOrUnknown(data['schema_id']!, _schemaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_schemaIdMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('node_kind')) {
      context.handle(
        _nodeKindMeta,
        nodeKind.isAcceptableOrUnknown(data['node_kind']!, _nodeKindMeta),
      );
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('end_at_utc')) {
      context.handle(
        _endAtUtcMeta,
        endAtUtc.isAcceptableOrUnknown(data['end_at_utc']!, _endAtUtcMeta),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('timezone_offset_min')) {
      context.handle(
        _timezoneOffsetMinMeta,
        timezoneOffsetMin.isAcceptableOrUnknown(
          data['timezone_offset_min']!,
          _timezoneOffsetMinMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('notes_md')) {
      context.handle(
        _notesMdMeta,
        notesMd.isAcceptableOrUnknown(data['notes_md']!, _notesMdMeta),
      );
    }
    if (data.containsKey('reminder_offsets_json')) {
      context.handle(
        _reminderOffsetsJsonMeta,
        reminderOffsetsJson.isAcceptableOrUnknown(
          data['reminder_offsets_json']!,
          _reminderOffsetsJsonMeta,
        ),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('encrypted_payload')) {
      context.handle(
        _encryptedPayloadMeta,
        encryptedPayload.isAcceptableOrUnknown(
          data['encrypted_payload']!,
          _encryptedPayloadMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogNode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      schemaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_id'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      nodeKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node_kind'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      endAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_at_utc'],
      ),
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      timezoneOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timezone_offset_min'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      notesMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_md'],
      )!,
      reminderOffsetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_offsets_json'],
      ),
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      encryptedPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_payload'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $LogNodesTable createAlias(String alias) {
    return $LogNodesTable(attachedDatabase, alias);
  }
}

class LogNode extends DataClass implements Insertable<LogNode> {
  final String id;
  final String schemaId;
  final int schemaVersion;
  final String nodeKind;
  final String logicalDate;
  final int occurredAtUtc;
  final int? endAtUtc;
  final bool isAllDay;
  final int timezoneOffsetMin;
  final String status;
  final String? title;
  final String payloadJson;
  final String notesMd;
  final String? reminderOffsetsJson;
  final bool isPrivate;
  final String? encryptedPayload;
  final String source;
  final int createdAtUtc;
  final String updatedHlc;
  final int? deletedAtUtc;
  const LogNode({
    required this.id,
    required this.schemaId,
    required this.schemaVersion,
    required this.nodeKind,
    required this.logicalDate,
    required this.occurredAtUtc,
    this.endAtUtc,
    required this.isAllDay,
    required this.timezoneOffsetMin,
    required this.status,
    this.title,
    required this.payloadJson,
    required this.notesMd,
    this.reminderOffsetsJson,
    required this.isPrivate,
    this.encryptedPayload,
    required this.source,
    required this.createdAtUtc,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['schema_id'] = Variable<String>(schemaId);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['node_kind'] = Variable<String>(nodeKind);
    map['logical_date'] = Variable<String>(logicalDate);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    if (!nullToAbsent || endAtUtc != null) {
      map['end_at_utc'] = Variable<int>(endAtUtc);
    }
    map['is_all_day'] = Variable<bool>(isAllDay);
    map['timezone_offset_min'] = Variable<int>(timezoneOffsetMin);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['notes_md'] = Variable<String>(notesMd);
    if (!nullToAbsent || reminderOffsetsJson != null) {
      map['reminder_offsets_json'] = Variable<String>(reminderOffsetsJson);
    }
    map['is_private'] = Variable<bool>(isPrivate);
    if (!nullToAbsent || encryptedPayload != null) {
      map['encrypted_payload'] = Variable<String>(encryptedPayload);
    }
    map['source'] = Variable<String>(source);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  LogNodesCompanion toCompanion(bool nullToAbsent) {
    return LogNodesCompanion(
      id: Value(id),
      schemaId: Value(schemaId),
      schemaVersion: Value(schemaVersion),
      nodeKind: Value(nodeKind),
      logicalDate: Value(logicalDate),
      occurredAtUtc: Value(occurredAtUtc),
      endAtUtc: endAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(endAtUtc),
      isAllDay: Value(isAllDay),
      timezoneOffsetMin: Value(timezoneOffsetMin),
      status: Value(status),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      payloadJson: Value(payloadJson),
      notesMd: Value(notesMd),
      reminderOffsetsJson: reminderOffsetsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderOffsetsJson),
      isPrivate: Value(isPrivate),
      encryptedPayload: encryptedPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(encryptedPayload),
      source: Value(source),
      createdAtUtc: Value(createdAtUtc),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory LogNode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogNode(
      id: serializer.fromJson<String>(json['id']),
      schemaId: serializer.fromJson<String>(json['schemaId']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      nodeKind: serializer.fromJson<String>(json['nodeKind']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      endAtUtc: serializer.fromJson<int?>(json['endAtUtc']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      timezoneOffsetMin: serializer.fromJson<int>(json['timezoneOffsetMin']),
      status: serializer.fromJson<String>(json['status']),
      title: serializer.fromJson<String?>(json['title']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      notesMd: serializer.fromJson<String>(json['notesMd']),
      reminderOffsetsJson: serializer.fromJson<String?>(
        json['reminderOffsetsJson'],
      ),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      encryptedPayload: serializer.fromJson<String?>(json['encryptedPayload']),
      source: serializer.fromJson<String>(json['source']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'schemaId': serializer.toJson<String>(schemaId),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'nodeKind': serializer.toJson<String>(nodeKind),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'endAtUtc': serializer.toJson<int?>(endAtUtc),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'timezoneOffsetMin': serializer.toJson<int>(timezoneOffsetMin),
      'status': serializer.toJson<String>(status),
      'title': serializer.toJson<String?>(title),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'notesMd': serializer.toJson<String>(notesMd),
      'reminderOffsetsJson': serializer.toJson<String?>(reminderOffsetsJson),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'encryptedPayload': serializer.toJson<String?>(encryptedPayload),
      'source': serializer.toJson<String>(source),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  LogNode copyWith({
    String? id,
    String? schemaId,
    int? schemaVersion,
    String? nodeKind,
    String? logicalDate,
    int? occurredAtUtc,
    Value<int?> endAtUtc = const Value.absent(),
    bool? isAllDay,
    int? timezoneOffsetMin,
    String? status,
    Value<String?> title = const Value.absent(),
    String? payloadJson,
    String? notesMd,
    Value<String?> reminderOffsetsJson = const Value.absent(),
    bool? isPrivate,
    Value<String?> encryptedPayload = const Value.absent(),
    String? source,
    int? createdAtUtc,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => LogNode(
    id: id ?? this.id,
    schemaId: schemaId ?? this.schemaId,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    nodeKind: nodeKind ?? this.nodeKind,
    logicalDate: logicalDate ?? this.logicalDate,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    endAtUtc: endAtUtc.present ? endAtUtc.value : this.endAtUtc,
    isAllDay: isAllDay ?? this.isAllDay,
    timezoneOffsetMin: timezoneOffsetMin ?? this.timezoneOffsetMin,
    status: status ?? this.status,
    title: title.present ? title.value : this.title,
    payloadJson: payloadJson ?? this.payloadJson,
    notesMd: notesMd ?? this.notesMd,
    reminderOffsetsJson: reminderOffsetsJson.present
        ? reminderOffsetsJson.value
        : this.reminderOffsetsJson,
    isPrivate: isPrivate ?? this.isPrivate,
    encryptedPayload: encryptedPayload.present
        ? encryptedPayload.value
        : this.encryptedPayload,
    source: source ?? this.source,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  LogNode copyWithCompanion(LogNodesCompanion data) {
    return LogNode(
      id: data.id.present ? data.id.value : this.id,
      schemaId: data.schemaId.present ? data.schemaId.value : this.schemaId,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      nodeKind: data.nodeKind.present ? data.nodeKind.value : this.nodeKind,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      endAtUtc: data.endAtUtc.present ? data.endAtUtc.value : this.endAtUtc,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      timezoneOffsetMin: data.timezoneOffsetMin.present
          ? data.timezoneOffsetMin.value
          : this.timezoneOffsetMin,
      status: data.status.present ? data.status.value : this.status,
      title: data.title.present ? data.title.value : this.title,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      notesMd: data.notesMd.present ? data.notesMd.value : this.notesMd,
      reminderOffsetsJson: data.reminderOffsetsJson.present
          ? data.reminderOffsetsJson.value
          : this.reminderOffsetsJson,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      encryptedPayload: data.encryptedPayload.present
          ? data.encryptedPayload.value
          : this.encryptedPayload,
      source: data.source.present ? data.source.value : this.source,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogNode(')
          ..write('id: $id, ')
          ..write('schemaId: $schemaId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('nodeKind: $nodeKind, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('timezoneOffsetMin: $timezoneOffsetMin, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('notesMd: $notesMd, ')
          ..write('reminderOffsetsJson: $reminderOffsetsJson, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    schemaId,
    schemaVersion,
    nodeKind,
    logicalDate,
    occurredAtUtc,
    endAtUtc,
    isAllDay,
    timezoneOffsetMin,
    status,
    title,
    payloadJson,
    notesMd,
    reminderOffsetsJson,
    isPrivate,
    encryptedPayload,
    source,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogNode &&
          other.id == this.id &&
          other.schemaId == this.schemaId &&
          other.schemaVersion == this.schemaVersion &&
          other.nodeKind == this.nodeKind &&
          other.logicalDate == this.logicalDate &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.endAtUtc == this.endAtUtc &&
          other.isAllDay == this.isAllDay &&
          other.timezoneOffsetMin == this.timezoneOffsetMin &&
          other.status == this.status &&
          other.title == this.title &&
          other.payloadJson == this.payloadJson &&
          other.notesMd == this.notesMd &&
          other.reminderOffsetsJson == this.reminderOffsetsJson &&
          other.isPrivate == this.isPrivate &&
          other.encryptedPayload == this.encryptedPayload &&
          other.source == this.source &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class LogNodesCompanion extends UpdateCompanion<LogNode> {
  final Value<String> id;
  final Value<String> schemaId;
  final Value<int> schemaVersion;
  final Value<String> nodeKind;
  final Value<String> logicalDate;
  final Value<int> occurredAtUtc;
  final Value<int?> endAtUtc;
  final Value<bool> isAllDay;
  final Value<int> timezoneOffsetMin;
  final Value<String> status;
  final Value<String?> title;
  final Value<String> payloadJson;
  final Value<String> notesMd;
  final Value<String?> reminderOffsetsJson;
  final Value<bool> isPrivate;
  final Value<String?> encryptedPayload;
  final Value<String> source;
  final Value<int> createdAtUtc;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const LogNodesCompanion({
    this.id = const Value.absent(),
    this.schemaId = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.nodeKind = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.endAtUtc = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.timezoneOffsetMin = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.reminderOffsetsJson = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LogNodesCompanion.insert({
    required String id,
    required String schemaId,
    required int schemaVersion,
    this.nodeKind = const Value.absent(),
    required String logicalDate,
    required int occurredAtUtc,
    this.endAtUtc = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.timezoneOffsetMin = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.reminderOffsetsJson = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.encryptedPayload = const Value.absent(),
    this.source = const Value.absent(),
    required int createdAtUtc,
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       schemaId = Value(schemaId),
       schemaVersion = Value(schemaVersion),
       logicalDate = Value(logicalDate),
       occurredAtUtc = Value(occurredAtUtc),
       createdAtUtc = Value(createdAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<LogNode> custom({
    Expression<String>? id,
    Expression<String>? schemaId,
    Expression<int>? schemaVersion,
    Expression<String>? nodeKind,
    Expression<String>? logicalDate,
    Expression<int>? occurredAtUtc,
    Expression<int>? endAtUtc,
    Expression<bool>? isAllDay,
    Expression<int>? timezoneOffsetMin,
    Expression<String>? status,
    Expression<String>? title,
    Expression<String>? payloadJson,
    Expression<String>? notesMd,
    Expression<String>? reminderOffsetsJson,
    Expression<bool>? isPrivate,
    Expression<String>? encryptedPayload,
    Expression<String>? source,
    Expression<int>? createdAtUtc,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (schemaId != null) 'schema_id': schemaId,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (nodeKind != null) 'node_kind': nodeKind,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (endAtUtc != null) 'end_at_utc': endAtUtc,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (timezoneOffsetMin != null) 'timezone_offset_min': timezoneOffsetMin,
      if (status != null) 'status': status,
      if (title != null) 'title': title,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (notesMd != null) 'notes_md': notesMd,
      if (reminderOffsetsJson != null)
        'reminder_offsets_json': reminderOffsetsJson,
      if (isPrivate != null) 'is_private': isPrivate,
      if (encryptedPayload != null) 'encrypted_payload': encryptedPayload,
      if (source != null) 'source': source,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LogNodesCompanion copyWith({
    Value<String>? id,
    Value<String>? schemaId,
    Value<int>? schemaVersion,
    Value<String>? nodeKind,
    Value<String>? logicalDate,
    Value<int>? occurredAtUtc,
    Value<int?>? endAtUtc,
    Value<bool>? isAllDay,
    Value<int>? timezoneOffsetMin,
    Value<String>? status,
    Value<String?>? title,
    Value<String>? payloadJson,
    Value<String>? notesMd,
    Value<String?>? reminderOffsetsJson,
    Value<bool>? isPrivate,
    Value<String?>? encryptedPayload,
    Value<String>? source,
    Value<int>? createdAtUtc,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return LogNodesCompanion(
      id: id ?? this.id,
      schemaId: schemaId ?? this.schemaId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      nodeKind: nodeKind ?? this.nodeKind,
      logicalDate: logicalDate ?? this.logicalDate,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      endAtUtc: endAtUtc ?? this.endAtUtc,
      isAllDay: isAllDay ?? this.isAllDay,
      timezoneOffsetMin: timezoneOffsetMin ?? this.timezoneOffsetMin,
      status: status ?? this.status,
      title: title ?? this.title,
      payloadJson: payloadJson ?? this.payloadJson,
      notesMd: notesMd ?? this.notesMd,
      reminderOffsetsJson: reminderOffsetsJson ?? this.reminderOffsetsJson,
      isPrivate: isPrivate ?? this.isPrivate,
      encryptedPayload: encryptedPayload ?? this.encryptedPayload,
      source: source ?? this.source,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (schemaId.present) {
      map['schema_id'] = Variable<String>(schemaId.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (nodeKind.present) {
      map['node_kind'] = Variable<String>(nodeKind.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (endAtUtc.present) {
      map['end_at_utc'] = Variable<int>(endAtUtc.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (timezoneOffsetMin.present) {
      map['timezone_offset_min'] = Variable<int>(timezoneOffsetMin.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (notesMd.present) {
      map['notes_md'] = Variable<String>(notesMd.value);
    }
    if (reminderOffsetsJson.present) {
      map['reminder_offsets_json'] = Variable<String>(
        reminderOffsetsJson.value,
      );
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (encryptedPayload.present) {
      map['encrypted_payload'] = Variable<String>(encryptedPayload.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogNodesCompanion(')
          ..write('id: $id, ')
          ..write('schemaId: $schemaId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('nodeKind: $nodeKind, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('timezoneOffsetMin: $timezoneOffsetMin, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('notesMd: $notesMd, ')
          ..write('reminderOffsetsJson: $reminderOffsetsJson, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('encryptedPayload: $encryptedPayload, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, TaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMdMeta = const VerificationMeta(
    'notesMd',
  );
  @override
  late final GeneratedColumn<String> notesMd = GeneratedColumn<String>(
    'notes_md',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('inbox'),
  );
  static const VerificationMeta _taskKindMeta = const VerificationMeta(
    'taskKind',
  );
  @override
  late final GeneratedColumn<String> taskKind = GeneratedColumn<String>(
    'task_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dated'),
  );
  static const VerificationMeta _scheduledDateMeta = const VerificationMeta(
    'scheduledDate',
  );
  @override
  late final GeneratedColumn<String> scheduledDate = GeneratedColumn<String>(
    'scheduled_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalScheduledDateMeta =
      const VerificationMeta('originalScheduledDate');
  @override
  late final GeneratedColumn<String> originalScheduledDate =
      GeneratedColumn<String>(
        'original_scheduled_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueTimeUtcMeta = const VerificationMeta(
    'dueTimeUtc',
  );
  @override
  late final GeneratedColumn<int> dueTimeUtc = GeneratedColumn<int>(
    'due_time_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _checklistJsonMeta = const VerificationMeta(
    'checklistJson',
  );
  @override
  late final GeneratedColumn<String> checklistJson = GeneratedColumn<String>(
    'checklist_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _recurrenceRruleMeta = const VerificationMeta(
    'recurrenceRrule',
  );
  @override
  late final GeneratedColumn<String> recurrenceRrule = GeneratedColumn<String>(
    'recurrence_rrule',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maintenanceIntervalDaysMeta =
      const VerificationMeta('maintenanceIntervalDays');
  @override
  late final GeneratedColumn<int> maintenanceIntervalDays =
      GeneratedColumn<int>(
        'maintenance_interval_days',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _maintenanceLeadDaysMeta =
      const VerificationMeta('maintenanceLeadDays');
  @override
  late final GeneratedColumn<int> maintenanceLeadDays = GeneratedColumn<int>(
    'maintenance_lead_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCompletedDateMeta = const VerificationMeta(
    'lastCompletedDate',
  );
  @override
  late final GeneratedColumn<String> lastCompletedDate =
      GeneratedColumn<String>(
        'last_completed_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _autoRolloverMeta = const VerificationMeta(
    'autoRollover',
  );
  @override
  late final GeneratedColumn<bool> autoRollover = GeneratedColumn<bool>(
    'auto_rollover',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_rollover" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reminderAtUtcMeta = const VerificationMeta(
    'reminderAtUtc',
  );
  @override
  late final GeneratedColumn<int> reminderAtUtc = GeneratedColumn<int>(
    'reminder_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtUtcMeta = const VerificationMeta(
    'completedAtUtc',
  );
  @override
  late final GeneratedColumn<int> completedAtUtc = GeneratedColumn<int>(
    'completed_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrivateMeta = const VerificationMeta(
    'isPrivate',
  );
  @override
  late final GeneratedColumn<bool> isPrivate = GeneratedColumn<bool>(
    'is_private',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_private" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flutter-android'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    notesMd,
    status,
    taskKind,
    scheduledDate,
    originalScheduledDate,
    dueDate,
    dueTimeUtc,
    priority,
    checklistJson,
    recurrenceRrule,
    maintenanceIntervalDays,
    maintenanceLeadDays,
    lastCompletedDate,
    autoRollover,
    reminderAtUtc,
    completedAtUtc,
    isPrivate,
    source,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes_md')) {
      context.handle(
        _notesMdMeta,
        notesMd.isAcceptableOrUnknown(data['notes_md']!, _notesMdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('task_kind')) {
      context.handle(
        _taskKindMeta,
        taskKind.isAcceptableOrUnknown(data['task_kind']!, _taskKindMeta),
      );
    }
    if (data.containsKey('scheduled_date')) {
      context.handle(
        _scheduledDateMeta,
        scheduledDate.isAcceptableOrUnknown(
          data['scheduled_date']!,
          _scheduledDateMeta,
        ),
      );
    }
    if (data.containsKey('original_scheduled_date')) {
      context.handle(
        _originalScheduledDateMeta,
        originalScheduledDate.isAcceptableOrUnknown(
          data['original_scheduled_date']!,
          _originalScheduledDateMeta,
        ),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('due_time_utc')) {
      context.handle(
        _dueTimeUtcMeta,
        dueTimeUtc.isAcceptableOrUnknown(
          data['due_time_utc']!,
          _dueTimeUtcMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('checklist_json')) {
      context.handle(
        _checklistJsonMeta,
        checklistJson.isAcceptableOrUnknown(
          data['checklist_json']!,
          _checklistJsonMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_rrule')) {
      context.handle(
        _recurrenceRruleMeta,
        recurrenceRrule.isAcceptableOrUnknown(
          data['recurrence_rrule']!,
          _recurrenceRruleMeta,
        ),
      );
    }
    if (data.containsKey('maintenance_interval_days')) {
      context.handle(
        _maintenanceIntervalDaysMeta,
        maintenanceIntervalDays.isAcceptableOrUnknown(
          data['maintenance_interval_days']!,
          _maintenanceIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('maintenance_lead_days')) {
      context.handle(
        _maintenanceLeadDaysMeta,
        maintenanceLeadDays.isAcceptableOrUnknown(
          data['maintenance_lead_days']!,
          _maintenanceLeadDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_completed_date')) {
      context.handle(
        _lastCompletedDateMeta,
        lastCompletedDate.isAcceptableOrUnknown(
          data['last_completed_date']!,
          _lastCompletedDateMeta,
        ),
      );
    }
    if (data.containsKey('auto_rollover')) {
      context.handle(
        _autoRolloverMeta,
        autoRollover.isAcceptableOrUnknown(
          data['auto_rollover']!,
          _autoRolloverMeta,
        ),
      );
    }
    if (data.containsKey('reminder_at_utc')) {
      context.handle(
        _reminderAtUtcMeta,
        reminderAtUtc.isAcceptableOrUnknown(
          data['reminder_at_utc']!,
          _reminderAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('completed_at_utc')) {
      context.handle(
        _completedAtUtcMeta,
        completedAtUtc.isAcceptableOrUnknown(
          data['completed_at_utc']!,
          _completedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('is_private')) {
      context.handle(
        _isPrivateMeta,
        isPrivate.isAcceptableOrUnknown(data['is_private']!, _isPrivateMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notesMd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_md'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      taskKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_kind'],
      )!,
      scheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_date'],
      ),
      originalScheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_scheduled_date'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      dueTimeUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_time_utc'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      checklistJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checklist_json'],
      )!,
      recurrenceRrule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_rrule'],
      ),
      maintenanceIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maintenance_interval_days'],
      ),
      maintenanceLeadDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maintenance_lead_days'],
      ),
      lastCompletedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_completed_date'],
      ),
      autoRollover: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_rollover'],
      )!,
      reminderAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_at_utc'],
      ),
      completedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_utc'],
      ),
      isPrivate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_private'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class TaskRow extends DataClass implements Insertable<TaskRow> {
  final String id;
  final String title;
  final String notesMd;
  final String status;
  final String taskKind;
  final String? scheduledDate;
  final String? originalScheduledDate;
  final String? dueDate;
  final int? dueTimeUtc;
  final int priority;
  final String checklistJson;
  final String? recurrenceRrule;
  final int? maintenanceIntervalDays;
  final int? maintenanceLeadDays;
  final String? lastCompletedDate;
  final bool autoRollover;
  final int? reminderAtUtc;
  final int? completedAtUtc;
  final bool isPrivate;
  final String source;
  final int createdAtUtc;
  final String updatedHlc;
  final int? deletedAtUtc;
  const TaskRow({
    required this.id,
    required this.title,
    required this.notesMd,
    required this.status,
    required this.taskKind,
    this.scheduledDate,
    this.originalScheduledDate,
    this.dueDate,
    this.dueTimeUtc,
    required this.priority,
    required this.checklistJson,
    this.recurrenceRrule,
    this.maintenanceIntervalDays,
    this.maintenanceLeadDays,
    this.lastCompletedDate,
    required this.autoRollover,
    this.reminderAtUtc,
    this.completedAtUtc,
    required this.isPrivate,
    required this.source,
    required this.createdAtUtc,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['notes_md'] = Variable<String>(notesMd);
    map['status'] = Variable<String>(status);
    map['task_kind'] = Variable<String>(taskKind);
    if (!nullToAbsent || scheduledDate != null) {
      map['scheduled_date'] = Variable<String>(scheduledDate);
    }
    if (!nullToAbsent || originalScheduledDate != null) {
      map['original_scheduled_date'] = Variable<String>(originalScheduledDate);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || dueTimeUtc != null) {
      map['due_time_utc'] = Variable<int>(dueTimeUtc);
    }
    map['priority'] = Variable<int>(priority);
    map['checklist_json'] = Variable<String>(checklistJson);
    if (!nullToAbsent || recurrenceRrule != null) {
      map['recurrence_rrule'] = Variable<String>(recurrenceRrule);
    }
    if (!nullToAbsent || maintenanceIntervalDays != null) {
      map['maintenance_interval_days'] = Variable<int>(maintenanceIntervalDays);
    }
    if (!nullToAbsent || maintenanceLeadDays != null) {
      map['maintenance_lead_days'] = Variable<int>(maintenanceLeadDays);
    }
    if (!nullToAbsent || lastCompletedDate != null) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate);
    }
    map['auto_rollover'] = Variable<bool>(autoRollover);
    if (!nullToAbsent || reminderAtUtc != null) {
      map['reminder_at_utc'] = Variable<int>(reminderAtUtc);
    }
    if (!nullToAbsent || completedAtUtc != null) {
      map['completed_at_utc'] = Variable<int>(completedAtUtc);
    }
    map['is_private'] = Variable<bool>(isPrivate);
    map['source'] = Variable<String>(source);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      title: Value(title),
      notesMd: Value(notesMd),
      status: Value(status),
      taskKind: Value(taskKind),
      scheduledDate: scheduledDate == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledDate),
      originalScheduledDate: originalScheduledDate == null && nullToAbsent
          ? const Value.absent()
          : Value(originalScheduledDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      dueTimeUtc: dueTimeUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dueTimeUtc),
      priority: Value(priority),
      checklistJson: Value(checklistJson),
      recurrenceRrule: recurrenceRrule == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceRrule),
      maintenanceIntervalDays: maintenanceIntervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(maintenanceIntervalDays),
      maintenanceLeadDays: maintenanceLeadDays == null && nullToAbsent
          ? const Value.absent()
          : Value(maintenanceLeadDays),
      lastCompletedDate: lastCompletedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCompletedDate),
      autoRollover: Value(autoRollover),
      reminderAtUtc: reminderAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderAtUtc),
      completedAtUtc: completedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAtUtc),
      isPrivate: Value(isPrivate),
      source: Value(source),
      createdAtUtc: Value(createdAtUtc),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory TaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      notesMd: serializer.fromJson<String>(json['notesMd']),
      status: serializer.fromJson<String>(json['status']),
      taskKind: serializer.fromJson<String>(json['taskKind']),
      scheduledDate: serializer.fromJson<String?>(json['scheduledDate']),
      originalScheduledDate: serializer.fromJson<String?>(
        json['originalScheduledDate'],
      ),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      dueTimeUtc: serializer.fromJson<int?>(json['dueTimeUtc']),
      priority: serializer.fromJson<int>(json['priority']),
      checklistJson: serializer.fromJson<String>(json['checklistJson']),
      recurrenceRrule: serializer.fromJson<String?>(json['recurrenceRrule']),
      maintenanceIntervalDays: serializer.fromJson<int?>(
        json['maintenanceIntervalDays'],
      ),
      maintenanceLeadDays: serializer.fromJson<int?>(
        json['maintenanceLeadDays'],
      ),
      lastCompletedDate: serializer.fromJson<String?>(
        json['lastCompletedDate'],
      ),
      autoRollover: serializer.fromJson<bool>(json['autoRollover']),
      reminderAtUtc: serializer.fromJson<int?>(json['reminderAtUtc']),
      completedAtUtc: serializer.fromJson<int?>(json['completedAtUtc']),
      isPrivate: serializer.fromJson<bool>(json['isPrivate']),
      source: serializer.fromJson<String>(json['source']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'notesMd': serializer.toJson<String>(notesMd),
      'status': serializer.toJson<String>(status),
      'taskKind': serializer.toJson<String>(taskKind),
      'scheduledDate': serializer.toJson<String?>(scheduledDate),
      'originalScheduledDate': serializer.toJson<String?>(
        originalScheduledDate,
      ),
      'dueDate': serializer.toJson<String?>(dueDate),
      'dueTimeUtc': serializer.toJson<int?>(dueTimeUtc),
      'priority': serializer.toJson<int>(priority),
      'checklistJson': serializer.toJson<String>(checklistJson),
      'recurrenceRrule': serializer.toJson<String?>(recurrenceRrule),
      'maintenanceIntervalDays': serializer.toJson<int?>(
        maintenanceIntervalDays,
      ),
      'maintenanceLeadDays': serializer.toJson<int?>(maintenanceLeadDays),
      'lastCompletedDate': serializer.toJson<String?>(lastCompletedDate),
      'autoRollover': serializer.toJson<bool>(autoRollover),
      'reminderAtUtc': serializer.toJson<int?>(reminderAtUtc),
      'completedAtUtc': serializer.toJson<int?>(completedAtUtc),
      'isPrivate': serializer.toJson<bool>(isPrivate),
      'source': serializer.toJson<String>(source),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  TaskRow copyWith({
    String? id,
    String? title,
    String? notesMd,
    String? status,
    String? taskKind,
    Value<String?> scheduledDate = const Value.absent(),
    Value<String?> originalScheduledDate = const Value.absent(),
    Value<String?> dueDate = const Value.absent(),
    Value<int?> dueTimeUtc = const Value.absent(),
    int? priority,
    String? checklistJson,
    Value<String?> recurrenceRrule = const Value.absent(),
    Value<int?> maintenanceIntervalDays = const Value.absent(),
    Value<int?> maintenanceLeadDays = const Value.absent(),
    Value<String?> lastCompletedDate = const Value.absent(),
    bool? autoRollover,
    Value<int?> reminderAtUtc = const Value.absent(),
    Value<int?> completedAtUtc = const Value.absent(),
    bool? isPrivate,
    String? source,
    int? createdAtUtc,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => TaskRow(
    id: id ?? this.id,
    title: title ?? this.title,
    notesMd: notesMd ?? this.notesMd,
    status: status ?? this.status,
    taskKind: taskKind ?? this.taskKind,
    scheduledDate: scheduledDate.present
        ? scheduledDate.value
        : this.scheduledDate,
    originalScheduledDate: originalScheduledDate.present
        ? originalScheduledDate.value
        : this.originalScheduledDate,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    dueTimeUtc: dueTimeUtc.present ? dueTimeUtc.value : this.dueTimeUtc,
    priority: priority ?? this.priority,
    checklistJson: checklistJson ?? this.checklistJson,
    recurrenceRrule: recurrenceRrule.present
        ? recurrenceRrule.value
        : this.recurrenceRrule,
    maintenanceIntervalDays: maintenanceIntervalDays.present
        ? maintenanceIntervalDays.value
        : this.maintenanceIntervalDays,
    maintenanceLeadDays: maintenanceLeadDays.present
        ? maintenanceLeadDays.value
        : this.maintenanceLeadDays,
    lastCompletedDate: lastCompletedDate.present
        ? lastCompletedDate.value
        : this.lastCompletedDate,
    autoRollover: autoRollover ?? this.autoRollover,
    reminderAtUtc: reminderAtUtc.present
        ? reminderAtUtc.value
        : this.reminderAtUtc,
    completedAtUtc: completedAtUtc.present
        ? completedAtUtc.value
        : this.completedAtUtc,
    isPrivate: isPrivate ?? this.isPrivate,
    source: source ?? this.source,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  TaskRow copyWithCompanion(TasksCompanion data) {
    return TaskRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notesMd: data.notesMd.present ? data.notesMd.value : this.notesMd,
      status: data.status.present ? data.status.value : this.status,
      taskKind: data.taskKind.present ? data.taskKind.value : this.taskKind,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      originalScheduledDate: data.originalScheduledDate.present
          ? data.originalScheduledDate.value
          : this.originalScheduledDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      dueTimeUtc: data.dueTimeUtc.present
          ? data.dueTimeUtc.value
          : this.dueTimeUtc,
      priority: data.priority.present ? data.priority.value : this.priority,
      checklistJson: data.checklistJson.present
          ? data.checklistJson.value
          : this.checklistJson,
      recurrenceRrule: data.recurrenceRrule.present
          ? data.recurrenceRrule.value
          : this.recurrenceRrule,
      maintenanceIntervalDays: data.maintenanceIntervalDays.present
          ? data.maintenanceIntervalDays.value
          : this.maintenanceIntervalDays,
      maintenanceLeadDays: data.maintenanceLeadDays.present
          ? data.maintenanceLeadDays.value
          : this.maintenanceLeadDays,
      lastCompletedDate: data.lastCompletedDate.present
          ? data.lastCompletedDate.value
          : this.lastCompletedDate,
      autoRollover: data.autoRollover.present
          ? data.autoRollover.value
          : this.autoRollover,
      reminderAtUtc: data.reminderAtUtc.present
          ? data.reminderAtUtc.value
          : this.reminderAtUtc,
      completedAtUtc: data.completedAtUtc.present
          ? data.completedAtUtc.value
          : this.completedAtUtc,
      isPrivate: data.isPrivate.present ? data.isPrivate.value : this.isPrivate,
      source: data.source.present ? data.source.value : this.source,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notesMd: $notesMd, ')
          ..write('status: $status, ')
          ..write('taskKind: $taskKind, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('originalScheduledDate: $originalScheduledDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueTimeUtc: $dueTimeUtc, ')
          ..write('priority: $priority, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('recurrenceRrule: $recurrenceRrule, ')
          ..write('maintenanceIntervalDays: $maintenanceIntervalDays, ')
          ..write('maintenanceLeadDays: $maintenanceLeadDays, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('autoRollover: $autoRollover, ')
          ..write('reminderAtUtc: $reminderAtUtc, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    notesMd,
    status,
    taskKind,
    scheduledDate,
    originalScheduledDate,
    dueDate,
    dueTimeUtc,
    priority,
    checklistJson,
    recurrenceRrule,
    maintenanceIntervalDays,
    maintenanceLeadDays,
    lastCompletedDate,
    autoRollover,
    reminderAtUtc,
    completedAtUtc,
    isPrivate,
    source,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.notesMd == this.notesMd &&
          other.status == this.status &&
          other.taskKind == this.taskKind &&
          other.scheduledDate == this.scheduledDate &&
          other.originalScheduledDate == this.originalScheduledDate &&
          other.dueDate == this.dueDate &&
          other.dueTimeUtc == this.dueTimeUtc &&
          other.priority == this.priority &&
          other.checklistJson == this.checklistJson &&
          other.recurrenceRrule == this.recurrenceRrule &&
          other.maintenanceIntervalDays == this.maintenanceIntervalDays &&
          other.maintenanceLeadDays == this.maintenanceLeadDays &&
          other.lastCompletedDate == this.lastCompletedDate &&
          other.autoRollover == this.autoRollover &&
          other.reminderAtUtc == this.reminderAtUtc &&
          other.completedAtUtc == this.completedAtUtc &&
          other.isPrivate == this.isPrivate &&
          other.source == this.source &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class TasksCompanion extends UpdateCompanion<TaskRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> notesMd;
  final Value<String> status;
  final Value<String> taskKind;
  final Value<String?> scheduledDate;
  final Value<String?> originalScheduledDate;
  final Value<String?> dueDate;
  final Value<int?> dueTimeUtc;
  final Value<int> priority;
  final Value<String> checklistJson;
  final Value<String?> recurrenceRrule;
  final Value<int?> maintenanceIntervalDays;
  final Value<int?> maintenanceLeadDays;
  final Value<String?> lastCompletedDate;
  final Value<bool> autoRollover;
  final Value<int?> reminderAtUtc;
  final Value<int?> completedAtUtc;
  final Value<bool> isPrivate;
  final Value<String> source;
  final Value<int> createdAtUtc;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notesMd = const Value.absent(),
    this.status = const Value.absent(),
    this.taskKind = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.originalScheduledDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueTimeUtc = const Value.absent(),
    this.priority = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.recurrenceRrule = const Value.absent(),
    this.maintenanceIntervalDays = const Value.absent(),
    this.maintenanceLeadDays = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    this.autoRollover = const Value.absent(),
    this.reminderAtUtc = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String title,
    this.notesMd = const Value.absent(),
    this.status = const Value.absent(),
    this.taskKind = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.originalScheduledDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.dueTimeUtc = const Value.absent(),
    this.priority = const Value.absent(),
    this.checklistJson = const Value.absent(),
    this.recurrenceRrule = const Value.absent(),
    this.maintenanceIntervalDays = const Value.absent(),
    this.maintenanceLeadDays = const Value.absent(),
    this.lastCompletedDate = const Value.absent(),
    this.autoRollover = const Value.absent(),
    this.reminderAtUtc = const Value.absent(),
    this.completedAtUtc = const Value.absent(),
    this.isPrivate = const Value.absent(),
    this.source = const Value.absent(),
    required int createdAtUtc,
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAtUtc = Value(createdAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<TaskRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? notesMd,
    Expression<String>? status,
    Expression<String>? taskKind,
    Expression<String>? scheduledDate,
    Expression<String>? originalScheduledDate,
    Expression<String>? dueDate,
    Expression<int>? dueTimeUtc,
    Expression<int>? priority,
    Expression<String>? checklistJson,
    Expression<String>? recurrenceRrule,
    Expression<int>? maintenanceIntervalDays,
    Expression<int>? maintenanceLeadDays,
    Expression<String>? lastCompletedDate,
    Expression<bool>? autoRollover,
    Expression<int>? reminderAtUtc,
    Expression<int>? completedAtUtc,
    Expression<bool>? isPrivate,
    Expression<String>? source,
    Expression<int>? createdAtUtc,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notesMd != null) 'notes_md': notesMd,
      if (status != null) 'status': status,
      if (taskKind != null) 'task_kind': taskKind,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (originalScheduledDate != null)
        'original_scheduled_date': originalScheduledDate,
      if (dueDate != null) 'due_date': dueDate,
      if (dueTimeUtc != null) 'due_time_utc': dueTimeUtc,
      if (priority != null) 'priority': priority,
      if (checklistJson != null) 'checklist_json': checklistJson,
      if (recurrenceRrule != null) 'recurrence_rrule': recurrenceRrule,
      if (maintenanceIntervalDays != null)
        'maintenance_interval_days': maintenanceIntervalDays,
      if (maintenanceLeadDays != null)
        'maintenance_lead_days': maintenanceLeadDays,
      if (lastCompletedDate != null) 'last_completed_date': lastCompletedDate,
      if (autoRollover != null) 'auto_rollover': autoRollover,
      if (reminderAtUtc != null) 'reminder_at_utc': reminderAtUtc,
      if (completedAtUtc != null) 'completed_at_utc': completedAtUtc,
      if (isPrivate != null) 'is_private': isPrivate,
      if (source != null) 'source': source,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? notesMd,
    Value<String>? status,
    Value<String>? taskKind,
    Value<String?>? scheduledDate,
    Value<String?>? originalScheduledDate,
    Value<String?>? dueDate,
    Value<int?>? dueTimeUtc,
    Value<int>? priority,
    Value<String>? checklistJson,
    Value<String?>? recurrenceRrule,
    Value<int?>? maintenanceIntervalDays,
    Value<int?>? maintenanceLeadDays,
    Value<String?>? lastCompletedDate,
    Value<bool>? autoRollover,
    Value<int?>? reminderAtUtc,
    Value<int?>? completedAtUtc,
    Value<bool>? isPrivate,
    Value<String>? source,
    Value<int>? createdAtUtc,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notesMd: notesMd ?? this.notesMd,
      status: status ?? this.status,
      taskKind: taskKind ?? this.taskKind,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      originalScheduledDate:
          originalScheduledDate ?? this.originalScheduledDate,
      dueDate: dueDate ?? this.dueDate,
      dueTimeUtc: dueTimeUtc ?? this.dueTimeUtc,
      priority: priority ?? this.priority,
      checklistJson: checklistJson ?? this.checklistJson,
      recurrenceRrule: recurrenceRrule ?? this.recurrenceRrule,
      maintenanceIntervalDays:
          maintenanceIntervalDays ?? this.maintenanceIntervalDays,
      maintenanceLeadDays: maintenanceLeadDays ?? this.maintenanceLeadDays,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      autoRollover: autoRollover ?? this.autoRollover,
      reminderAtUtc: reminderAtUtc ?? this.reminderAtUtc,
      completedAtUtc: completedAtUtc ?? this.completedAtUtc,
      isPrivate: isPrivate ?? this.isPrivate,
      source: source ?? this.source,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notesMd.present) {
      map['notes_md'] = Variable<String>(notesMd.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (taskKind.present) {
      map['task_kind'] = Variable<String>(taskKind.value);
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<String>(scheduledDate.value);
    }
    if (originalScheduledDate.present) {
      map['original_scheduled_date'] = Variable<String>(
        originalScheduledDate.value,
      );
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (dueTimeUtc.present) {
      map['due_time_utc'] = Variable<int>(dueTimeUtc.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (checklistJson.present) {
      map['checklist_json'] = Variable<String>(checklistJson.value);
    }
    if (recurrenceRrule.present) {
      map['recurrence_rrule'] = Variable<String>(recurrenceRrule.value);
    }
    if (maintenanceIntervalDays.present) {
      map['maintenance_interval_days'] = Variable<int>(
        maintenanceIntervalDays.value,
      );
    }
    if (maintenanceLeadDays.present) {
      map['maintenance_lead_days'] = Variable<int>(maintenanceLeadDays.value);
    }
    if (lastCompletedDate.present) {
      map['last_completed_date'] = Variable<String>(lastCompletedDate.value);
    }
    if (autoRollover.present) {
      map['auto_rollover'] = Variable<bool>(autoRollover.value);
    }
    if (reminderAtUtc.present) {
      map['reminder_at_utc'] = Variable<int>(reminderAtUtc.value);
    }
    if (completedAtUtc.present) {
      map['completed_at_utc'] = Variable<int>(completedAtUtc.value);
    }
    if (isPrivate.present) {
      map['is_private'] = Variable<bool>(isPrivate.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notesMd: $notesMd, ')
          ..write('status: $status, ')
          ..write('taskKind: $taskKind, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('originalScheduledDate: $originalScheduledDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('dueTimeUtc: $dueTimeUtc, ')
          ..write('priority: $priority, ')
          ..write('checklistJson: $checklistJson, ')
          ..write('recurrenceRrule: $recurrenceRrule, ')
          ..write('maintenanceIntervalDays: $maintenanceIntervalDays, ')
          ..write('maintenanceLeadDays: $maintenanceLeadDays, ')
          ..write('lastCompletedDate: $lastCompletedDate, ')
          ..write('autoRollover: $autoRollover, ')
          ..write('reminderAtUtc: $reminderAtUtc, ')
          ..write('completedAtUtc: $completedAtUtc, ')
          ..write('isPrivate: $isPrivate, ')
          ..write('source: $source, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityLinksTable extends EntityLinks
    with TableInfo<$EntityLinksTable, EntityLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkKindMeta = const VerificationMeta(
    'linkKind',
  );
  @override
  late final GeneratedColumn<String> linkKind = GeneratedColumn<String>(
    'link_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceType,
    sourceId,
    targetType,
    targetId,
    linkKind,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTypeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('link_kind')) {
      context.handle(
        _linkKindMeta,
        linkKind.isAcceptableOrUnknown(data['link_kind']!, _linkKindMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntityLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      linkKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_kind'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $EntityLinksTable createAlias(String alias) {
    return $EntityLinksTable(attachedDatabase, alias);
  }
}

class EntityLink extends DataClass implements Insertable<EntityLink> {
  final String id;
  final String sourceType;
  final String sourceId;
  final String targetType;
  final String targetId;
  final String linkKind;
  final int createdAtUtc;
  final String updatedHlc;
  final int? deletedAtUtc;
  const EntityLink({
    required this.id,
    required this.sourceType,
    required this.sourceId,
    required this.targetType,
    required this.targetId,
    required this.linkKind,
    required this.createdAtUtc,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['target_type'] = Variable<String>(targetType);
    map['target_id'] = Variable<String>(targetId);
    map['link_kind'] = Variable<String>(linkKind);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  EntityLinksCompanion toCompanion(bool nullToAbsent) {
    return EntityLinksCompanion(
      id: Value(id),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      targetType: Value(targetType),
      targetId: Value(targetId),
      linkKind: Value(linkKind),
      createdAtUtc: Value(createdAtUtc),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory EntityLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityLink(
      id: serializer.fromJson<String>(json['id']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      targetType: serializer.fromJson<String>(json['targetType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      linkKind: serializer.fromJson<String>(json['linkKind']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'targetType': serializer.toJson<String>(targetType),
      'targetId': serializer.toJson<String>(targetId),
      'linkKind': serializer.toJson<String>(linkKind),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  EntityLink copyWith({
    String? id,
    String? sourceType,
    String? sourceId,
    String? targetType,
    String? targetId,
    String? linkKind,
    int? createdAtUtc,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => EntityLink(
    id: id ?? this.id,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    targetType: targetType ?? this.targetType,
    targetId: targetId ?? this.targetId,
    linkKind: linkKind ?? this.linkKind,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  EntityLink copyWithCompanion(EntityLinksCompanion data) {
    return EntityLink(
      id: data.id.present ? data.id.value : this.id,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      linkKind: data.linkKind.present ? data.linkKind.value : this.linkKind,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityLink(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('linkKind: $linkKind, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceType,
    sourceId,
    targetType,
    targetId,
    linkKind,
    createdAtUtc,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityLink &&
          other.id == this.id &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId &&
          other.linkKind == this.linkKind &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class EntityLinksCompanion extends UpdateCompanion<EntityLink> {
  final Value<String> id;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String> targetType;
  final Value<String> targetId;
  final Value<String> linkKind;
  final Value<int> createdAtUtc;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const EntityLinksCompanion({
    this.id = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.linkKind = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityLinksCompanion.insert({
    required String id,
    required String sourceType,
    required String sourceId,
    required String targetType,
    required String targetId,
    this.linkKind = const Value.absent(),
    required int createdAtUtc,
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       targetType = Value(targetType),
       targetId = Value(targetId),
       createdAtUtc = Value(createdAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<EntityLink> custom({
    Expression<String>? id,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<String>? linkKind,
    Expression<int>? createdAtUtc,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (linkKind != null) 'link_kind': linkKind,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<String>? targetType,
    Value<String>? targetId,
    Value<String>? linkKind,
    Value<int>? createdAtUtc,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return EntityLinksCompanion(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      linkKind: linkKind ?? this.linkKind,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (linkKind.present) {
      map['link_kind'] = Variable<String>(linkKind.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityLinksCompanion(')
          ..write('id: $id, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('linkKind: $linkKind, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangeLogEntriesTable extends ChangeLogEntries
    with TableInfo<$ChangeLogEntriesTable, ChangeLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangeLogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldDeltasJsonMeta = const VerificationMeta(
    'fieldDeltasJson',
  );
  @override
  late final GeneratedColumn<String> fieldDeltasJson = GeneratedColumn<String>(
    'field_deltas_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousSnapshotJsonMeta =
      const VerificationMeta('previousSnapshotJson');
  @override
  late final GeneratedColumn<String> previousSnapshotJson =
      GeneratedColumn<String>(
        'previous_snapshot_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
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
  static const VerificationMeta _syncedAtUtcMeta = const VerificationMeta(
    'syncedAtUtc',
  );
  @override
  late final GeneratedColumn<int> syncedAtUtc = GeneratedColumn<int>(
    'synced_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    changeId,
    batchId,
    entityType,
    entityId,
    op,
    fieldDeltasJson,
    previousSnapshotJson,
    hlc,
    deviceId,
    source,
    syncedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChangeLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('field_deltas_json')) {
      context.handle(
        _fieldDeltasJsonMeta,
        fieldDeltasJson.isAcceptableOrUnknown(
          data['field_deltas_json']!,
          _fieldDeltasJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fieldDeltasJsonMeta);
    }
    if (data.containsKey('previous_snapshot_json')) {
      context.handle(
        _previousSnapshotJsonMeta,
        previousSnapshotJson.isAcceptableOrUnknown(
          data['previous_snapshot_json']!,
          _previousSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('synced_at_utc')) {
      context.handle(
        _syncedAtUtcMeta,
        syncedAtUtc.isAcceptableOrUnknown(
          data['synced_at_utc']!,
          _syncedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  ChangeLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeLogEntry(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      ),
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      fieldDeltasJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_deltas_json'],
      )!,
      previousSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_snapshot_json'],
      ),
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      syncedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at_utc'],
      ),
    );
  }

  @override
  $ChangeLogEntriesTable createAlias(String alias) {
    return $ChangeLogEntriesTable(attachedDatabase, alias);
  }
}

class ChangeLogEntry extends DataClass implements Insertable<ChangeLogEntry> {
  final int seq;
  final String changeId;
  final String? batchId;
  final String entityType;
  final String entityId;
  final String op;
  final String fieldDeltasJson;
  final String? previousSnapshotJson;
  final String hlc;
  final String deviceId;
  final String source;
  final int? syncedAtUtc;
  const ChangeLogEntry({
    required this.seq,
    required this.changeId,
    this.batchId,
    required this.entityType,
    required this.entityId,
    required this.op,
    required this.fieldDeltasJson,
    this.previousSnapshotJson,
    required this.hlc,
    required this.deviceId,
    required this.source,
    this.syncedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['change_id'] = Variable<String>(changeId);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<String>(batchId);
    }
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['op'] = Variable<String>(op);
    map['field_deltas_json'] = Variable<String>(fieldDeltasJson);
    if (!nullToAbsent || previousSnapshotJson != null) {
      map['previous_snapshot_json'] = Variable<String>(previousSnapshotJson);
    }
    map['hlc'] = Variable<String>(hlc);
    map['device_id'] = Variable<String>(deviceId);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || syncedAtUtc != null) {
      map['synced_at_utc'] = Variable<int>(syncedAtUtc);
    }
    return map;
  }

  ChangeLogEntriesCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogEntriesCompanion(
      seq: Value(seq),
      changeId: Value(changeId),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      op: Value(op),
      fieldDeltasJson: Value(fieldDeltasJson),
      previousSnapshotJson: previousSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(previousSnapshotJson),
      hlc: Value(hlc),
      deviceId: Value(deviceId),
      source: Value(source),
      syncedAtUtc: syncedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAtUtc),
    );
  }

  factory ChangeLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeLogEntry(
      seq: serializer.fromJson<int>(json['seq']),
      changeId: serializer.fromJson<String>(json['changeId']),
      batchId: serializer.fromJson<String?>(json['batchId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      op: serializer.fromJson<String>(json['op']),
      fieldDeltasJson: serializer.fromJson<String>(json['fieldDeltasJson']),
      previousSnapshotJson: serializer.fromJson<String?>(
        json['previousSnapshotJson'],
      ),
      hlc: serializer.fromJson<String>(json['hlc']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      source: serializer.fromJson<String>(json['source']),
      syncedAtUtc: serializer.fromJson<int?>(json['syncedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'changeId': serializer.toJson<String>(changeId),
      'batchId': serializer.toJson<String?>(batchId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'op': serializer.toJson<String>(op),
      'fieldDeltasJson': serializer.toJson<String>(fieldDeltasJson),
      'previousSnapshotJson': serializer.toJson<String?>(previousSnapshotJson),
      'hlc': serializer.toJson<String>(hlc),
      'deviceId': serializer.toJson<String>(deviceId),
      'source': serializer.toJson<String>(source),
      'syncedAtUtc': serializer.toJson<int?>(syncedAtUtc),
    };
  }

  ChangeLogEntry copyWith({
    int? seq,
    String? changeId,
    Value<String?> batchId = const Value.absent(),
    String? entityType,
    String? entityId,
    String? op,
    String? fieldDeltasJson,
    Value<String?> previousSnapshotJson = const Value.absent(),
    String? hlc,
    String? deviceId,
    String? source,
    Value<int?> syncedAtUtc = const Value.absent(),
  }) => ChangeLogEntry(
    seq: seq ?? this.seq,
    changeId: changeId ?? this.changeId,
    batchId: batchId.present ? batchId.value : this.batchId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    op: op ?? this.op,
    fieldDeltasJson: fieldDeltasJson ?? this.fieldDeltasJson,
    previousSnapshotJson: previousSnapshotJson.present
        ? previousSnapshotJson.value
        : this.previousSnapshotJson,
    hlc: hlc ?? this.hlc,
    deviceId: deviceId ?? this.deviceId,
    source: source ?? this.source,
    syncedAtUtc: syncedAtUtc.present ? syncedAtUtc.value : this.syncedAtUtc,
  );
  ChangeLogEntry copyWithCompanion(ChangeLogEntriesCompanion data) {
    return ChangeLogEntry(
      seq: data.seq.present ? data.seq.value : this.seq,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      op: data.op.present ? data.op.value : this.op,
      fieldDeltasJson: data.fieldDeltasJson.present
          ? data.fieldDeltasJson.value
          : this.fieldDeltasJson,
      previousSnapshotJson: data.previousSnapshotJson.present
          ? data.previousSnapshotJson.value
          : this.previousSnapshotJson,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      source: data.source.present ? data.source.value : this.source,
      syncedAtUtc: data.syncedAtUtc.present
          ? data.syncedAtUtc.value
          : this.syncedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogEntry(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('batchId: $batchId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('fieldDeltasJson: $fieldDeltasJson, ')
          ..write('previousSnapshotJson: $previousSnapshotJson, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('source: $source, ')
          ..write('syncedAtUtc: $syncedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    changeId,
    batchId,
    entityType,
    entityId,
    op,
    fieldDeltasJson,
    previousSnapshotJson,
    hlc,
    deviceId,
    source,
    syncedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeLogEntry &&
          other.seq == this.seq &&
          other.changeId == this.changeId &&
          other.batchId == this.batchId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.op == this.op &&
          other.fieldDeltasJson == this.fieldDeltasJson &&
          other.previousSnapshotJson == this.previousSnapshotJson &&
          other.hlc == this.hlc &&
          other.deviceId == this.deviceId &&
          other.source == this.source &&
          other.syncedAtUtc == this.syncedAtUtc);
}

class ChangeLogEntriesCompanion extends UpdateCompanion<ChangeLogEntry> {
  final Value<int> seq;
  final Value<String> changeId;
  final Value<String?> batchId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> op;
  final Value<String> fieldDeltasJson;
  final Value<String?> previousSnapshotJson;
  final Value<String> hlc;
  final Value<String> deviceId;
  final Value<String> source;
  final Value<int?> syncedAtUtc;
  const ChangeLogEntriesCompanion({
    this.seq = const Value.absent(),
    this.changeId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.op = const Value.absent(),
    this.fieldDeltasJson = const Value.absent(),
    this.previousSnapshotJson = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.source = const Value.absent(),
    this.syncedAtUtc = const Value.absent(),
  });
  ChangeLogEntriesCompanion.insert({
    this.seq = const Value.absent(),
    required String changeId,
    this.batchId = const Value.absent(),
    required String entityType,
    required String entityId,
    required String op,
    required String fieldDeltasJson,
    this.previousSnapshotJson = const Value.absent(),
    required String hlc,
    required String deviceId,
    required String source,
    this.syncedAtUtc = const Value.absent(),
  }) : changeId = Value(changeId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       op = Value(op),
       fieldDeltasJson = Value(fieldDeltasJson),
       hlc = Value(hlc),
       deviceId = Value(deviceId),
       source = Value(source);
  static Insertable<ChangeLogEntry> custom({
    Expression<int>? seq,
    Expression<String>? changeId,
    Expression<String>? batchId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? op,
    Expression<String>? fieldDeltasJson,
    Expression<String>? previousSnapshotJson,
    Expression<String>? hlc,
    Expression<String>? deviceId,
    Expression<String>? source,
    Expression<int>? syncedAtUtc,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (changeId != null) 'change_id': changeId,
      if (batchId != null) 'batch_id': batchId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (op != null) 'op': op,
      if (fieldDeltasJson != null) 'field_deltas_json': fieldDeltasJson,
      if (previousSnapshotJson != null)
        'previous_snapshot_json': previousSnapshotJson,
      if (hlc != null) 'hlc': hlc,
      if (deviceId != null) 'device_id': deviceId,
      if (source != null) 'source': source,
      if (syncedAtUtc != null) 'synced_at_utc': syncedAtUtc,
    });
  }

  ChangeLogEntriesCompanion copyWith({
    Value<int>? seq,
    Value<String>? changeId,
    Value<String?>? batchId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? op,
    Value<String>? fieldDeltasJson,
    Value<String?>? previousSnapshotJson,
    Value<String>? hlc,
    Value<String>? deviceId,
    Value<String>? source,
    Value<int?>? syncedAtUtc,
  }) {
    return ChangeLogEntriesCompanion(
      seq: seq ?? this.seq,
      changeId: changeId ?? this.changeId,
      batchId: batchId ?? this.batchId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      op: op ?? this.op,
      fieldDeltasJson: fieldDeltasJson ?? this.fieldDeltasJson,
      previousSnapshotJson: previousSnapshotJson ?? this.previousSnapshotJson,
      hlc: hlc ?? this.hlc,
      deviceId: deviceId ?? this.deviceId,
      source: source ?? this.source,
      syncedAtUtc: syncedAtUtc ?? this.syncedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (fieldDeltasJson.present) {
      map['field_deltas_json'] = Variable<String>(fieldDeltasJson.value);
    }
    if (previousSnapshotJson.present) {
      map['previous_snapshot_json'] = Variable<String>(
        previousSnapshotJson.value,
      );
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (syncedAtUtc.present) {
      map['synced_at_utc'] = Variable<int>(syncedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogEntriesCompanion(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('batchId: $batchId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('op: $op, ')
          ..write('fieldDeltasJson: $fieldDeltasJson, ')
          ..write('previousSnapshotJson: $previousSnapshotJson, ')
          ..write('hlc: $hlc, ')
          ..write('deviceId: $deviceId, ')
          ..write('source: $source, ')
          ..write('syncedAtUtc: $syncedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $McpStagedProposalsTable extends McpStagedProposals
    with TableInfo<$McpStagedProposalsTable, McpStagedProposal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $McpStagedProposalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionTypeMeta = const VerificationMeta(
    'actionType',
  );
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
    'action_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proposedPayloadJsonMeta =
      const VerificationMeta('proposedPayloadJson');
  @override
  late final GeneratedColumn<String> proposedPayloadJson =
      GeneratedColumn<String>(
        'proposed_payload_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _diffSummaryMeta = const VerificationMeta(
    'diffSummary',
  );
  @override
  late final GeneratedColumn<String> diffSummary = GeneratedColumn<String>(
    'diff_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiRationaleMeta = const VerificationMeta(
    'aiRationale',
  );
  @override
  late final GeneratedColumn<String> aiRationale = GeneratedColumn<String>(
    'ai_rationale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedAtUtcMeta = const VerificationMeta(
    'resolvedAtUtc',
  );
  @override
  late final GeneratedColumn<int> resolvedAtUtc = GeneratedColumn<int>(
    'resolved_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchId,
    actionType,
    entityType,
    entityId,
    proposedPayloadJson,
    diffSummary,
    aiRationale,
    status,
    createdAtUtc,
    resolvedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mcp_staged_proposals';
  @override
  VerificationContext validateIntegrity(
    Insertable<McpStagedProposal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
        _actionTypeMeta,
        actionType.isAcceptableOrUnknown(data['action_type']!, _actionTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_actionTypeMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('proposed_payload_json')) {
      context.handle(
        _proposedPayloadJsonMeta,
        proposedPayloadJson.isAcceptableOrUnknown(
          data['proposed_payload_json']!,
          _proposedPayloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_proposedPayloadJsonMeta);
    }
    if (data.containsKey('diff_summary')) {
      context.handle(
        _diffSummaryMeta,
        diffSummary.isAcceptableOrUnknown(
          data['diff_summary']!,
          _diffSummaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_diffSummaryMeta);
    }
    if (data.containsKey('ai_rationale')) {
      context.handle(
        _aiRationaleMeta,
        aiRationale.isAcceptableOrUnknown(
          data['ai_rationale']!,
          _aiRationaleMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('resolved_at_utc')) {
      context.handle(
        _resolvedAtUtcMeta,
        resolvedAtUtc.isAcceptableOrUnknown(
          data['resolved_at_utc']!,
          _resolvedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  McpStagedProposal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return McpStagedProposal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      actionType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_type'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      ),
      proposedPayloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposed_payload_json'],
      )!,
      diffSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diff_summary'],
      )!,
      aiRationale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_rationale'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      resolvedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resolved_at_utc'],
      ),
    );
  }

  @override
  $McpStagedProposalsTable createAlias(String alias) {
    return $McpStagedProposalsTable(attachedDatabase, alias);
  }
}

class McpStagedProposal extends DataClass
    implements Insertable<McpStagedProposal> {
  final String id;
  final String batchId;
  final String actionType;
  final String entityType;
  final String? entityId;
  final String proposedPayloadJson;
  final String diffSummary;
  final String aiRationale;
  final String status;
  final int createdAtUtc;
  final int? resolvedAtUtc;
  const McpStagedProposal({
    required this.id,
    required this.batchId,
    required this.actionType,
    required this.entityType,
    this.entityId,
    required this.proposedPayloadJson,
    required this.diffSummary,
    required this.aiRationale,
    required this.status,
    required this.createdAtUtc,
    this.resolvedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_id'] = Variable<String>(batchId);
    map['action_type'] = Variable<String>(actionType);
    map['entity_type'] = Variable<String>(entityType);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['proposed_payload_json'] = Variable<String>(proposedPayloadJson);
    map['diff_summary'] = Variable<String>(diffSummary);
    map['ai_rationale'] = Variable<String>(aiRationale);
    map['status'] = Variable<String>(status);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    if (!nullToAbsent || resolvedAtUtc != null) {
      map['resolved_at_utc'] = Variable<int>(resolvedAtUtc);
    }
    return map;
  }

  McpStagedProposalsCompanion toCompanion(bool nullToAbsent) {
    return McpStagedProposalsCompanion(
      id: Value(id),
      batchId: Value(batchId),
      actionType: Value(actionType),
      entityType: Value(entityType),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      proposedPayloadJson: Value(proposedPayloadJson),
      diffSummary: Value(diffSummary),
      aiRationale: Value(aiRationale),
      status: Value(status),
      createdAtUtc: Value(createdAtUtc),
      resolvedAtUtc: resolvedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAtUtc),
    );
  }

  factory McpStagedProposal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return McpStagedProposal(
      id: serializer.fromJson<String>(json['id']),
      batchId: serializer.fromJson<String>(json['batchId']),
      actionType: serializer.fromJson<String>(json['actionType']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      proposedPayloadJson: serializer.fromJson<String>(
        json['proposedPayloadJson'],
      ),
      diffSummary: serializer.fromJson<String>(json['diffSummary']),
      aiRationale: serializer.fromJson<String>(json['aiRationale']),
      status: serializer.fromJson<String>(json['status']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      resolvedAtUtc: serializer.fromJson<int?>(json['resolvedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchId': serializer.toJson<String>(batchId),
      'actionType': serializer.toJson<String>(actionType),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String?>(entityId),
      'proposedPayloadJson': serializer.toJson<String>(proposedPayloadJson),
      'diffSummary': serializer.toJson<String>(diffSummary),
      'aiRationale': serializer.toJson<String>(aiRationale),
      'status': serializer.toJson<String>(status),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'resolvedAtUtc': serializer.toJson<int?>(resolvedAtUtc),
    };
  }

  McpStagedProposal copyWith({
    String? id,
    String? batchId,
    String? actionType,
    String? entityType,
    Value<String?> entityId = const Value.absent(),
    String? proposedPayloadJson,
    String? diffSummary,
    String? aiRationale,
    String? status,
    int? createdAtUtc,
    Value<int?> resolvedAtUtc = const Value.absent(),
  }) => McpStagedProposal(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    actionType: actionType ?? this.actionType,
    entityType: entityType ?? this.entityType,
    entityId: entityId.present ? entityId.value : this.entityId,
    proposedPayloadJson: proposedPayloadJson ?? this.proposedPayloadJson,
    diffSummary: diffSummary ?? this.diffSummary,
    aiRationale: aiRationale ?? this.aiRationale,
    status: status ?? this.status,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    resolvedAtUtc: resolvedAtUtc.present
        ? resolvedAtUtc.value
        : this.resolvedAtUtc,
  );
  McpStagedProposal copyWithCompanion(McpStagedProposalsCompanion data) {
    return McpStagedProposal(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      actionType: data.actionType.present
          ? data.actionType.value
          : this.actionType,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      proposedPayloadJson: data.proposedPayloadJson.present
          ? data.proposedPayloadJson.value
          : this.proposedPayloadJson,
      diffSummary: data.diffSummary.present
          ? data.diffSummary.value
          : this.diffSummary,
      aiRationale: data.aiRationale.present
          ? data.aiRationale.value
          : this.aiRationale,
      status: data.status.present ? data.status.value : this.status,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      resolvedAtUtc: data.resolvedAtUtc.present
          ? data.resolvedAtUtc.value
          : this.resolvedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('McpStagedProposal(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('actionType: $actionType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('proposedPayloadJson: $proposedPayloadJson, ')
          ..write('diffSummary: $diffSummary, ')
          ..write('aiRationale: $aiRationale, ')
          ..write('status: $status, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('resolvedAtUtc: $resolvedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchId,
    actionType,
    entityType,
    entityId,
    proposedPayloadJson,
    diffSummary,
    aiRationale,
    status,
    createdAtUtc,
    resolvedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is McpStagedProposal &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.actionType == this.actionType &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.proposedPayloadJson == this.proposedPayloadJson &&
          other.diffSummary == this.diffSummary &&
          other.aiRationale == this.aiRationale &&
          other.status == this.status &&
          other.createdAtUtc == this.createdAtUtc &&
          other.resolvedAtUtc == this.resolvedAtUtc);
}

class McpStagedProposalsCompanion extends UpdateCompanion<McpStagedProposal> {
  final Value<String> id;
  final Value<String> batchId;
  final Value<String> actionType;
  final Value<String> entityType;
  final Value<String?> entityId;
  final Value<String> proposedPayloadJson;
  final Value<String> diffSummary;
  final Value<String> aiRationale;
  final Value<String> status;
  final Value<int> createdAtUtc;
  final Value<int?> resolvedAtUtc;
  final Value<int> rowid;
  const McpStagedProposalsCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.actionType = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.proposedPayloadJson = const Value.absent(),
    this.diffSummary = const Value.absent(),
    this.aiRationale = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.resolvedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  McpStagedProposalsCompanion.insert({
    required String id,
    required String batchId,
    required String actionType,
    required String entityType,
    this.entityId = const Value.absent(),
    required String proposedPayloadJson,
    required String diffSummary,
    this.aiRationale = const Value.absent(),
    this.status = const Value.absent(),
    required int createdAtUtc,
    this.resolvedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchId = Value(batchId),
       actionType = Value(actionType),
       entityType = Value(entityType),
       proposedPayloadJson = Value(proposedPayloadJson),
       diffSummary = Value(diffSummary),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<McpStagedProposal> custom({
    Expression<String>? id,
    Expression<String>? batchId,
    Expression<String>? actionType,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? proposedPayloadJson,
    Expression<String>? diffSummary,
    Expression<String>? aiRationale,
    Expression<String>? status,
    Expression<int>? createdAtUtc,
    Expression<int>? resolvedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (actionType != null) 'action_type': actionType,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (proposedPayloadJson != null)
        'proposed_payload_json': proposedPayloadJson,
      if (diffSummary != null) 'diff_summary': diffSummary,
      if (aiRationale != null) 'ai_rationale': aiRationale,
      if (status != null) 'status': status,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (resolvedAtUtc != null) 'resolved_at_utc': resolvedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  McpStagedProposalsCompanion copyWith({
    Value<String>? id,
    Value<String>? batchId,
    Value<String>? actionType,
    Value<String>? entityType,
    Value<String?>? entityId,
    Value<String>? proposedPayloadJson,
    Value<String>? diffSummary,
    Value<String>? aiRationale,
    Value<String>? status,
    Value<int>? createdAtUtc,
    Value<int?>? resolvedAtUtc,
    Value<int>? rowid,
  }) {
    return McpStagedProposalsCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      actionType: actionType ?? this.actionType,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      proposedPayloadJson: proposedPayloadJson ?? this.proposedPayloadJson,
      diffSummary: diffSummary ?? this.diffSummary,
      aiRationale: aiRationale ?? this.aiRationale,
      status: status ?? this.status,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      resolvedAtUtc: resolvedAtUtc ?? this.resolvedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (proposedPayloadJson.present) {
      map['proposed_payload_json'] = Variable<String>(
        proposedPayloadJson.value,
      );
    }
    if (diffSummary.present) {
      map['diff_summary'] = Variable<String>(diffSummary.value);
    }
    if (aiRationale.present) {
      map['ai_rationale'] = Variable<String>(aiRationale.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (resolvedAtUtc.present) {
      map['resolved_at_utc'] = Variable<int>(resolvedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('McpStagedProposalsCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('actionType: $actionType, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('proposedPayloadJson: $proposedPayloadJson, ')
          ..write('diffSummary: $diffSummary, ')
          ..write('aiRationale: $aiRationale, ')
          ..write('status: $status, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('resolvedAtUtc: $resolvedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationStatesTable extends NotificationStates
    with TableInfo<$NotificationStatesTable, NotificationStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fireAtUtcMeta = const VerificationMeta(
    'fireAtUtc',
  );
  @override
  late final GeneratedColumn<int> fireAtUtc = GeneratedColumn<int>(
    'fire_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('scheduled'),
  );
  static const VerificationMeta _snoozedUntilUtcMeta = const VerificationMeta(
    'snoozedUntilUtc',
  );
  @override
  late final GeneratedColumn<int> snoozedUntilUtc = GeneratedColumn<int>(
    'snoozed_until_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    occurrenceKey,
    fireAtUtc,
    status,
    snoozedUntilUtc,
    updatedHlc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceKeyMeta);
    }
    if (data.containsKey('fire_at_utc')) {
      context.handle(
        _fireAtUtcMeta,
        fireAtUtc.isAcceptableOrUnknown(data['fire_at_utc']!, _fireAtUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_fireAtUtcMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('snoozed_until_utc')) {
      context.handle(
        _snoozedUntilUtcMeta,
        snoozedUntilUtc.isAcceptableOrUnknown(
          data['snoozed_until_utc']!,
          _snoozedUntilUtcMeta,
        ),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      )!,
      fireAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fire_at_utc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      snoozedUntilUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snoozed_until_utc'],
      ),
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
    );
  }

  @override
  $NotificationStatesTable createAlias(String alias) {
    return $NotificationStatesTable(attachedDatabase, alias);
  }
}

class NotificationStateRow extends DataClass
    implements Insertable<NotificationStateRow> {
  final String id;
  final String entityType;
  final String entityId;
  final String occurrenceKey;
  final int fireAtUtc;
  final String status;
  final int? snoozedUntilUtc;
  final String updatedHlc;
  const NotificationStateRow({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.occurrenceKey,
    required this.fireAtUtc,
    required this.status,
    this.snoozedUntilUtc,
    required this.updatedHlc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['occurrence_key'] = Variable<String>(occurrenceKey);
    map['fire_at_utc'] = Variable<int>(fireAtUtc);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || snoozedUntilUtc != null) {
      map['snoozed_until_utc'] = Variable<int>(snoozedUntilUtc);
    }
    map['updated_hlc'] = Variable<String>(updatedHlc);
    return map;
  }

  NotificationStatesCompanion toCompanion(bool nullToAbsent) {
    return NotificationStatesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      occurrenceKey: Value(occurrenceKey),
      fireAtUtc: Value(fireAtUtc),
      status: Value(status),
      snoozedUntilUtc: snoozedUntilUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntilUtc),
      updatedHlc: Value(updatedHlc),
    );
  }

  factory NotificationStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationStateRow(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      occurrenceKey: serializer.fromJson<String>(json['occurrenceKey']),
      fireAtUtc: serializer.fromJson<int>(json['fireAtUtc']),
      status: serializer.fromJson<String>(json['status']),
      snoozedUntilUtc: serializer.fromJson<int?>(json['snoozedUntilUtc']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'occurrenceKey': serializer.toJson<String>(occurrenceKey),
      'fireAtUtc': serializer.toJson<int>(fireAtUtc),
      'status': serializer.toJson<String>(status),
      'snoozedUntilUtc': serializer.toJson<int?>(snoozedUntilUtc),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
    };
  }

  NotificationStateRow copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? occurrenceKey,
    int? fireAtUtc,
    String? status,
    Value<int?> snoozedUntilUtc = const Value.absent(),
    String? updatedHlc,
  }) => NotificationStateRow(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    occurrenceKey: occurrenceKey ?? this.occurrenceKey,
    fireAtUtc: fireAtUtc ?? this.fireAtUtc,
    status: status ?? this.status,
    snoozedUntilUtc: snoozedUntilUtc.present
        ? snoozedUntilUtc.value
        : this.snoozedUntilUtc,
    updatedHlc: updatedHlc ?? this.updatedHlc,
  );
  NotificationStateRow copyWithCompanion(NotificationStatesCompanion data) {
    return NotificationStateRow(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
      fireAtUtc: data.fireAtUtc.present ? data.fireAtUtc.value : this.fireAtUtc,
      status: data.status.present ? data.status.value : this.status,
      snoozedUntilUtc: data.snoozedUntilUtc.present
          ? data.snoozedUntilUtc.value
          : this.snoozedUntilUtc,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationStateRow(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('fireAtUtc: $fireAtUtc, ')
          ..write('status: $status, ')
          ..write('snoozedUntilUtc: $snoozedUntilUtc, ')
          ..write('updatedHlc: $updatedHlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    occurrenceKey,
    fireAtUtc,
    status,
    snoozedUntilUtc,
    updatedHlc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationStateRow &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.occurrenceKey == this.occurrenceKey &&
          other.fireAtUtc == this.fireAtUtc &&
          other.status == this.status &&
          other.snoozedUntilUtc == this.snoozedUntilUtc &&
          other.updatedHlc == this.updatedHlc);
}

class NotificationStatesCompanion
    extends UpdateCompanion<NotificationStateRow> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> occurrenceKey;
  final Value<int> fireAtUtc;
  final Value<String> status;
  final Value<int?> snoozedUntilUtc;
  final Value<String> updatedHlc;
  final Value<int> rowid;
  const NotificationStatesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.fireAtUtc = const Value.absent(),
    this.status = const Value.absent(),
    this.snoozedUntilUtc = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationStatesCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String occurrenceKey,
    required int fireAtUtc,
    this.status = const Value.absent(),
    this.snoozedUntilUtc = const Value.absent(),
    required String updatedHlc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       occurrenceKey = Value(occurrenceKey),
       fireAtUtc = Value(fireAtUtc),
       updatedHlc = Value(updatedHlc);
  static Insertable<NotificationStateRow> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? occurrenceKey,
    Expression<int>? fireAtUtc,
    Expression<String>? status,
    Expression<int>? snoozedUntilUtc,
    Expression<String>? updatedHlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (fireAtUtc != null) 'fire_at_utc': fireAtUtc,
      if (status != null) 'status': status,
      if (snoozedUntilUtc != null) 'snoozed_until_utc': snoozedUntilUtc,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationStatesCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? occurrenceKey,
    Value<int>? fireAtUtc,
    Value<String>? status,
    Value<int?>? snoozedUntilUtc,
    Value<String>? updatedHlc,
    Value<int>? rowid,
  }) {
    return NotificationStatesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      fireAtUtc: fireAtUtc ?? this.fireAtUtc,
      status: status ?? this.status,
      snoozedUntilUtc: snoozedUntilUtc ?? this.snoozedUntilUtc,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (fireAtUtc.present) {
      map['fire_at_utc'] = Variable<int>(fireAtUtc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (snoozedUntilUtc.present) {
      map['snoozed_until_utc'] = Variable<int>(snoozedUntilUtc.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationStatesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('fireAtUtc: $fireAtUtc, ')
          ..write('status: $status, ')
          ..write('snoozedUntilUtc: $snoozedUntilUtc, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedViewsTable extends SavedViews
    with TableInfo<$SavedViewsTable, SavedView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedViewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewKindMeta = const VerificationMeta(
    'viewKind',
  );
  @override
  late final GeneratedColumn<String> viewKind = GeneratedColumn<String>(
    'view_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedHlcMeta = const VerificationMeta(
    'updatedHlc',
  );
  @override
  late final GeneratedColumn<String> updatedHlc = GeneratedColumn<String>(
    'updated_hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<int> deletedAtUtc = GeneratedColumn<int>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    viewKind,
    configJson,
    sortOrder,
    updatedHlc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_views';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedView> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('view_kind')) {
      context.handle(
        _viewKindMeta,
        viewKind.isAcceptableOrUnknown(data['view_kind']!, _viewKindMeta),
      );
    } else if (isInserting) {
      context.missing(_viewKindMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('updated_hlc')) {
      context.handle(
        _updatedHlcMeta,
        updatedHlc.isAcceptableOrUnknown(data['updated_hlc']!, _updatedHlcMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedHlcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedView(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      viewKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}view_kind'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_hlc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $SavedViewsTable createAlias(String alias) {
    return $SavedViewsTable(attachedDatabase, alias);
  }
}

class SavedView extends DataClass implements Insertable<SavedView> {
  final String id;
  final String name;
  final String viewKind;
  final String configJson;
  final int sortOrder;
  final String updatedHlc;
  final int? deletedAtUtc;
  const SavedView({
    required this.id,
    required this.name,
    required this.viewKind,
    required this.configJson,
    required this.sortOrder,
    required this.updatedHlc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['view_kind'] = Variable<String>(viewKind);
    map['config_json'] = Variable<String>(configJson);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_hlc'] = Variable<String>(updatedHlc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc);
    }
    return map;
  }

  SavedViewsCompanion toCompanion(bool nullToAbsent) {
    return SavedViewsCompanion(
      id: Value(id),
      name: Value(name),
      viewKind: Value(viewKind),
      configJson: Value(configJson),
      sortOrder: Value(sortOrder),
      updatedHlc: Value(updatedHlc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory SavedView.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedView(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      viewKind: serializer.fromJson<String>(json['viewKind']),
      configJson: serializer.fromJson<String>(json['configJson']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedHlc: serializer.fromJson<String>(json['updatedHlc']),
      deletedAtUtc: serializer.fromJson<int?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'viewKind': serializer.toJson<String>(viewKind),
      'configJson': serializer.toJson<String>(configJson),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedHlc': serializer.toJson<String>(updatedHlc),
      'deletedAtUtc': serializer.toJson<int?>(deletedAtUtc),
    };
  }

  SavedView copyWith({
    String? id,
    String? name,
    String? viewKind,
    String? configJson,
    int? sortOrder,
    String? updatedHlc,
    Value<int?> deletedAtUtc = const Value.absent(),
  }) => SavedView(
    id: id ?? this.id,
    name: name ?? this.name,
    viewKind: viewKind ?? this.viewKind,
    configJson: configJson ?? this.configJson,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedHlc: updatedHlc ?? this.updatedHlc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  SavedView copyWithCompanion(SavedViewsCompanion data) {
    return SavedView(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      viewKind: data.viewKind.present ? data.viewKind.value : this.viewKind,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedHlc: data.updatedHlc.present
          ? data.updatedHlc.value
          : this.updatedHlc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedView(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('viewKind: $viewKind, ')
          ..write('configJson: $configJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    viewKind,
    configJson,
    sortOrder,
    updatedHlc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedView &&
          other.id == this.id &&
          other.name == this.name &&
          other.viewKind == this.viewKind &&
          other.configJson == this.configJson &&
          other.sortOrder == this.sortOrder &&
          other.updatedHlc == this.updatedHlc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class SavedViewsCompanion extends UpdateCompanion<SavedView> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> viewKind;
  final Value<String> configJson;
  final Value<int> sortOrder;
  final Value<String> updatedHlc;
  final Value<int?> deletedAtUtc;
  final Value<int> rowid;
  const SavedViewsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.viewKind = const Value.absent(),
    this.configJson = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedHlc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedViewsCompanion.insert({
    required String id,
    required String name,
    required String viewKind,
    required String configJson,
    this.sortOrder = const Value.absent(),
    required String updatedHlc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       viewKind = Value(viewKind),
       configJson = Value(configJson),
       updatedHlc = Value(updatedHlc);
  static Insertable<SavedView> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? viewKind,
    Expression<String>? configJson,
    Expression<int>? sortOrder,
    Expression<String>? updatedHlc,
    Expression<int>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (viewKind != null) 'view_kind': viewKind,
      if (configJson != null) 'config_json': configJson,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedHlc != null) 'updated_hlc': updatedHlc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedViewsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? viewKind,
    Value<String>? configJson,
    Value<int>? sortOrder,
    Value<String>? updatedHlc,
    Value<int?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return SavedViewsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      viewKind: viewKind ?? this.viewKind,
      configJson: configJson ?? this.configJson,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedHlc: updatedHlc ?? this.updatedHlc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (viewKind.present) {
      map['view_kind'] = Variable<String>(viewKind.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedHlc.present) {
      map['updated_hlc'] = Variable<String>(updatedHlc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<int>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedViewsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('viewKind: $viewKind, ')
          ..write('configJson: $configJson, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedHlc: $updatedHlc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  final int updatedAtUtc;
  const AppPreference({
    required this.key,
    required this.value,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory AppPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  AppPreference copyWith({String? key, String? value, int? updatedAtUtc}) =>
      AppPreference(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<AppPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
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
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AtlasRegionsTable atlasRegions = $AtlasRegionsTable(this);
  late final $AtlasErasTable atlasEras = $AtlasErasTable(this);
  late final $AtlasGoalsTable atlasGoals = $AtlasGoalsTable(this);
  late final $AtlasMilestonesTable atlasMilestones = $AtlasMilestonesTable(
    this,
  );
  late final $JournalDaysTable journalDays = $JournalDaysTable(this);
  late final $JournalConflictsTable journalConflicts = $JournalConflictsTable(
    this,
  );
  late final $LogSchemasTable logSchemas = $LogSchemasTable(this);
  late final $LogSchemaVersionsTable logSchemaVersions =
      $LogSchemaVersionsTable(this);
  late final $LogNodesTable logNodes = $LogNodesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $EntityLinksTable entityLinks = $EntityLinksTable(this);
  late final $ChangeLogEntriesTable changeLogEntries = $ChangeLogEntriesTable(
    this,
  );
  late final $McpStagedProposalsTable mcpStagedProposals =
      $McpStagedProposalsTable(this);
  late final $NotificationStatesTable notificationStates =
      $NotificationStatesTable(this);
  late final $SavedViewsTable savedViews = $SavedViewsTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final Index idxLogNodesLogicalDate = Index(
    'idx_log_nodes_logical_date',
    'CREATE INDEX idx_log_nodes_logical_date ON log_nodes (logical_date)',
  );
  late final Index idxLogNodesOccurredAtUtc = Index(
    'idx_log_nodes_occurred_at_utc',
    'CREATE INDEX idx_log_nodes_occurred_at_utc ON log_nodes (occurred_at_utc)',
  );
  late final Index idxLogNodesSchemaDate = Index(
    'idx_log_nodes_schema_date',
    'CREATE INDEX idx_log_nodes_schema_date ON log_nodes (schema_id, logical_date)',
  );
  late final Index idxTasksStatusScheduled = Index(
    'idx_tasks_status_scheduled',
    'CREATE INDEX idx_tasks_status_scheduled ON tasks (status, scheduled_date)',
  );
  late final Index idxTasksDueDate = Index(
    'idx_tasks_due_date',
    'CREATE INDEX idx_tasks_due_date ON tasks (due_date)',
  );
  late final Index idxTasksKindStatus = Index(
    'idx_tasks_kind_status',
    'CREATE INDEX idx_tasks_kind_status ON tasks (task_kind, status)',
  );
  late final Index idxEntityLinksSource = Index(
    'idx_entity_links_source',
    'CREATE INDEX idx_entity_links_source ON entity_links (source_type, source_id)',
  );
  late final Index idxEntityLinksTarget = Index(
    'idx_entity_links_target',
    'CREATE INDEX idx_entity_links_target ON entity_links (target_type, target_id)',
  );
  late final Index idxChangeLogSyncedSeq = Index(
    'idx_change_log_synced_seq',
    'CREATE INDEX idx_change_log_synced_seq ON change_log (synced_at_utc, seq)',
  );
  late final Index idxChangeLogEntity = Index(
    'idx_change_log_entity',
    'CREATE INDEX idx_change_log_entity ON change_log (entity_type, entity_id)',
  );
  late final Index idxNotificationStateStatusFire = Index(
    'idx_notification_state_status_fire',
    'CREATE INDEX idx_notification_state_status_fire ON notification_state (status, fire_at_utc)',
  );
  late final SearchDao searchDao = SearchDao(this as AppDatabase);
  late final ChangeLogDao changeLogDao = ChangeLogDao(this as AppDatabase);
  late final PreferencesDao preferencesDao = PreferencesDao(
    this as AppDatabase,
  );
  late final AtlasDao atlasDao = AtlasDao(this as AppDatabase);
  late final LogNodeDao logNodeDao = LogNodeDao(this as AppDatabase);
  late final JournalDao journalDao = JournalDao(this as AppDatabase);
  late final PlanDao planDao = PlanDao(this as AppDatabase);
  late final DataCentreDao dataCentreDao = DataCentreDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    atlasRegions,
    atlasEras,
    atlasGoals,
    atlasMilestones,
    journalDays,
    journalConflicts,
    logSchemas,
    logSchemaVersions,
    logNodes,
    tasks,
    entityLinks,
    changeLogEntries,
    mcpStagedProposals,
    notificationStates,
    savedViews,
    appPreferences,
    idxLogNodesLogicalDate,
    idxLogNodesOccurredAtUtc,
    idxLogNodesSchemaDate,
    idxTasksStatusScheduled,
    idxTasksDueDate,
    idxTasksKindStatus,
    idxEntityLinksSource,
    idxEntityLinksTarget,
    idxChangeLogSyncedSeq,
    idxChangeLogEntity,
    idxNotificationStateStatusFire,
  ];
}

typedef $$AtlasRegionsTableCreateCompanionBuilder =
    AtlasRegionsCompanion Function({
      required String id,
      required String name,
      Value<String> description,
      Value<String> iconKey,
      Value<String?> accentToken,
      Value<int> sortOrder,
      Value<int?> archivedAtUtc,
      Value<String> source,
      required String updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$AtlasRegionsTableUpdateCompanionBuilder =
    AtlasRegionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> iconKey,
      Value<String?> accentToken,
      Value<int> sortOrder,
      Value<int?> archivedAtUtc,
      Value<String> source,
      Value<String> updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$AtlasRegionsTableReferences
    extends BaseReferences<_$AppDatabase, $AtlasRegionsTable, AtlasRegion> {
  $$AtlasRegionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AtlasErasTable, List<AtlasEra>>
  _atlasErasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.atlasEras,
    aliasName: 'atlas_regions__id__atlas_eras__region_id',
  );

  $$AtlasErasTableProcessedTableManager get atlasErasRefs {
    final manager = $$AtlasErasTableTableManager(
      $_db,
      $_db.atlasEras,
    ).filter((f) => f.regionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atlasErasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AtlasGoalsTable, List<AtlasGoal>>
  _atlasGoalsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.atlasGoals,
    aliasName: 'atlas_regions__id__atlas_goals__region_id',
  );

  $$AtlasGoalsTableProcessedTableManager get atlasGoalsRefs {
    final manager = $$AtlasGoalsTableTableManager(
      $_db,
      $_db.atlasGoals,
    ).filter((f) => f.regionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atlasGoalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AtlasRegionsTableFilterComposer
    extends Composer<_$AppDatabase, $AtlasRegionsTable> {
  $$AtlasRegionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentToken => $composableBuilder(
    column: $table.accentToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> atlasErasRefs(
    Expression<bool> Function($$AtlasErasTableFilterComposer f) f,
  ) {
    final $$AtlasErasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasEras,
      getReferencedColumn: (t) => t.regionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasErasTableFilterComposer(
            $db: $db,
            $table: $db.atlasEras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> atlasGoalsRefs(
    Expression<bool> Function($$AtlasGoalsTableFilterComposer f) f,
  ) {
    final $$AtlasGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasGoals,
      getReferencedColumn: (t) => t.regionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasGoalsTableFilterComposer(
            $db: $db,
            $table: $db.atlasGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AtlasRegionsTableOrderingComposer
    extends Composer<_$AppDatabase, $AtlasRegionsTable> {
  $$AtlasRegionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentToken => $composableBuilder(
    column: $table.accentToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AtlasRegionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AtlasRegionsTable> {
  $$AtlasRegionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get accentToken => $composableBuilder(
    column: $table.accentToken,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  Expression<T> atlasErasRefs<T extends Object>(
    Expression<T> Function($$AtlasErasTableAnnotationComposer a) f,
  ) {
    final $$AtlasErasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasEras,
      getReferencedColumn: (t) => t.regionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasErasTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasEras,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> atlasGoalsRefs<T extends Object>(
    Expression<T> Function($$AtlasGoalsTableAnnotationComposer a) f,
  ) {
    final $$AtlasGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasGoals,
      getReferencedColumn: (t) => t.regionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AtlasRegionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AtlasRegionsTable,
          AtlasRegion,
          $$AtlasRegionsTableFilterComposer,
          $$AtlasRegionsTableOrderingComposer,
          $$AtlasRegionsTableAnnotationComposer,
          $$AtlasRegionsTableCreateCompanionBuilder,
          $$AtlasRegionsTableUpdateCompanionBuilder,
          (AtlasRegion, $$AtlasRegionsTableReferences),
          AtlasRegion,
          PrefetchHooks Function({bool atlasErasRefs, bool atlasGoalsRefs})
        > {
  $$AtlasRegionsTableTableManager(_$AppDatabase db, $AtlasRegionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AtlasRegionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AtlasRegionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AtlasRegionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String?> accentToken = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> archivedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasRegionsCompanion(
                id: id,
                name: name,
                description: description,
                iconKey: iconKey,
                accentToken: accentToken,
                sortOrder: sortOrder,
                archivedAtUtc: archivedAtUtc,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String?> accentToken = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> archivedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasRegionsCompanion.insert(
                id: id,
                name: name,
                description: description,
                iconKey: iconKey,
                accentToken: accentToken,
                sortOrder: sortOrder,
                archivedAtUtc: archivedAtUtc,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AtlasRegionsTable, AtlasRegion>(table),
                  $$AtlasRegionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({atlasErasRefs = false, atlasGoalsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (atlasErasRefs) db.atlasEras,
                    if (atlasGoalsRefs) db.atlasGoals,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (atlasErasRefs)
                        await $_getPrefetchedDataByColumns<
                          AtlasRegion,
                          $AtlasRegionsTable,
                          AtlasEra,
                          $AtlasErasTable
                        >(
                          currentTable: table,
                          referencedTable: $$AtlasRegionsTableReferences
                              ._atlasErasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AtlasRegionsTableReferences(
                                db,
                                table,
                                p0,
                              ).atlasErasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'region_id',
                          typedResults: items,
                        ),
                      if (atlasGoalsRefs)
                        await $_getPrefetchedDataByColumns<
                          AtlasRegion,
                          $AtlasRegionsTable,
                          AtlasGoal,
                          $AtlasGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AtlasRegionsTableReferences
                              ._atlasGoalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AtlasRegionsTableReferences(
                                db,
                                table,
                                p0,
                              ).atlasGoalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'region_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AtlasRegionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AtlasRegionsTable,
      AtlasRegion,
      $$AtlasRegionsTableFilterComposer,
      $$AtlasRegionsTableOrderingComposer,
      $$AtlasRegionsTableAnnotationComposer,
      $$AtlasRegionsTableCreateCompanionBuilder,
      $$AtlasRegionsTableUpdateCompanionBuilder,
      (AtlasRegion, $$AtlasRegionsTableReferences),
      AtlasRegion,
      PrefetchHooks Function({bool atlasErasRefs, bool atlasGoalsRefs})
    >;
typedef $$AtlasErasTableCreateCompanionBuilder = AtlasErasCompanion Function({
  required String id,
  required String title,
  Value<String> subtitle,
  required String startDate,
  Value<String?> endDate,
  Value<String?> regionId,
  Value<String> notesMd,
  Value<String> source,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$AtlasErasTableUpdateCompanionBuilder = AtlasErasCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> subtitle,
  Value<String> startDate,
  Value<String?> endDate,
  Value<String?> regionId,
  Value<String> notesMd,
  Value<String> source,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$AtlasErasTableReferences
    extends BaseReferences<_$AppDatabase, $AtlasErasTable, AtlasEra> {
  $$AtlasErasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AtlasRegionsTable _regionIdTable(_$AppDatabase db) =>
      db.atlasRegions.createAlias('atlas_eras__region_id__atlas_regions__id');

  $$AtlasRegionsTableProcessedTableManager? get regionId {
    final $_column = $_itemColumn<String>('region_id');
    if ($_column == null) return null;
    final manager = $$AtlasRegionsTableTableManager(
      $_db,
      $_db.atlasRegions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_regionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AtlasErasTableFilterComposer
    extends Composer<_$AppDatabase, $AtlasErasTable> {
  $$AtlasErasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$AtlasRegionsTableFilterComposer get regionId {
    final $$AtlasRegionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableFilterComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasErasTableOrderingComposer
    extends Composer<_$AppDatabase, $AtlasErasTable> {
  $$AtlasErasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$AtlasRegionsTableOrderingComposer get regionId {
    final $$AtlasRegionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableOrderingComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasErasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AtlasErasTable> {
  $$AtlasErasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get notesMd =>
      $composableBuilder(column: $table.notesMd, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$AtlasRegionsTableAnnotationComposer get regionId {
    final $$AtlasRegionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasErasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AtlasErasTable,
          AtlasEra,
          $$AtlasErasTableFilterComposer,
          $$AtlasErasTableOrderingComposer,
          $$AtlasErasTableAnnotationComposer,
          $$AtlasErasTableCreateCompanionBuilder,
          $$AtlasErasTableUpdateCompanionBuilder,
          (AtlasEra, $$AtlasErasTableReferences),
          AtlasEra,
          PrefetchHooks Function({bool regionId})
        > {
  $$AtlasErasTableTableManager(_$AppDatabase db, $AtlasErasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AtlasErasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AtlasErasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AtlasErasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> subtitle = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> regionId = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasErasCompanion(
                id: id,
                title: title,
                subtitle: subtitle,
                startDate: startDate,
                endDate: endDate,
                regionId: regionId,
                notesMd: notesMd,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> subtitle = const Value.absent(),
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                Value<String?> regionId = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasErasCompanion.insert(
                id: id,
                title: title,
                subtitle: subtitle,
                startDate: startDate,
                endDate: endDate,
                regionId: regionId,
                notesMd: notesMd,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AtlasErasTable, AtlasEra>(table),
                  $$AtlasErasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({regionId = false}) {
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
                    if (regionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.regionId,
                        referencedTable: $$AtlasErasTableReferences
                            ._regionIdTable(db),
                        referencedColumn: $$AtlasErasTableReferences
                            ._regionIdTable(db)
                            .id,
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

typedef $$AtlasErasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AtlasErasTable,
      AtlasEra,
      $$AtlasErasTableFilterComposer,
      $$AtlasErasTableOrderingComposer,
      $$AtlasErasTableAnnotationComposer,
      $$AtlasErasTableCreateCompanionBuilder,
      $$AtlasErasTableUpdateCompanionBuilder,
      (AtlasEra, $$AtlasErasTableReferences),
      AtlasEra,
      PrefetchHooks Function({bool regionId})
    >;
typedef $$AtlasGoalsTableCreateCompanionBuilder = AtlasGoalsCompanion Function({
  required String id,
  required String regionId,
  required String title,
  Value<String> descriptionMd,
  Value<String> status,
  Value<String?> targetDate,
  Value<int?> achievedAtUtc,
  Value<String> progressMode,
  Value<double> manualProgressPct,
  Value<String?> metricRuleJson,
  Value<bool> isPrivate,
  Value<String> source,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$AtlasGoalsTableUpdateCompanionBuilder = AtlasGoalsCompanion Function({
  Value<String> id,
  Value<String> regionId,
  Value<String> title,
  Value<String> descriptionMd,
  Value<String> status,
  Value<String?> targetDate,
  Value<int?> achievedAtUtc,
  Value<String> progressMode,
  Value<double> manualProgressPct,
  Value<String?> metricRuleJson,
  Value<bool> isPrivate,
  Value<String> source,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$AtlasGoalsTableReferences
    extends BaseReferences<_$AppDatabase, $AtlasGoalsTable, AtlasGoal> {
  $$AtlasGoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AtlasRegionsTable _regionIdTable(_$AppDatabase db) =>
      db.atlasRegions.createAlias('atlas_goals__region_id__atlas_regions__id');

  $$AtlasRegionsTableProcessedTableManager get regionId {
    final $_column = $_itemColumn<String>('region_id')!;

    final manager = $$AtlasRegionsTableTableManager(
      $_db,
      $_db.atlasRegions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_regionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AtlasMilestonesTable, List<AtlasMilestone>>
  _atlasMilestonesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.atlasMilestones,
    aliasName: 'atlas_goals__id__atlas_milestones__goal_id',
  );

  $$AtlasMilestonesTableProcessedTableManager get atlasMilestonesRefs {
    final manager = $$AtlasMilestonesTableTableManager(
      $_db,
      $_db.atlasMilestones,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _atlasMilestonesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AtlasGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $AtlasGoalsTable> {
  $$AtlasGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionMd => $composableBuilder(
    column: $table.descriptionMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get achievedAtUtc => $composableBuilder(
    column: $table.achievedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressMode => $composableBuilder(
    column: $table.progressMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get manualProgressPct => $composableBuilder(
    column: $table.manualProgressPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricRuleJson => $composableBuilder(
    column: $table.metricRuleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$AtlasRegionsTableFilterComposer get regionId {
    final $$AtlasRegionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableFilterComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> atlasMilestonesRefs(
    Expression<bool> Function($$AtlasMilestonesTableFilterComposer f) f,
  ) {
    final $$AtlasMilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasMilestones,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasMilestonesTableFilterComposer(
            $db: $db,
            $table: $db.atlasMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AtlasGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $AtlasGoalsTable> {
  $$AtlasGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionMd => $composableBuilder(
    column: $table.descriptionMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get achievedAtUtc => $composableBuilder(
    column: $table.achievedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressMode => $composableBuilder(
    column: $table.progressMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get manualProgressPct => $composableBuilder(
    column: $table.manualProgressPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricRuleJson => $composableBuilder(
    column: $table.metricRuleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$AtlasRegionsTableOrderingComposer get regionId {
    final $$AtlasRegionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableOrderingComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AtlasGoalsTable> {
  $$AtlasGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get descriptionMd => $composableBuilder(
    column: $table.descriptionMd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get achievedAtUtc => $composableBuilder(
    column: $table.achievedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get progressMode => $composableBuilder(
    column: $table.progressMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get manualProgressPct => $composableBuilder(
    column: $table.manualProgressPct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricRuleJson => $composableBuilder(
    column: $table.metricRuleJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$AtlasRegionsTableAnnotationComposer get regionId {
    final $$AtlasRegionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.regionId,
      referencedTable: $db.atlasRegions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasRegionsTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasRegions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> atlasMilestonesRefs<T extends Object>(
    Expression<T> Function($$AtlasMilestonesTableAnnotationComposer a) f,
  ) {
    final $$AtlasMilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atlasMilestones,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasMilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasMilestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AtlasGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AtlasGoalsTable,
          AtlasGoal,
          $$AtlasGoalsTableFilterComposer,
          $$AtlasGoalsTableOrderingComposer,
          $$AtlasGoalsTableAnnotationComposer,
          $$AtlasGoalsTableCreateCompanionBuilder,
          $$AtlasGoalsTableUpdateCompanionBuilder,
          (AtlasGoal, $$AtlasGoalsTableReferences),
          AtlasGoal,
          PrefetchHooks Function({bool regionId, bool atlasMilestonesRefs})
        > {
  $$AtlasGoalsTableTableManager(_$AppDatabase db, $AtlasGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AtlasGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AtlasGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AtlasGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> regionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> descriptionMd = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> achievedAtUtc = const Value.absent(),
                Value<String> progressMode = const Value.absent(),
                Value<double> manualProgressPct = const Value.absent(),
                Value<String?> metricRuleJson = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasGoalsCompanion(
                id: id,
                regionId: regionId,
                title: title,
                descriptionMd: descriptionMd,
                status: status,
                targetDate: targetDate,
                achievedAtUtc: achievedAtUtc,
                progressMode: progressMode,
                manualProgressPct: manualProgressPct,
                metricRuleJson: metricRuleJson,
                isPrivate: isPrivate,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String regionId,
                required String title,
                Value<String> descriptionMd = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> achievedAtUtc = const Value.absent(),
                Value<String> progressMode = const Value.absent(),
                Value<double> manualProgressPct = const Value.absent(),
                Value<String?> metricRuleJson = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasGoalsCompanion.insert(
                id: id,
                regionId: regionId,
                title: title,
                descriptionMd: descriptionMd,
                status: status,
                targetDate: targetDate,
                achievedAtUtc: achievedAtUtc,
                progressMode: progressMode,
                manualProgressPct: manualProgressPct,
                metricRuleJson: metricRuleJson,
                isPrivate: isPrivate,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AtlasGoalsTable, AtlasGoal>(table),
                  $$AtlasGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({regionId = false, atlasMilestonesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (atlasMilestonesRefs) db.atlasMilestones,
                  ],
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
                        if (regionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.regionId,
                            referencedTable: $$AtlasGoalsTableReferences
                                ._regionIdTable(db),
                            referencedColumn: $$AtlasGoalsTableReferences
                                ._regionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (atlasMilestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          AtlasGoal,
                          $AtlasGoalsTable,
                          AtlasMilestone,
                          $AtlasMilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AtlasGoalsTableReferences
                              ._atlasMilestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AtlasGoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).atlasMilestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AtlasGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AtlasGoalsTable,
      AtlasGoal,
      $$AtlasGoalsTableFilterComposer,
      $$AtlasGoalsTableOrderingComposer,
      $$AtlasGoalsTableAnnotationComposer,
      $$AtlasGoalsTableCreateCompanionBuilder,
      $$AtlasGoalsTableUpdateCompanionBuilder,
      (AtlasGoal, $$AtlasGoalsTableReferences),
      AtlasGoal,
      PrefetchHooks Function({bool regionId, bool atlasMilestonesRefs})
    >;
typedef $$AtlasMilestonesTableCreateCompanionBuilder =
    AtlasMilestonesCompanion Function({
      required String id,
      required String goalId,
      required String title,
      Value<String> description,
      Value<String?> targetDate,
      Value<int?> completedAtUtc,
      Value<int> sortOrder,
      Value<String> source,
      required String updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$AtlasMilestonesTableUpdateCompanionBuilder =
    AtlasMilestonesCompanion Function({
      Value<String> id,
      Value<String> goalId,
      Value<String> title,
      Value<String> description,
      Value<String?> targetDate,
      Value<int?> completedAtUtc,
      Value<int> sortOrder,
      Value<String> source,
      Value<String> updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$AtlasMilestonesTableReferences
    extends
        BaseReferences<_$AppDatabase, $AtlasMilestonesTable, AtlasMilestone> {
  $$AtlasMilestonesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AtlasGoalsTable _goalIdTable(_$AppDatabase db) =>
      db.atlasGoals.createAlias('atlas_milestones__goal_id__atlas_goals__id');

  $$AtlasGoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$AtlasGoalsTableTableManager(
      $_db,
      $_db.atlasGoals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AtlasMilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $AtlasMilestonesTable> {
  $$AtlasMilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$AtlasGoalsTableFilterComposer get goalId {
    final $$AtlasGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.atlasGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasGoalsTableFilterComposer(
            $db: $db,
            $table: $db.atlasGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasMilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $AtlasMilestonesTable> {
  $$AtlasMilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$AtlasGoalsTableOrderingComposer get goalId {
    final $$AtlasGoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.atlasGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasGoalsTableOrderingComposer(
            $db: $db,
            $table: $db.atlasGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasMilestonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AtlasMilestonesTable> {
  $$AtlasMilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$AtlasGoalsTableAnnotationComposer get goalId {
    final $$AtlasGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.atlasGoals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AtlasGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.atlasGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtlasMilestonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AtlasMilestonesTable,
          AtlasMilestone,
          $$AtlasMilestonesTableFilterComposer,
          $$AtlasMilestonesTableOrderingComposer,
          $$AtlasMilestonesTableAnnotationComposer,
          $$AtlasMilestonesTableCreateCompanionBuilder,
          $$AtlasMilestonesTableUpdateCompanionBuilder,
          (AtlasMilestone, $$AtlasMilestonesTableReferences),
          AtlasMilestone,
          PrefetchHooks Function({bool goalId})
        > {
  $$AtlasMilestonesTableTableManager(
    _$AppDatabase db,
    $AtlasMilestonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AtlasMilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AtlasMilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AtlasMilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> completedAtUtc = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasMilestonesCompanion(
                id: id,
                goalId: goalId,
                title: title,
                description: description,
                targetDate: targetDate,
                completedAtUtc: completedAtUtc,
                sortOrder: sortOrder,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String goalId,
                required String title,
                Value<String> description = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int?> completedAtUtc = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtlasMilestonesCompanion.insert(
                id: id,
                goalId: goalId,
                title: title,
                description: description,
                targetDate: targetDate,
                completedAtUtc: completedAtUtc,
                sortOrder: sortOrder,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AtlasMilestonesTable, AtlasMilestone>(table),
                  $$AtlasMilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$AtlasMilestonesTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$AtlasMilestonesTableReferences
                            ._goalIdTable(db)
                            .id,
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

typedef $$AtlasMilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AtlasMilestonesTable,
      AtlasMilestone,
      $$AtlasMilestonesTableFilterComposer,
      $$AtlasMilestonesTableOrderingComposer,
      $$AtlasMilestonesTableAnnotationComposer,
      $$AtlasMilestonesTableCreateCompanionBuilder,
      $$AtlasMilestonesTableUpdateCompanionBuilder,
      (AtlasMilestone, $$AtlasMilestonesTableReferences),
      AtlasMilestone,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$JournalDaysTableCreateCompanionBuilder =
    JournalDaysCompanion Function({
      required String logicalDate,
      Value<String> bodyMd,
      Value<bool> isPrivate,
      Value<String?> encryptedPayload,
      Value<int> wordCount,
      Value<String> source,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$JournalDaysTableUpdateCompanionBuilder =
    JournalDaysCompanion Function({
      Value<String> logicalDate,
      Value<String> bodyMd,
      Value<bool> isPrivate,
      Value<String?> encryptedPayload,
      Value<int> wordCount,
      Value<String> source,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$JournalDaysTableReferences
    extends BaseReferences<_$AppDatabase, $JournalDaysTable, JournalDay> {
  $$JournalDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JournalConflictsTable, List<JournalConflict>>
  _journalConflictsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalConflicts,
    aliasName: 'journal_days__logical_date__journal_conflicts__logical_date',
  );

  $$JournalConflictsTableProcessedTableManager get journalConflictsRefs {
    final manager =
        $$JournalConflictsTableTableManager($_db, $_db.journalConflicts).filter(
          (f) => f.logicalDate.logicalDate.sqlEquals(
            $_itemColumn<String>('logical_date')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _journalConflictsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JournalDaysTableFilterComposer
    extends Composer<_$AppDatabase, $JournalDaysTable> {
  $$JournalDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyMd => $composableBuilder(
    column: $table.bodyMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> journalConflictsRefs(
    Expression<bool> Function($$JournalConflictsTableFilterComposer f) f,
  ) {
    final $$JournalConflictsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logicalDate,
      referencedTable: $db.journalConflicts,
      getReferencedColumn: (t) => t.logicalDate,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalConflictsTableFilterComposer(
            $db: $db,
            $table: $db.journalConflicts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JournalDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalDaysTable> {
  $$JournalDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyMd => $composableBuilder(
    column: $table.bodyMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalDaysTable> {
  $$JournalDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodyMd =>
      $composableBuilder(column: $table.bodyMd, builder: (column) => column);

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  Expression<T> journalConflictsRefs<T extends Object>(
    Expression<T> Function($$JournalConflictsTableAnnotationComposer a) f,
  ) {
    final $$JournalConflictsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logicalDate,
      referencedTable: $db.journalConflicts,
      getReferencedColumn: (t) => t.logicalDate,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalConflictsTableAnnotationComposer(
            $db: $db,
            $table: $db.journalConflicts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JournalDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalDaysTable,
          JournalDay,
          $$JournalDaysTableFilterComposer,
          $$JournalDaysTableOrderingComposer,
          $$JournalDaysTableAnnotationComposer,
          $$JournalDaysTableCreateCompanionBuilder,
          $$JournalDaysTableUpdateCompanionBuilder,
          (JournalDay, $$JournalDaysTableReferences),
          JournalDay,
          PrefetchHooks Function({bool journalConflictsRefs})
        > {
  $$JournalDaysTableTableManager(_$AppDatabase db, $JournalDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> logicalDate = const Value.absent(),
                Value<String> bodyMd = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String?> encryptedPayload = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalDaysCompanion(
                logicalDate: logicalDate,
                bodyMd: bodyMd,
                isPrivate: isPrivate,
                encryptedPayload: encryptedPayload,
                wordCount: wordCount,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String logicalDate,
                Value<String> bodyMd = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String?> encryptedPayload = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<String> source = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalDaysCompanion.insert(
                logicalDate: logicalDate,
                bodyMd: bodyMd,
                isPrivate: isPrivate,
                encryptedPayload: encryptedPayload,
                wordCount: wordCount,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalDaysTable, JournalDay>(table),
                  $$JournalDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journalConflictsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (journalConflictsRefs) db.journalConflicts,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (journalConflictsRefs)
                    await $_getPrefetchedDataByColumns<
                      JournalDay,
                      $JournalDaysTable,
                      JournalConflict,
                      $JournalConflictsTable
                    >(
                      currentTable: table,
                      referencedTable: $$JournalDaysTableReferences
                          ._journalConflictsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$JournalDaysTableReferences(
                            db,
                            table,
                            p0,
                          ).journalConflictsRefs,
                      currentColumn: 'logical_date',
                      referencedColumn: 'logical_date',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$JournalDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalDaysTable,
      JournalDay,
      $$JournalDaysTableFilterComposer,
      $$JournalDaysTableOrderingComposer,
      $$JournalDaysTableAnnotationComposer,
      $$JournalDaysTableCreateCompanionBuilder,
      $$JournalDaysTableUpdateCompanionBuilder,
      (JournalDay, $$JournalDaysTableReferences),
      JournalDay,
      PrefetchHooks Function({bool journalConflictsRefs})
    >;
typedef $$JournalConflictsTableCreateCompanionBuilder =
    JournalConflictsCompanion Function({
      required String id,
      required String logicalDate,
      required String conflictingBodyMd,
      required String sourceDevice,
      required String sourceHlc,
      Value<int?> resolvedAtUtc,
      Value<int> rowid,
    });
typedef $$JournalConflictsTableUpdateCompanionBuilder =
    JournalConflictsCompanion Function({
      Value<String> id,
      Value<String> logicalDate,
      Value<String> conflictingBodyMd,
      Value<String> sourceDevice,
      Value<String> sourceHlc,
      Value<int?> resolvedAtUtc,
      Value<int> rowid,
    });

final class $$JournalConflictsTableReferences
    extends
        BaseReferences<_$AppDatabase, $JournalConflictsTable, JournalConflict> {
  $$JournalConflictsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $JournalDaysTable _logicalDateTable(_$AppDatabase db) =>
      db.journalDays.createAlias(
        'journal_conflicts__logical_date__journal_days__logical_date',
      );

  $$JournalDaysTableProcessedTableManager get logicalDate {
    final $_column = $_itemColumn<String>('logical_date')!;

    final manager = $$JournalDaysTableTableManager(
      $_db,
      $_db.journalDays,
    ).filter((f) => f.logicalDate.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_logicalDateTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JournalConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $JournalConflictsTable> {
  $$JournalConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conflictingBodyMd => $composableBuilder(
    column: $table.conflictingBodyMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDevice => $composableBuilder(
    column: $table.sourceDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceHlc => $composableBuilder(
    column: $table.sourceHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$JournalDaysTableFilterComposer get logicalDate {
    final $$JournalDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logicalDate,
      referencedTable: $db.journalDays,
      getReferencedColumn: (t) => t.logicalDate,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalDaysTableFilterComposer(
            $db: $db,
            $table: $db.journalDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalConflictsTable> {
  $$JournalConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conflictingBodyMd => $composableBuilder(
    column: $table.conflictingBodyMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDevice => $composableBuilder(
    column: $table.sourceDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceHlc => $composableBuilder(
    column: $table.sourceHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$JournalDaysTableOrderingComposer get logicalDate {
    final $$JournalDaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logicalDate,
      referencedTable: $db.journalDays,
      getReferencedColumn: (t) => t.logicalDate,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalDaysTableOrderingComposer(
            $db: $db,
            $table: $db.journalDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalConflictsTable> {
  $$JournalConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conflictingBodyMd => $composableBuilder(
    column: $table.conflictingBodyMd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceDevice => $composableBuilder(
    column: $table.sourceDevice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceHlc =>
      $composableBuilder(column: $table.sourceHlc, builder: (column) => column);

  GeneratedColumn<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => column,
  );

  $$JournalDaysTableAnnotationComposer get logicalDate {
    final $$JournalDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logicalDate,
      referencedTable: $db.journalDays,
      getReferencedColumn: (t) => t.logicalDate,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.journalDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalConflictsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalConflictsTable,
          JournalConflict,
          $$JournalConflictsTableFilterComposer,
          $$JournalConflictsTableOrderingComposer,
          $$JournalConflictsTableAnnotationComposer,
          $$JournalConflictsTableCreateCompanionBuilder,
          $$JournalConflictsTableUpdateCompanionBuilder,
          (JournalConflict, $$JournalConflictsTableReferences),
          JournalConflict,
          PrefetchHooks Function({bool logicalDate})
        > {
  $$JournalConflictsTableTableManager(
    _$AppDatabase db,
    $JournalConflictsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<String> conflictingBodyMd = const Value.absent(),
                Value<String> sourceDevice = const Value.absent(),
                Value<String> sourceHlc = const Value.absent(),
                Value<int?> resolvedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalConflictsCompanion(
                id: id,
                logicalDate: logicalDate,
                conflictingBodyMd: conflictingBodyMd,
                sourceDevice: sourceDevice,
                sourceHlc: sourceHlc,
                resolvedAtUtc: resolvedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String logicalDate,
                required String conflictingBodyMd,
                required String sourceDevice,
                required String sourceHlc,
                Value<int?> resolvedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalConflictsCompanion.insert(
                id: id,
                logicalDate: logicalDate,
                conflictingBodyMd: conflictingBodyMd,
                sourceDevice: sourceDevice,
                sourceHlc: sourceHlc,
                resolvedAtUtc: resolvedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalConflictsTable, JournalConflict>(table),
                  $$JournalConflictsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({logicalDate = false}) {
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
                    if (logicalDate) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.logicalDate,
                        referencedTable: $$JournalConflictsTableReferences
                            ._logicalDateTable(db),
                        referencedColumn: $$JournalConflictsTableReferences
                            ._logicalDateTable(db)
                            .logicalDate,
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

typedef $$JournalConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalConflictsTable,
      JournalConflict,
      $$JournalConflictsTableFilterComposer,
      $$JournalConflictsTableOrderingComposer,
      $$JournalConflictsTableAnnotationComposer,
      $$JournalConflictsTableCreateCompanionBuilder,
      $$JournalConflictsTableUpdateCompanionBuilder,
      (JournalConflict, $$JournalConflictsTableReferences),
      JournalConflict,
      PrefetchHooks Function({bool logicalDate})
    >;
typedef $$LogSchemasTableCreateCompanionBuilder = LogSchemasCompanion Function({
  required String id,
  required String slug,
  required String name,
  Value<String> iconKey,
  Value<String> nodeKind,
  Value<int> currentVersion,
  Value<bool> pinnedQuickAdd,
  Value<int> quickAddOrder,
  Value<bool> prefillLastValues,
  Value<int?> archivedAtUtc,
  Value<String> source,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$LogSchemasTableUpdateCompanionBuilder = LogSchemasCompanion Function({
  Value<String> id,
  Value<String> slug,
  Value<String> name,
  Value<String> iconKey,
  Value<String> nodeKind,
  Value<int> currentVersion,
  Value<bool> pinnedQuickAdd,
  Value<int> quickAddOrder,
  Value<bool> prefillLastValues,
  Value<int?> archivedAtUtc,
  Value<String> source,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$LogSchemasTableReferences
    extends BaseReferences<_$AppDatabase, $LogSchemasTable, LogSchema> {
  $$LogSchemasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LogSchemaVersionsTable, List<LogSchemaVersion>>
  _logSchemaVersionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.logSchemaVersions,
        aliasName: 'log_schemas__id__log_schema_versions__schema_id',
      );

  $$LogSchemaVersionsTableProcessedTableManager get logSchemaVersionsRefs {
    final manager = $$LogSchemaVersionsTableTableManager(
      $_db,
      $_db.logSchemaVersions,
    ).filter((f) => f.schemaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _logSchemaVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LogNodesTable, List<LogNode>> _logNodesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.logNodes,
    aliasName: 'log_schemas__id__log_nodes__schema_id',
  );

  $$LogNodesTableProcessedTableManager get logNodesRefs {
    final manager = $$LogNodesTableTableManager(
      $_db,
      $_db.logNodes,
    ).filter((f) => f.schemaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_logNodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LogSchemasTableFilterComposer
    extends Composer<_$AppDatabase, $LogSchemasTable> {
  $$LogSchemasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeKind => $composableBuilder(
    column: $table.nodeKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinnedQuickAdd => $composableBuilder(
    column: $table.pinnedQuickAdd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quickAddOrder => $composableBuilder(
    column: $table.quickAddOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get prefillLastValues => $composableBuilder(
    column: $table.prefillLastValues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> logSchemaVersionsRefs(
    Expression<bool> Function($$LogSchemaVersionsTableFilterComposer f) f,
  ) {
    final $$LogSchemaVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logSchemaVersions,
      getReferencedColumn: (t) => t.schemaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemaVersionsTableFilterComposer(
            $db: $db,
            $table: $db.logSchemaVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> logNodesRefs(
    Expression<bool> Function($$LogNodesTableFilterComposer f) f,
  ) {
    final $$LogNodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logNodes,
      getReferencedColumn: (t) => t.schemaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogNodesTableFilterComposer(
            $db: $db,
            $table: $db.logNodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LogSchemasTableOrderingComposer
    extends Composer<_$AppDatabase, $LogSchemasTable> {
  $$LogSchemasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeKind => $composableBuilder(
    column: $table.nodeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinnedQuickAdd => $composableBuilder(
    column: $table.pinnedQuickAdd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quickAddOrder => $composableBuilder(
    column: $table.quickAddOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get prefillLastValues => $composableBuilder(
    column: $table.prefillLastValues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LogSchemasTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogSchemasTable> {
  $$LogSchemasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get nodeKind =>
      $composableBuilder(column: $table.nodeKind, builder: (column) => column);

  GeneratedColumn<int> get currentVersion => $composableBuilder(
    column: $table.currentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pinnedQuickAdd => $composableBuilder(
    column: $table.pinnedQuickAdd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quickAddOrder => $composableBuilder(
    column: $table.quickAddOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get prefillLastValues => $composableBuilder(
    column: $table.prefillLastValues,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  Expression<T> logSchemaVersionsRefs<T extends Object>(
    Expression<T> Function($$LogSchemaVersionsTableAnnotationComposer a) f,
  ) {
    final $$LogSchemaVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.logSchemaVersions,
          getReferencedColumn: (t) => t.schemaId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LogSchemaVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.logSchemaVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> logNodesRefs<T extends Object>(
    Expression<T> Function($$LogNodesTableAnnotationComposer a) f,
  ) {
    final $$LogNodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logNodes,
      getReferencedColumn: (t) => t.schemaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogNodesTableAnnotationComposer(
            $db: $db,
            $table: $db.logNodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LogSchemasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogSchemasTable,
          LogSchema,
          $$LogSchemasTableFilterComposer,
          $$LogSchemasTableOrderingComposer,
          $$LogSchemasTableAnnotationComposer,
          $$LogSchemasTableCreateCompanionBuilder,
          $$LogSchemasTableUpdateCompanionBuilder,
          (LogSchema, $$LogSchemasTableReferences),
          LogSchema,
          PrefetchHooks Function({
            bool logSchemaVersionsRefs,
            bool logNodesRefs,
          })
        > {
  $$LogSchemasTableTableManager(_$AppDatabase db, $LogSchemasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogSchemasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogSchemasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogSchemasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> nodeKind = const Value.absent(),
                Value<int> currentVersion = const Value.absent(),
                Value<bool> pinnedQuickAdd = const Value.absent(),
                Value<int> quickAddOrder = const Value.absent(),
                Value<bool> prefillLastValues = const Value.absent(),
                Value<int?> archivedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogSchemasCompanion(
                id: id,
                slug: slug,
                name: name,
                iconKey: iconKey,
                nodeKind: nodeKind,
                currentVersion: currentVersion,
                pinnedQuickAdd: pinnedQuickAdd,
                quickAddOrder: quickAddOrder,
                prefillLastValues: prefillLastValues,
                archivedAtUtc: archivedAtUtc,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String name,
                Value<String> iconKey = const Value.absent(),
                Value<String> nodeKind = const Value.absent(),
                Value<int> currentVersion = const Value.absent(),
                Value<bool> pinnedQuickAdd = const Value.absent(),
                Value<int> quickAddOrder = const Value.absent(),
                Value<bool> prefillLastValues = const Value.absent(),
                Value<int?> archivedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogSchemasCompanion.insert(
                id: id,
                slug: slug,
                name: name,
                iconKey: iconKey,
                nodeKind: nodeKind,
                currentVersion: currentVersion,
                pinnedQuickAdd: pinnedQuickAdd,
                quickAddOrder: quickAddOrder,
                prefillLastValues: prefillLastValues,
                archivedAtUtc: archivedAtUtc,
                source: source,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogSchemasTable, LogSchema>(table),
                  $$LogSchemasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({logSchemaVersionsRefs = false, logNodesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (logSchemaVersionsRefs) db.logSchemaVersions,
                    if (logNodesRefs) db.logNodes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (logSchemaVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          LogSchema,
                          $LogSchemasTable,
                          LogSchemaVersion,
                          $LogSchemaVersionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LogSchemasTableReferences
                              ._logSchemaVersionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LogSchemasTableReferences(
                                db,
                                table,
                                p0,
                              ).logSchemaVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'schema_id',
                          typedResults: items,
                        ),
                      if (logNodesRefs)
                        await $_getPrefetchedDataByColumns<
                          LogSchema,
                          $LogSchemasTable,
                          LogNode,
                          $LogNodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LogSchemasTableReferences
                              ._logNodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LogSchemasTableReferences(
                                db,
                                table,
                                p0,
                              ).logNodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'schema_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LogSchemasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogSchemasTable,
      LogSchema,
      $$LogSchemasTableFilterComposer,
      $$LogSchemasTableOrderingComposer,
      $$LogSchemasTableAnnotationComposer,
      $$LogSchemasTableCreateCompanionBuilder,
      $$LogSchemasTableUpdateCompanionBuilder,
      (LogSchema, $$LogSchemasTableReferences),
      LogSchema,
      PrefetchHooks Function({bool logSchemaVersionsRefs, bool logNodesRefs})
    >;
typedef $$LogSchemaVersionsTableCreateCompanionBuilder =
    LogSchemaVersionsCompanion Function({
      required String schemaId,
      required int version,
      required String definitionJson,
      required int createdAtUtc,
      required String updatedHlc,
      Value<int> rowid,
    });
typedef $$LogSchemaVersionsTableUpdateCompanionBuilder =
    LogSchemaVersionsCompanion Function({
      Value<String> schemaId,
      Value<int> version,
      Value<String> definitionJson,
      Value<int> createdAtUtc,
      Value<String> updatedHlc,
      Value<int> rowid,
    });

final class $$LogSchemaVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LogSchemaVersionsTable,
          LogSchemaVersion
        > {
  $$LogSchemaVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LogSchemasTable _schemaIdTable(_$AppDatabase db) => db.logSchemas
      .createAlias('log_schema_versions__schema_id__log_schemas__id');

  $$LogSchemasTableProcessedTableManager get schemaId {
    final $_column = $_itemColumn<String>('schema_id')!;

    final manager = $$LogSchemasTableTableManager(
      $_db,
      $_db.logSchemas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_schemaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogSchemaVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $LogSchemaVersionsTable> {
  $$LogSchemaVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  $$LogSchemasTableFilterComposer get schemaId {
    final $$LogSchemasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableFilterComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSchemaVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LogSchemaVersionsTable> {
  $$LogSchemaVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  $$LogSchemasTableOrderingComposer get schemaId {
    final $$LogSchemasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableOrderingComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSchemaVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogSchemaVersionsTable> {
  $$LogSchemaVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get definitionJson => $composableBuilder(
    column: $table.definitionJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  $$LogSchemasTableAnnotationComposer get schemaId {
    final $$LogSchemasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableAnnotationComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSchemaVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogSchemaVersionsTable,
          LogSchemaVersion,
          $$LogSchemaVersionsTableFilterComposer,
          $$LogSchemaVersionsTableOrderingComposer,
          $$LogSchemaVersionsTableAnnotationComposer,
          $$LogSchemaVersionsTableCreateCompanionBuilder,
          $$LogSchemaVersionsTableUpdateCompanionBuilder,
          (LogSchemaVersion, $$LogSchemaVersionsTableReferences),
          LogSchemaVersion,
          PrefetchHooks Function({bool schemaId})
        > {
  $$LogSchemaVersionsTableTableManager(
    _$AppDatabase db,
    $LogSchemaVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogSchemaVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogSchemaVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogSchemaVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> schemaId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> definitionJson = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogSchemaVersionsCompanion(
                schemaId: schemaId,
                version: version,
                definitionJson: definitionJson,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String schemaId,
                required int version,
                required String definitionJson,
                required int createdAtUtc,
                required String updatedHlc,
                Value<int> rowid = const Value.absent(),
              }) => LogSchemaVersionsCompanion.insert(
                schemaId: schemaId,
                version: version,
                definitionJson: definitionJson,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogSchemaVersionsTable, LogSchemaVersion>(table),
                  $$LogSchemaVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({schemaId = false}) {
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
                    if (schemaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.schemaId,
                        referencedTable: $$LogSchemaVersionsTableReferences
                            ._schemaIdTable(db),
                        referencedColumn: $$LogSchemaVersionsTableReferences
                            ._schemaIdTable(db)
                            .id,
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

typedef $$LogSchemaVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogSchemaVersionsTable,
      LogSchemaVersion,
      $$LogSchemaVersionsTableFilterComposer,
      $$LogSchemaVersionsTableOrderingComposer,
      $$LogSchemaVersionsTableAnnotationComposer,
      $$LogSchemaVersionsTableCreateCompanionBuilder,
      $$LogSchemaVersionsTableUpdateCompanionBuilder,
      (LogSchemaVersion, $$LogSchemaVersionsTableReferences),
      LogSchemaVersion,
      PrefetchHooks Function({bool schemaId})
    >;
typedef $$LogNodesTableCreateCompanionBuilder = LogNodesCompanion Function({
  required String id,
  required String schemaId,
  required int schemaVersion,
  Value<String> nodeKind,
  required String logicalDate,
  required int occurredAtUtc,
  Value<int?> endAtUtc,
  Value<bool> isAllDay,
  Value<int> timezoneOffsetMin,
  Value<String> status,
  Value<String?> title,
  Value<String> payloadJson,
  Value<String> notesMd,
  Value<String?> reminderOffsetsJson,
  Value<bool> isPrivate,
  Value<String?> encryptedPayload,
  Value<String> source,
  required int createdAtUtc,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$LogNodesTableUpdateCompanionBuilder = LogNodesCompanion Function({
  Value<String> id,
  Value<String> schemaId,
  Value<int> schemaVersion,
  Value<String> nodeKind,
  Value<String> logicalDate,
  Value<int> occurredAtUtc,
  Value<int?> endAtUtc,
  Value<bool> isAllDay,
  Value<int> timezoneOffsetMin,
  Value<String> status,
  Value<String?> title,
  Value<String> payloadJson,
  Value<String> notesMd,
  Value<String?> reminderOffsetsJson,
  Value<bool> isPrivate,
  Value<String?> encryptedPayload,
  Value<String> source,
  Value<int> createdAtUtc,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

final class $$LogNodesTableReferences
    extends BaseReferences<_$AppDatabase, $LogNodesTable, LogNode> {
  $$LogNodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LogSchemasTable _schemaIdTable(_$AppDatabase db) =>
      db.logSchemas.createAlias('log_nodes__schema_id__log_schemas__id');

  $$LogSchemasTableProcessedTableManager get schemaId {
    final $_column = $_itemColumn<String>('schema_id')!;

    final manager = $$LogSchemasTableTableManager(
      $_db,
      $_db.logSchemas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_schemaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogNodesTableFilterComposer
    extends Composer<_$AppDatabase, $LogNodesTable> {
  $$LogNodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nodeKind => $composableBuilder(
    column: $table.nodeKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timezoneOffsetMin => $composableBuilder(
    column: $table.timezoneOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderOffsetsJson => $composableBuilder(
    column: $table.reminderOffsetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$LogSchemasTableFilterComposer get schemaId {
    final $$LogSchemasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableFilterComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogNodesTableOrderingComposer
    extends Composer<_$AppDatabase, $LogNodesTable> {
  $$LogNodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nodeKind => $composableBuilder(
    column: $table.nodeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timezoneOffsetMin => $composableBuilder(
    column: $table.timezoneOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderOffsetsJson => $composableBuilder(
    column: $table.reminderOffsetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$LogSchemasTableOrderingComposer get schemaId {
    final $$LogSchemasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableOrderingComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogNodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogNodesTable> {
  $$LogNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nodeKind =>
      $composableBuilder(column: $table.nodeKind, builder: (column) => column);

  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAtUtc =>
      $composableBuilder(column: $table.endAtUtc, builder: (column) => column);

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<int> get timezoneOffsetMin => $composableBuilder(
    column: $table.timezoneOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notesMd =>
      $composableBuilder(column: $table.notesMd, builder: (column) => column);

  GeneratedColumn<String> get reminderOffsetsJson => $composableBuilder(
    column: $table.reminderOffsetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<String> get encryptedPayload => $composableBuilder(
    column: $table.encryptedPayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$LogSchemasTableAnnotationComposer get schemaId {
    final $$LogSchemasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.schemaId,
      referencedTable: $db.logSchemas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSchemasTableAnnotationComposer(
            $db: $db,
            $table: $db.logSchemas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogNodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogNodesTable,
          LogNode,
          $$LogNodesTableFilterComposer,
          $$LogNodesTableOrderingComposer,
          $$LogNodesTableAnnotationComposer,
          $$LogNodesTableCreateCompanionBuilder,
          $$LogNodesTableUpdateCompanionBuilder,
          (LogNode, $$LogNodesTableReferences),
          LogNode,
          PrefetchHooks Function({bool schemaId})
        > {
  $$LogNodesTableTableManager(_$AppDatabase db, $LogNodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> schemaId = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<String> nodeKind = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int?> endAtUtc = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<int> timezoneOffsetMin = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<String?> reminderOffsetsJson = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String?> encryptedPayload = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogNodesCompanion(
                id: id,
                schemaId: schemaId,
                schemaVersion: schemaVersion,
                nodeKind: nodeKind,
                logicalDate: logicalDate,
                occurredAtUtc: occurredAtUtc,
                endAtUtc: endAtUtc,
                isAllDay: isAllDay,
                timezoneOffsetMin: timezoneOffsetMin,
                status: status,
                title: title,
                payloadJson: payloadJson,
                notesMd: notesMd,
                reminderOffsetsJson: reminderOffsetsJson,
                isPrivate: isPrivate,
                encryptedPayload: encryptedPayload,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String schemaId,
                required int schemaVersion,
                Value<String> nodeKind = const Value.absent(),
                required String logicalDate,
                required int occurredAtUtc,
                Value<int?> endAtUtc = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<int> timezoneOffsetMin = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<String?> reminderOffsetsJson = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String?> encryptedPayload = const Value.absent(),
                Value<String> source = const Value.absent(),
                required int createdAtUtc,
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LogNodesCompanion.insert(
                id: id,
                schemaId: schemaId,
                schemaVersion: schemaVersion,
                nodeKind: nodeKind,
                logicalDate: logicalDate,
                occurredAtUtc: occurredAtUtc,
                endAtUtc: endAtUtc,
                isAllDay: isAllDay,
                timezoneOffsetMin: timezoneOffsetMin,
                status: status,
                title: title,
                payloadJson: payloadJson,
                notesMd: notesMd,
                reminderOffsetsJson: reminderOffsetsJson,
                isPrivate: isPrivate,
                encryptedPayload: encryptedPayload,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogNodesTable, LogNode>(table),
                  $$LogNodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({schemaId = false}) {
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
                    if (schemaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.schemaId,
                        referencedTable: $$LogNodesTableReferences
                            ._schemaIdTable(db),
                        referencedColumn: $$LogNodesTableReferences
                            ._schemaIdTable(db)
                            .id,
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

typedef $$LogNodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogNodesTable,
      LogNode,
      $$LogNodesTableFilterComposer,
      $$LogNodesTableOrderingComposer,
      $$LogNodesTableAnnotationComposer,
      $$LogNodesTableCreateCompanionBuilder,
      $$LogNodesTableUpdateCompanionBuilder,
      (LogNode, $$LogNodesTableReferences),
      LogNode,
      PrefetchHooks Function({bool schemaId})
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String title,
  Value<String> notesMd,
  Value<String> status,
  Value<String> taskKind,
  Value<String?> scheduledDate,
  Value<String?> originalScheduledDate,
  Value<String?> dueDate,
  Value<int?> dueTimeUtc,
  Value<int> priority,
  Value<String> checklistJson,
  Value<String?> recurrenceRrule,
  Value<int?> maintenanceIntervalDays,
  Value<int?> maintenanceLeadDays,
  Value<String?> lastCompletedDate,
  Value<bool> autoRollover,
  Value<int?> reminderAtUtc,
  Value<int?> completedAtUtc,
  Value<bool> isPrivate,
  Value<String> source,
  required int createdAtUtc,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> notesMd,
  Value<String> status,
  Value<String> taskKind,
  Value<String?> scheduledDate,
  Value<String?> originalScheduledDate,
  Value<String?> dueDate,
  Value<int?> dueTimeUtc,
  Value<int> priority,
  Value<String> checklistJson,
  Value<String?> recurrenceRrule,
  Value<int?> maintenanceIntervalDays,
  Value<int?> maintenanceLeadDays,
  Value<String?> lastCompletedDate,
  Value<bool> autoRollover,
  Value<int?> reminderAtUtc,
  Value<int?> completedAtUtc,
  Value<bool> isPrivate,
  Value<String> source,
  Value<int> createdAtUtc,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskKind => $composableBuilder(
    column: $table.taskKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalScheduledDate => $composableBuilder(
    column: $table.originalScheduledDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueTimeUtc => $composableBuilder(
    column: $table.dueTimeUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceRrule => $composableBuilder(
    column: $table.recurrenceRrule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maintenanceIntervalDays => $composableBuilder(
    column: $table.maintenanceIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maintenanceLeadDays => $composableBuilder(
    column: $table.maintenanceLeadDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoRollover => $composableBuilder(
    column: $table.autoRollover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderAtUtc => $composableBuilder(
    column: $table.reminderAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesMd => $composableBuilder(
    column: $table.notesMd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskKind => $composableBuilder(
    column: $table.taskKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalScheduledDate => $composableBuilder(
    column: $table.originalScheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueTimeUtc => $composableBuilder(
    column: $table.dueTimeUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceRrule => $composableBuilder(
    column: $table.recurrenceRrule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maintenanceIntervalDays => $composableBuilder(
    column: $table.maintenanceIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maintenanceLeadDays => $composableBuilder(
    column: $table.maintenanceLeadDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoRollover => $composableBuilder(
    column: $table.autoRollover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderAtUtc => $composableBuilder(
    column: $table.reminderAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrivate => $composableBuilder(
    column: $table.isPrivate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notesMd =>
      $composableBuilder(column: $table.notesMd, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get taskKind =>
      $composableBuilder(column: $table.taskKind, builder: (column) => column);

  GeneratedColumn<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalScheduledDate => $composableBuilder(
    column: $table.originalScheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get dueTimeUtc => $composableBuilder(
    column: $table.dueTimeUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get checklistJson => $composableBuilder(
    column: $table.checklistJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recurrenceRrule => $composableBuilder(
    column: $table.recurrenceRrule,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maintenanceIntervalDays => $composableBuilder(
    column: $table.maintenanceIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maintenanceLeadDays => $composableBuilder(
    column: $table.maintenanceLeadDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCompletedDate => $composableBuilder(
    column: $table.lastCompletedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoRollover => $composableBuilder(
    column: $table.autoRollover,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderAtUtc => $composableBuilder(
    column: $table.reminderAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtUtc => $composableBuilder(
    column: $table.completedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrivate =>
      $composableBuilder(column: $table.isPrivate, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          TaskRow,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
          TaskRow,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notesMd = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> taskKind = const Value.absent(),
                Value<String?> scheduledDate = const Value.absent(),
                Value<String?> originalScheduledDate = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int?> dueTimeUtc = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> checklistJson = const Value.absent(),
                Value<String?> recurrenceRrule = const Value.absent(),
                Value<int?> maintenanceIntervalDays = const Value.absent(),
                Value<int?> maintenanceLeadDays = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                Value<bool> autoRollover = const Value.absent(),
                Value<int?> reminderAtUtc = const Value.absent(),
                Value<int?> completedAtUtc = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                title: title,
                notesMd: notesMd,
                status: status,
                taskKind: taskKind,
                scheduledDate: scheduledDate,
                originalScheduledDate: originalScheduledDate,
                dueDate: dueDate,
                dueTimeUtc: dueTimeUtc,
                priority: priority,
                checklistJson: checklistJson,
                recurrenceRrule: recurrenceRrule,
                maintenanceIntervalDays: maintenanceIntervalDays,
                maintenanceLeadDays: maintenanceLeadDays,
                lastCompletedDate: lastCompletedDate,
                autoRollover: autoRollover,
                reminderAtUtc: reminderAtUtc,
                completedAtUtc: completedAtUtc,
                isPrivate: isPrivate,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> notesMd = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> taskKind = const Value.absent(),
                Value<String?> scheduledDate = const Value.absent(),
                Value<String?> originalScheduledDate = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int?> dueTimeUtc = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> checklistJson = const Value.absent(),
                Value<String?> recurrenceRrule = const Value.absent(),
                Value<int?> maintenanceIntervalDays = const Value.absent(),
                Value<int?> maintenanceLeadDays = const Value.absent(),
                Value<String?> lastCompletedDate = const Value.absent(),
                Value<bool> autoRollover = const Value.absent(),
                Value<int?> reminderAtUtc = const Value.absent(),
                Value<int?> completedAtUtc = const Value.absent(),
                Value<bool> isPrivate = const Value.absent(),
                Value<String> source = const Value.absent(),
                required int createdAtUtc,
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                title: title,
                notesMd: notesMd,
                status: status,
                taskKind: taskKind,
                scheduledDate: scheduledDate,
                originalScheduledDate: originalScheduledDate,
                dueDate: dueDate,
                dueTimeUtc: dueTimeUtc,
                priority: priority,
                checklistJson: checklistJson,
                recurrenceRrule: recurrenceRrule,
                maintenanceIntervalDays: maintenanceIntervalDays,
                maintenanceLeadDays: maintenanceLeadDays,
                lastCompletedDate: lastCompletedDate,
                autoRollover: autoRollover,
                reminderAtUtc: reminderAtUtc,
                completedAtUtc: completedAtUtc,
                isPrivate: isPrivate,
                source: source,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, TaskRow>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, TaskRow>(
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

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      TaskRow,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (TaskRow, BaseReferences<_$AppDatabase, $TasksTable, TaskRow>),
      TaskRow,
      PrefetchHooks Function()
    >;
typedef $$EntityLinksTableCreateCompanionBuilder =
    EntityLinksCompanion Function({
      required String id,
      required String sourceType,
      required String sourceId,
      required String targetType,
      required String targetId,
      Value<String> linkKind,
      required int createdAtUtc,
      required String updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$EntityLinksTableUpdateCompanionBuilder =
    EntityLinksCompanion Function({
      Value<String> id,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<String> targetType,
      Value<String> targetId,
      Value<String> linkKind,
      Value<int> createdAtUtc,
      Value<String> updatedHlc,
      Value<int?> deletedAtUtc,
      Value<int> rowid,
    });

class $$EntityLinksTableFilterComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkKind => $composableBuilder(
    column: $table.linkKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntityLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkKind => $composableBuilder(
    column: $table.linkKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntityLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get linkKind =>
      $composableBuilder(column: $table.linkKind, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );
}

class $$EntityLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityLinksTable,
          EntityLink,
          $$EntityLinksTableFilterComposer,
          $$EntityLinksTableOrderingComposer,
          $$EntityLinksTableAnnotationComposer,
          $$EntityLinksTableCreateCompanionBuilder,
          $$EntityLinksTableUpdateCompanionBuilder,
          (
            EntityLink,
            BaseReferences<_$AppDatabase, $EntityLinksTable, EntityLink>,
          ),
          EntityLink,
          PrefetchHooks Function()
        > {
  $$EntityLinksTableTableManager(_$AppDatabase db, $EntityLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> targetType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> linkKind = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityLinksCompanion(
                id: id,
                sourceType: sourceType,
                sourceId: sourceId,
                targetType: targetType,
                targetId: targetId,
                linkKind: linkKind,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceType,
                required String sourceId,
                required String targetType,
                required String targetId,
                Value<String> linkKind = const Value.absent(),
                required int createdAtUtc,
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityLinksCompanion.insert(
                id: id,
                sourceType: sourceType,
                sourceId: sourceId,
                targetType: targetType,
                targetId: targetId,
                linkKind: linkKind,
                createdAtUtc: createdAtUtc,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntityLinksTable, EntityLink>(table),
                  BaseReferences<_$AppDatabase, $EntityLinksTable, EntityLink>(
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

typedef $$EntityLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityLinksTable,
      EntityLink,
      $$EntityLinksTableFilterComposer,
      $$EntityLinksTableOrderingComposer,
      $$EntityLinksTableAnnotationComposer,
      $$EntityLinksTableCreateCompanionBuilder,
      $$EntityLinksTableUpdateCompanionBuilder,
      (
        EntityLink,
        BaseReferences<_$AppDatabase, $EntityLinksTable, EntityLink>,
      ),
      EntityLink,
      PrefetchHooks Function()
    >;
typedef $$ChangeLogEntriesTableCreateCompanionBuilder =
    ChangeLogEntriesCompanion Function({
      Value<int> seq,
      required String changeId,
      Value<String?> batchId,
      required String entityType,
      required String entityId,
      required String op,
      required String fieldDeltasJson,
      Value<String?> previousSnapshotJson,
      required String hlc,
      required String deviceId,
      required String source,
      Value<int?> syncedAtUtc,
    });
typedef $$ChangeLogEntriesTableUpdateCompanionBuilder =
    ChangeLogEntriesCompanion Function({
      Value<int> seq,
      Value<String> changeId,
      Value<String?> batchId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> op,
      Value<String> fieldDeltasJson,
      Value<String?> previousSnapshotJson,
      Value<String> hlc,
      Value<String> deviceId,
      Value<String> source,
      Value<int?> syncedAtUtc,
    });

class $$ChangeLogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ChangeLogEntriesTable> {
  $$ChangeLogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldDeltasJson => $composableBuilder(
    column: $table.fieldDeltasJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousSnapshotJson => $composableBuilder(
    column: $table.previousSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChangeLogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChangeLogEntriesTable> {
  $$ChangeLogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get op => $composableBuilder(
    column: $table.op,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldDeltasJson => $composableBuilder(
    column: $table.fieldDeltasJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousSnapshotJson => $composableBuilder(
    column: $table.previousSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChangeLogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChangeLogEntriesTable> {
  $$ChangeLogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get op =>
      $composableBuilder(column: $table.op, builder: (column) => column);

  GeneratedColumn<String> get fieldDeltasJson => $composableBuilder(
    column: $table.fieldDeltasJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousSnapshotJson => $composableBuilder(
    column: $table.previousSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => column,
  );
}

class $$ChangeLogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChangeLogEntriesTable,
          ChangeLogEntry,
          $$ChangeLogEntriesTableFilterComposer,
          $$ChangeLogEntriesTableOrderingComposer,
          $$ChangeLogEntriesTableAnnotationComposer,
          $$ChangeLogEntriesTableCreateCompanionBuilder,
          $$ChangeLogEntriesTableUpdateCompanionBuilder,
          (
            ChangeLogEntry,
            BaseReferences<
              _$AppDatabase,
              $ChangeLogEntriesTable,
              ChangeLogEntry
            >,
          ),
          ChangeLogEntry,
          PrefetchHooks Function()
        > {
  $$ChangeLogEntriesTableTableManager(
    _$AppDatabase db,
    $ChangeLogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChangeLogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChangeLogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChangeLogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> changeId = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> op = const Value.absent(),
                Value<String> fieldDeltasJson = const Value.absent(),
                Value<String?> previousSnapshotJson = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> syncedAtUtc = const Value.absent(),
              }) => ChangeLogEntriesCompanion(
                seq: seq,
                changeId: changeId,
                batchId: batchId,
                entityType: entityType,
                entityId: entityId,
                op: op,
                fieldDeltasJson: fieldDeltasJson,
                previousSnapshotJson: previousSnapshotJson,
                hlc: hlc,
                deviceId: deviceId,
                source: source,
                syncedAtUtc: syncedAtUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String changeId,
                Value<String?> batchId = const Value.absent(),
                required String entityType,
                required String entityId,
                required String op,
                required String fieldDeltasJson,
                Value<String?> previousSnapshotJson = const Value.absent(),
                required String hlc,
                required String deviceId,
                required String source,
                Value<int?> syncedAtUtc = const Value.absent(),
              }) => ChangeLogEntriesCompanion.insert(
                seq: seq,
                changeId: changeId,
                batchId: batchId,
                entityType: entityType,
                entityId: entityId,
                op: op,
                fieldDeltasJson: fieldDeltasJson,
                previousSnapshotJson: previousSnapshotJson,
                hlc: hlc,
                deviceId: deviceId,
                source: source,
                syncedAtUtc: syncedAtUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChangeLogEntriesTable, ChangeLogEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChangeLogEntriesTable,
                    ChangeLogEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChangeLogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChangeLogEntriesTable,
      ChangeLogEntry,
      $$ChangeLogEntriesTableFilterComposer,
      $$ChangeLogEntriesTableOrderingComposer,
      $$ChangeLogEntriesTableAnnotationComposer,
      $$ChangeLogEntriesTableCreateCompanionBuilder,
      $$ChangeLogEntriesTableUpdateCompanionBuilder,
      (
        ChangeLogEntry,
        BaseReferences<_$AppDatabase, $ChangeLogEntriesTable, ChangeLogEntry>,
      ),
      ChangeLogEntry,
      PrefetchHooks Function()
    >;
typedef $$McpStagedProposalsTableCreateCompanionBuilder =
    McpStagedProposalsCompanion Function({
      required String id,
      required String batchId,
      required String actionType,
      required String entityType,
      Value<String?> entityId,
      required String proposedPayloadJson,
      required String diffSummary,
      Value<String> aiRationale,
      Value<String> status,
      required int createdAtUtc,
      Value<int?> resolvedAtUtc,
      Value<int> rowid,
    });
typedef $$McpStagedProposalsTableUpdateCompanionBuilder =
    McpStagedProposalsCompanion Function({
      Value<String> id,
      Value<String> batchId,
      Value<String> actionType,
      Value<String> entityType,
      Value<String?> entityId,
      Value<String> proposedPayloadJson,
      Value<String> diffSummary,
      Value<String> aiRationale,
      Value<String> status,
      Value<int> createdAtUtc,
      Value<int?> resolvedAtUtc,
      Value<int> rowid,
    });

class $$McpStagedProposalsTableFilterComposer
    extends Composer<_$AppDatabase, $McpStagedProposalsTable> {
  $$McpStagedProposalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proposedPayloadJson => $composableBuilder(
    column: $table.proposedPayloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diffSummary => $composableBuilder(
    column: $table.diffSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiRationale => $composableBuilder(
    column: $table.aiRationale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$McpStagedProposalsTableOrderingComposer
    extends Composer<_$AppDatabase, $McpStagedProposalsTable> {
  $$McpStagedProposalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proposedPayloadJson => $composableBuilder(
    column: $table.proposedPayloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diffSummary => $composableBuilder(
    column: $table.diffSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiRationale => $composableBuilder(
    column: $table.aiRationale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$McpStagedProposalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $McpStagedProposalsTable> {
  $$McpStagedProposalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
    column: $table.actionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get proposedPayloadJson => $composableBuilder(
    column: $table.proposedPayloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diffSummary => $composableBuilder(
    column: $table.diffSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiRationale => $composableBuilder(
    column: $table.aiRationale,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resolvedAtUtc => $composableBuilder(
    column: $table.resolvedAtUtc,
    builder: (column) => column,
  );
}

class $$McpStagedProposalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $McpStagedProposalsTable,
          McpStagedProposal,
          $$McpStagedProposalsTableFilterComposer,
          $$McpStagedProposalsTableOrderingComposer,
          $$McpStagedProposalsTableAnnotationComposer,
          $$McpStagedProposalsTableCreateCompanionBuilder,
          $$McpStagedProposalsTableUpdateCompanionBuilder,
          (
            McpStagedProposal,
            BaseReferences<
              _$AppDatabase,
              $McpStagedProposalsTable,
              McpStagedProposal
            >,
          ),
          McpStagedProposal,
          PrefetchHooks Function()
        > {
  $$McpStagedProposalsTableTableManager(
    _$AppDatabase db,
    $McpStagedProposalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$McpStagedProposalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$McpStagedProposalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$McpStagedProposalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String> actionType = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String?> entityId = const Value.absent(),
                Value<String> proposedPayloadJson = const Value.absent(),
                Value<String> diffSummary = const Value.absent(),
                Value<String> aiRationale = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int?> resolvedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => McpStagedProposalsCompanion(
                id: id,
                batchId: batchId,
                actionType: actionType,
                entityType: entityType,
                entityId: entityId,
                proposedPayloadJson: proposedPayloadJson,
                diffSummary: diffSummary,
                aiRationale: aiRationale,
                status: status,
                createdAtUtc: createdAtUtc,
                resolvedAtUtc: resolvedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchId,
                required String actionType,
                required String entityType,
                Value<String?> entityId = const Value.absent(),
                required String proposedPayloadJson,
                required String diffSummary,
                Value<String> aiRationale = const Value.absent(),
                Value<String> status = const Value.absent(),
                required int createdAtUtc,
                Value<int?> resolvedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => McpStagedProposalsCompanion.insert(
                id: id,
                batchId: batchId,
                actionType: actionType,
                entityType: entityType,
                entityId: entityId,
                proposedPayloadJson: proposedPayloadJson,
                diffSummary: diffSummary,
                aiRationale: aiRationale,
                status: status,
                createdAtUtc: createdAtUtc,
                resolvedAtUtc: resolvedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$McpStagedProposalsTable, McpStagedProposal>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $McpStagedProposalsTable,
                    McpStagedProposal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$McpStagedProposalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $McpStagedProposalsTable,
      McpStagedProposal,
      $$McpStagedProposalsTableFilterComposer,
      $$McpStagedProposalsTableOrderingComposer,
      $$McpStagedProposalsTableAnnotationComposer,
      $$McpStagedProposalsTableCreateCompanionBuilder,
      $$McpStagedProposalsTableUpdateCompanionBuilder,
      (
        McpStagedProposal,
        BaseReferences<
          _$AppDatabase,
          $McpStagedProposalsTable,
          McpStagedProposal
        >,
      ),
      McpStagedProposal,
      PrefetchHooks Function()
    >;
typedef $$NotificationStatesTableCreateCompanionBuilder =
    NotificationStatesCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String occurrenceKey,
      required int fireAtUtc,
      Value<String> status,
      Value<int?> snoozedUntilUtc,
      required String updatedHlc,
      Value<int> rowid,
    });
typedef $$NotificationStatesTableUpdateCompanionBuilder =
    NotificationStatesCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> occurrenceKey,
      Value<int> fireAtUtc,
      Value<String> status,
      Value<int?> snoozedUntilUtc,
      Value<String> updatedHlc,
      Value<int> rowid,
    });

class $$NotificationStatesTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationStatesTable> {
  $$NotificationStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fireAtUtc => $composableBuilder(
    column: $table.fireAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationStatesTable> {
  $$NotificationStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fireAtUtc => $composableBuilder(
    column: $table.fireAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationStatesTable> {
  $$NotificationStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fireAtUtc =>
      $composableBuilder(column: $table.fireAtUtc, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get snoozedUntilUtc => $composableBuilder(
    column: $table.snoozedUntilUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );
}

class $$NotificationStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationStatesTable,
          NotificationStateRow,
          $$NotificationStatesTableFilterComposer,
          $$NotificationStatesTableOrderingComposer,
          $$NotificationStatesTableAnnotationComposer,
          $$NotificationStatesTableCreateCompanionBuilder,
          $$NotificationStatesTableUpdateCompanionBuilder,
          (
            NotificationStateRow,
            BaseReferences<
              _$AppDatabase,
              $NotificationStatesTable,
              NotificationStateRow
            >,
          ),
          NotificationStateRow,
          PrefetchHooks Function()
        > {
  $$NotificationStatesTableTableManager(
    _$AppDatabase db,
    $NotificationStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> occurrenceKey = const Value.absent(),
                Value<int> fireAtUtc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> snoozedUntilUtc = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationStatesCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                occurrenceKey: occurrenceKey,
                fireAtUtc: fireAtUtc,
                status: status,
                snoozedUntilUtc: snoozedUntilUtc,
                updatedHlc: updatedHlc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String occurrenceKey,
                required int fireAtUtc,
                Value<String> status = const Value.absent(),
                Value<int?> snoozedUntilUtc = const Value.absent(),
                required String updatedHlc,
                Value<int> rowid = const Value.absent(),
              }) => NotificationStatesCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                occurrenceKey: occurrenceKey,
                fireAtUtc: fireAtUtc,
                status: status,
                snoozedUntilUtc: snoozedUntilUtc,
                updatedHlc: updatedHlc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationStatesTable, NotificationStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $NotificationStatesTable,
                    NotificationStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationStatesTable,
      NotificationStateRow,
      $$NotificationStatesTableFilterComposer,
      $$NotificationStatesTableOrderingComposer,
      $$NotificationStatesTableAnnotationComposer,
      $$NotificationStatesTableCreateCompanionBuilder,
      $$NotificationStatesTableUpdateCompanionBuilder,
      (
        NotificationStateRow,
        BaseReferences<
          _$AppDatabase,
          $NotificationStatesTable,
          NotificationStateRow
        >,
      ),
      NotificationStateRow,
      PrefetchHooks Function()
    >;
typedef $$SavedViewsTableCreateCompanionBuilder = SavedViewsCompanion Function({
  required String id,
  required String name,
  required String viewKind,
  required String configJson,
  Value<int> sortOrder,
  required String updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});
typedef $$SavedViewsTableUpdateCompanionBuilder = SavedViewsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> viewKind,
  Value<String> configJson,
  Value<int> sortOrder,
  Value<String> updatedHlc,
  Value<int?> deletedAtUtc,
  Value<int> rowid,
});

class $$SavedViewsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedViewsTable> {
  $$SavedViewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viewKind => $composableBuilder(
    column: $table.viewKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedViewsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedViewsTable> {
  $$SavedViewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viewKind => $composableBuilder(
    column: $table.viewKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedViewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedViewsTable> {
  $$SavedViewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get viewKind =>
      $composableBuilder(column: $table.viewKind, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get updatedHlc => $composableBuilder(
    column: $table.updatedHlc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );
}

class $$SavedViewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedViewsTable,
          SavedView,
          $$SavedViewsTableFilterComposer,
          $$SavedViewsTableOrderingComposer,
          $$SavedViewsTableAnnotationComposer,
          $$SavedViewsTableCreateCompanionBuilder,
          $$SavedViewsTableUpdateCompanionBuilder,
          (
            SavedView,
            BaseReferences<_$AppDatabase, $SavedViewsTable, SavedView>,
          ),
          SavedView,
          PrefetchHooks Function()
        > {
  $$SavedViewsTableTableManager(_$AppDatabase db, $SavedViewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedViewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedViewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedViewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> viewKind = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> updatedHlc = const Value.absent(),
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedViewsCompanion(
                id: id,
                name: name,
                viewKind: viewKind,
                configJson: configJson,
                sortOrder: sortOrder,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String viewKind,
                required String configJson,
                Value<int> sortOrder = const Value.absent(),
                required String updatedHlc,
                Value<int?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedViewsCompanion.insert(
                id: id,
                name: name,
                viewKind: viewKind,
                configJson: configJson,
                sortOrder: sortOrder,
                updatedHlc: updatedHlc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedViewsTable, SavedView>(table),
                  BaseReferences<_$AppDatabase, $SavedViewsTable, SavedView>(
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

typedef $$SavedViewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedViewsTable,
      SavedView,
      $$SavedViewsTableFilterComposer,
      $$SavedViewsTableOrderingComposer,
      $$SavedViewsTableAnnotationComposer,
      $$SavedViewsTableCreateCompanionBuilder,
      $$SavedViewsTableUpdateCompanionBuilder,
      (SavedView, BaseReferences<_$AppDatabase, $SavedViewsTable, SavedView>),
      SavedView,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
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

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreference,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreference,
            BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>,
          ),
          AppPreference,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion(
                key: key,
                value: value,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppPreferencesTable, AppPreference>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppPreferencesTable,
                    AppPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreference,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreference,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>,
      ),
      AppPreference,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AtlasRegionsTableTableManager get atlasRegions =>
      $$AtlasRegionsTableTableManager(_db, _db.atlasRegions);
  $$AtlasErasTableTableManager get atlasEras =>
      $$AtlasErasTableTableManager(_db, _db.atlasEras);
  $$AtlasGoalsTableTableManager get atlasGoals =>
      $$AtlasGoalsTableTableManager(_db, _db.atlasGoals);
  $$AtlasMilestonesTableTableManager get atlasMilestones =>
      $$AtlasMilestonesTableTableManager(_db, _db.atlasMilestones);
  $$JournalDaysTableTableManager get journalDays =>
      $$JournalDaysTableTableManager(_db, _db.journalDays);
  $$JournalConflictsTableTableManager get journalConflicts =>
      $$JournalConflictsTableTableManager(_db, _db.journalConflicts);
  $$LogSchemasTableTableManager get logSchemas =>
      $$LogSchemasTableTableManager(_db, _db.logSchemas);
  $$LogSchemaVersionsTableTableManager get logSchemaVersions =>
      $$LogSchemaVersionsTableTableManager(_db, _db.logSchemaVersions);
  $$LogNodesTableTableManager get logNodes =>
      $$LogNodesTableTableManager(_db, _db.logNodes);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db, _db.entityLinks);
  $$ChangeLogEntriesTableTableManager get changeLogEntries =>
      $$ChangeLogEntriesTableTableManager(_db, _db.changeLogEntries);
  $$McpStagedProposalsTableTableManager get mcpStagedProposals =>
      $$McpStagedProposalsTableTableManager(_db, _db.mcpStagedProposals);
  $$NotificationStatesTableTableManager get notificationStates =>
      $$NotificationStatesTableTableManager(_db, _db.notificationStates);
  $$SavedViewsTableTableManager get savedViews =>
      $$SavedViewsTableTableManager(_db, _db.savedViews);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
}
