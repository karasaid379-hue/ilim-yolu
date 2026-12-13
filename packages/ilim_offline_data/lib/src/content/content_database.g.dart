// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_database.dart';

// ignore_for_file: type=lint
class PackMeta extends Table with TableInfo<PackMeta, PackMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PackMeta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pack_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<PackMetaRow> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PackMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackMetaRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  PackMeta createAlias(String alias) {
    return PackMeta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PackMetaRow extends DataClass implements Insertable<PackMetaRow> {
  final String key;
  final String value;
  const PackMetaRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PackMetaCompanion toCompanion(bool nullToAbsent) {
    return PackMetaCompanion(key: Value(key), value: Value(value));
  }

  factory PackMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackMetaRow(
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

  PackMetaRow copyWith({String? key, String? value}) =>
      PackMetaRow(key: key ?? this.key, value: value ?? this.value);
  PackMetaRow copyWithCompanion(PackMetaCompanion data) {
    return PackMetaRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackMetaRow(')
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
      (other is PackMetaRow &&
          other.key == this.key &&
          other.value == this.value);
}

class PackMetaCompanion extends UpdateCompanion<PackMetaRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PackMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<PackMetaRow> custom({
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

  PackMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PackMetaCompanion(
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
    return (StringBuffer('PackMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Topics extends Table with TableInfo<Topics, TopicRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Topics(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES topics(id)',
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES topics(id)',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _minLevelMeta = const VerificationMeta(
    'minLevel',
  );
  late final GeneratedColumn<int> minLevel = GeneratedColumn<int>(
    'min_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL CHECK (min_level BETWEEN 0 AND 3)',
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    parentId,
    name,
    sortOrder,
    minLevel,
    icon,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topics';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('min_level')) {
      context.handle(
        _minLevelMeta,
        minLevel.isAcceptableOrUnknown(data['min_level']!, _minLevelMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TopicRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      minLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_level'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
    );
  }

  @override
  Topics createAlias(String alias) {
    return Topics(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TopicRow extends DataClass implements Insertable<TopicRow> {
  final String id;
  final String groupId;
  final String? parentId;
  final String name;
  final int sortOrder;

  /// AgeLevel sıra numarası.
  final int? minLevel;
  final String? icon;
  const TopicRow({
    required this.id,
    required this.groupId,
    this.parentId,
    required this.name,
    required this.sortOrder,
    this.minLevel,
    this.icon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || minLevel != null) {
      map['min_level'] = Variable<int>(minLevel);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    return map;
  }

  TopicsCompanion toCompanion(bool nullToAbsent) {
    return TopicsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      name: Value(name),
      sortOrder: Value(sortOrder),
      minLevel: minLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(minLevel),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
    );
  }

  factory TopicRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicRow(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['group_id']),
      parentId: serializer.fromJson<String?>(json['parent_id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      minLevel: serializer.fromJson<int?>(json['min_level']),
      icon: serializer.fromJson<String?>(json['icon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'group_id': serializer.toJson<String>(groupId),
      'parent_id': serializer.toJson<String?>(parentId),
      'name': serializer.toJson<String>(name),
      'sort_order': serializer.toJson<int>(sortOrder),
      'min_level': serializer.toJson<int?>(minLevel),
      'icon': serializer.toJson<String?>(icon),
    };
  }

  TopicRow copyWith({
    String? id,
    String? groupId,
    Value<String?> parentId = const Value.absent(),
    String? name,
    int? sortOrder,
    Value<int?> minLevel = const Value.absent(),
    Value<String?> icon = const Value.absent(),
  }) => TopicRow(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    parentId: parentId.present ? parentId.value : this.parentId,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    minLevel: minLevel.present ? minLevel.value : this.minLevel,
    icon: icon.present ? icon.value : this.icon,
  );
  TopicRow copyWithCompanion(TopicsCompanion data) {
    return TopicRow(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      minLevel: data.minLevel.present ? data.minLevel.value : this.minLevel,
      icon: data.icon.present ? data.icon.value : this.icon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicRow(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('minLevel: $minLevel, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, groupId, parentId, name, sortOrder, minLevel, icon);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicRow &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.parentId == this.parentId &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.minLevel == this.minLevel &&
          other.icon == this.icon);
}

class TopicsCompanion extends UpdateCompanion<TopicRow> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String?> parentId;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<int?> minLevel;
  final Value<String?> icon;
  final Value<int> rowid;
  const TopicsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.parentId = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.minLevel = const Value.absent(),
    this.icon = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicsCompanion.insert({
    required String id,
    required String groupId,
    this.parentId = const Value.absent(),
    required String name,
    required int sortOrder,
    this.minLevel = const Value.absent(),
    this.icon = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       name = Value(name),
       sortOrder = Value(sortOrder);
  static Insertable<TopicRow> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? parentId,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<int>? minLevel,
    Expression<String>? icon,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (parentId != null) 'parent_id': parentId,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (minLevel != null) 'min_level': minLevel,
      if (icon != null) 'icon': icon,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicsCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String?>? parentId,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<int?>? minLevel,
    Value<String?>? icon,
    Value<int>? rowid,
  }) {
    return TopicsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      minLevel: minLevel ?? this.minLevel,
      icon: icon ?? this.icon,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (minLevel.present) {
      map['min_level'] = Variable<int>(minLevel.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('parentId: $parentId, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('minLevel: $minLevel, ')
          ..write('icon: $icon, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TopicAliases extends Table with TableInfo<TopicAliases, TopicAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TopicAliases(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES topics(id)',
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _aliasNormMeta = const VerificationMeta(
    'aliasNorm',
  );
  late final GeneratedColumn<String> aliasNorm = GeneratedColumn<String>(
    'alias_norm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [topicId, alias, aliasNorm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'topic_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<TopicAliasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasMeta);
    }
    if (data.containsKey('alias_norm')) {
      context.handle(
        _aliasNormMeta,
        aliasNorm.isAcceptableOrUnknown(data['alias_norm']!, _aliasNormMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasNormMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {topicId, alias};
  @override
  TopicAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TopicAliasRow(
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      )!,
      aliasNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias_norm'],
      )!,
    );
  }

  @override
  TopicAliases createAlias(String alias) {
    return TopicAliases(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['PRIMARY KEY (topic_id, alias)'];
  @override
  bool get dontWriteConstraints => true;
}

class TopicAliasRow extends DataClass implements Insertable<TopicAliasRow> {
  final String topicId;
  final String alias;
  final String aliasNorm;
  const TopicAliasRow({
    required this.topicId,
    required this.alias,
    required this.aliasNorm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['topic_id'] = Variable<String>(topicId);
    map['alias'] = Variable<String>(alias);
    map['alias_norm'] = Variable<String>(aliasNorm);
    return map;
  }

  TopicAliasesCompanion toCompanion(bool nullToAbsent) {
    return TopicAliasesCompanion(
      topicId: Value(topicId),
      alias: Value(alias),
      aliasNorm: Value(aliasNorm),
    );
  }

  factory TopicAliasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TopicAliasRow(
      topicId: serializer.fromJson<String>(json['topic_id']),
      alias: serializer.fromJson<String>(json['alias']),
      aliasNorm: serializer.fromJson<String>(json['alias_norm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'topic_id': serializer.toJson<String>(topicId),
      'alias': serializer.toJson<String>(alias),
      'alias_norm': serializer.toJson<String>(aliasNorm),
    };
  }

  TopicAliasRow copyWith({String? topicId, String? alias, String? aliasNorm}) =>
      TopicAliasRow(
        topicId: topicId ?? this.topicId,
        alias: alias ?? this.alias,
        aliasNorm: aliasNorm ?? this.aliasNorm,
      );
  TopicAliasRow copyWithCompanion(TopicAliasesCompanion data) {
    return TopicAliasRow(
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      alias: data.alias.present ? data.alias.value : this.alias,
      aliasNorm: data.aliasNorm.present ? data.aliasNorm.value : this.aliasNorm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TopicAliasRow(')
          ..write('topicId: $topicId, ')
          ..write('alias: $alias, ')
          ..write('aliasNorm: $aliasNorm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(topicId, alias, aliasNorm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TopicAliasRow &&
          other.topicId == this.topicId &&
          other.alias == this.alias &&
          other.aliasNorm == this.aliasNorm);
}

class TopicAliasesCompanion extends UpdateCompanion<TopicAliasRow> {
  final Value<String> topicId;
  final Value<String> alias;
  final Value<String> aliasNorm;
  final Value<int> rowid;
  const TopicAliasesCompanion({
    this.topicId = const Value.absent(),
    this.alias = const Value.absent(),
    this.aliasNorm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TopicAliasesCompanion.insert({
    required String topicId,
    required String alias,
    required String aliasNorm,
    this.rowid = const Value.absent(),
  }) : topicId = Value(topicId),
       alias = Value(alias),
       aliasNorm = Value(aliasNorm);
  static Insertable<TopicAliasRow> custom({
    Expression<String>? topicId,
    Expression<String>? alias,
    Expression<String>? aliasNorm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (topicId != null) 'topic_id': topicId,
      if (alias != null) 'alias': alias,
      if (aliasNorm != null) 'alias_norm': aliasNorm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TopicAliasesCompanion copyWith({
    Value<String>? topicId,
    Value<String>? alias,
    Value<String>? aliasNorm,
    Value<int>? rowid,
  }) {
    return TopicAliasesCompanion(
      topicId: topicId ?? this.topicId,
      alias: alias ?? this.alias,
      aliasNorm: aliasNorm ?? this.aliasNorm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (aliasNorm.present) {
      map['alias_norm'] = Variable<String>(aliasNorm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TopicAliasesCompanion(')
          ..write('topicId: $topicId, ')
          ..write('alias: $alias, ')
          ..write('aliasNorm: $aliasNorm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Questions extends Table with TableInfo<Questions, QuestionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Questions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES topics(id)',
  );
  static const VerificationMeta _levelsMeta = const VerificationMeta('levels');
  late final GeneratedColumn<int> levels = GeneratedColumn<int>(
    'levels',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (levels BETWEEN 1 AND 15)',
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (difficulty IN (\'kolay\', \'orta\', \'zor\'))',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _choicesJsonMeta = const VerificationMeta(
    'choicesJson',
  );
  late final GeneratedColumn<String> choicesJson = GeneratedColumn<String>(
    'choices_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _answerIndexMeta = const VerificationMeta(
    'answerIndex',
  );
  late final GeneratedColumn<int> answerIndex = GeneratedColumn<int>(
    'answer_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (answer_index BETWEEN 0 AND 3)',
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _explanationSimpleMeta = const VerificationMeta(
    'explanationSimple',
  );
  late final GeneratedColumn<String> explanationSimple =
      GeneratedColumn<String>(
        'explanation_simple',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'NULL',
      );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (status IN (\'taslak\', \'inceleme\', \'onayli\'))',
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    levels,
    difficulty,
    text$,
    choicesJson,
    answerIndex,
    explanation,
    explanationSimple,
    tagsJson,
    status,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('levels')) {
      context.handle(
        _levelsMeta,
        levels.isAcceptableOrUnknown(data['levels']!, _levelsMeta),
      );
    } else if (isInserting) {
      context.missing(_levelsMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    if (data.containsKey('choices_json')) {
      context.handle(
        _choicesJsonMeta,
        choicesJson.isAcceptableOrUnknown(
          data['choices_json']!,
          _choicesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choicesJsonMeta);
    }
    if (data.containsKey('answer_index')) {
      context.handle(
        _answerIndexMeta,
        answerIndex.isAcceptableOrUnknown(
          data['answer_index']!,
          _answerIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answerIndexMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('explanation_simple')) {
      context.handle(
        _explanationSimpleMeta,
        explanationSimple.isAcceptableOrUnknown(
          data['explanation_simple']!,
          _explanationSimpleMeta,
        ),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      levels: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}levels'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      choicesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}choices_json'],
      )!,
      answerIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}answer_index'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      explanationSimple: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation_simple'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  Questions createAlias(String alias) {
    return Questions(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class QuestionRow extends DataClass implements Insertable<QuestionRow> {
  final String id;
  final String topicId;

  /// Seviye bit maskesi: fidan 1, filiz 2, genc 4, yetiskin 8.
  final int levels;
  final String difficulty;
  final String text$;
  final String choicesJson;
  final int answerIndex;
  final String explanation;
  final String? explanationSimple;
  final String tagsJson;

  /// Geri çekilen soru pakete girmez.
  final String status;
  final int version;
  const QuestionRow({
    required this.id,
    required this.topicId,
    required this.levels,
    required this.difficulty,
    required this.text$,
    required this.choicesJson,
    required this.answerIndex,
    required this.explanation,
    this.explanationSimple,
    required this.tagsJson,
    required this.status,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['topic_id'] = Variable<String>(topicId);
    map['levels'] = Variable<int>(levels);
    map['difficulty'] = Variable<String>(difficulty);
    map['text'] = Variable<String>(text$);
    map['choices_json'] = Variable<String>(choicesJson);
    map['answer_index'] = Variable<int>(answerIndex);
    map['explanation'] = Variable<String>(explanation);
    if (!nullToAbsent || explanationSimple != null) {
      map['explanation_simple'] = Variable<String>(explanationSimple);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    return map;
  }

  QuestionsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsCompanion(
      id: Value(id),
      topicId: Value(topicId),
      levels: Value(levels),
      difficulty: Value(difficulty),
      text$: Value(text$),
      choicesJson: Value(choicesJson),
      answerIndex: Value(answerIndex),
      explanation: Value(explanation),
      explanationSimple: explanationSimple == null && nullToAbsent
          ? const Value.absent()
          : Value(explanationSimple),
      tagsJson: Value(tagsJson),
      status: Value(status),
      version: Value(version),
    );
  }

  factory QuestionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionRow(
      id: serializer.fromJson<String>(json['id']),
      topicId: serializer.fromJson<String>(json['topic_id']),
      levels: serializer.fromJson<int>(json['levels']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      text$: serializer.fromJson<String>(json['text']),
      choicesJson: serializer.fromJson<String>(json['choices_json']),
      answerIndex: serializer.fromJson<int>(json['answer_index']),
      explanation: serializer.fromJson<String>(json['explanation']),
      explanationSimple: serializer.fromJson<String?>(
        json['explanation_simple'],
      ),
      tagsJson: serializer.fromJson<String>(json['tags_json']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topic_id': serializer.toJson<String>(topicId),
      'levels': serializer.toJson<int>(levels),
      'difficulty': serializer.toJson<String>(difficulty),
      'text': serializer.toJson<String>(text$),
      'choices_json': serializer.toJson<String>(choicesJson),
      'answer_index': serializer.toJson<int>(answerIndex),
      'explanation': serializer.toJson<String>(explanation),
      'explanation_simple': serializer.toJson<String?>(explanationSimple),
      'tags_json': serializer.toJson<String>(tagsJson),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
    };
  }

  QuestionRow copyWith({
    String? id,
    String? topicId,
    int? levels,
    String? difficulty,
    String? text$,
    String? choicesJson,
    int? answerIndex,
    String? explanation,
    Value<String?> explanationSimple = const Value.absent(),
    String? tagsJson,
    String? status,
    int? version,
  }) => QuestionRow(
    id: id ?? this.id,
    topicId: topicId ?? this.topicId,
    levels: levels ?? this.levels,
    difficulty: difficulty ?? this.difficulty,
    text$: text$ ?? this.text$,
    choicesJson: choicesJson ?? this.choicesJson,
    answerIndex: answerIndex ?? this.answerIndex,
    explanation: explanation ?? this.explanation,
    explanationSimple: explanationSimple.present
        ? explanationSimple.value
        : this.explanationSimple,
    tagsJson: tagsJson ?? this.tagsJson,
    status: status ?? this.status,
    version: version ?? this.version,
  );
  QuestionRow copyWithCompanion(QuestionsCompanion data) {
    return QuestionRow(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      levels: data.levels.present ? data.levels.value : this.levels,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      text$: data.text$.present ? data.text$.value : this.text$,
      choicesJson: data.choicesJson.present
          ? data.choicesJson.value
          : this.choicesJson,
      answerIndex: data.answerIndex.present
          ? data.answerIndex.value
          : this.answerIndex,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      explanationSimple: data.explanationSimple.present
          ? data.explanationSimple.value
          : this.explanationSimple,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionRow(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('levels: $levels, ')
          ..write('difficulty: $difficulty, ')
          ..write('text\$: ${text$}, ')
          ..write('choicesJson: $choicesJson, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('explanation: $explanation, ')
          ..write('explanationSimple: $explanationSimple, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('status: $status, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    topicId,
    levels,
    difficulty,
    text$,
    choicesJson,
    answerIndex,
    explanation,
    explanationSimple,
    tagsJson,
    status,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionRow &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.levels == this.levels &&
          other.difficulty == this.difficulty &&
          other.text$ == this.text$ &&
          other.choicesJson == this.choicesJson &&
          other.answerIndex == this.answerIndex &&
          other.explanation == this.explanation &&
          other.explanationSimple == this.explanationSimple &&
          other.tagsJson == this.tagsJson &&
          other.status == this.status &&
          other.version == this.version);
}

class QuestionsCompanion extends UpdateCompanion<QuestionRow> {
  final Value<String> id;
  final Value<String> topicId;
  final Value<int> levels;
  final Value<String> difficulty;
  final Value<String> text$;
  final Value<String> choicesJson;
  final Value<int> answerIndex;
  final Value<String> explanation;
  final Value<String?> explanationSimple;
  final Value<String> tagsJson;
  final Value<String> status;
  final Value<int> version;
  final Value<int> rowid;
  const QuestionsCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.levels = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.text$ = const Value.absent(),
    this.choicesJson = const Value.absent(),
    this.answerIndex = const Value.absent(),
    this.explanation = const Value.absent(),
    this.explanationSimple = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsCompanion.insert({
    required String id,
    required String topicId,
    required int levels,
    required String difficulty,
    required String text$,
    required String choicesJson,
    required int answerIndex,
    required String explanation,
    this.explanationSimple = const Value.absent(),
    required String tagsJson,
    required String status,
    required int version,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       topicId = Value(topicId),
       levels = Value(levels),
       difficulty = Value(difficulty),
       text$ = Value(text$),
       choicesJson = Value(choicesJson),
       answerIndex = Value(answerIndex),
       explanation = Value(explanation),
       tagsJson = Value(tagsJson),
       status = Value(status),
       version = Value(version);
  static Insertable<QuestionRow> custom({
    Expression<String>? id,
    Expression<String>? topicId,
    Expression<int>? levels,
    Expression<String>? difficulty,
    Expression<String>? text$,
    Expression<String>? choicesJson,
    Expression<int>? answerIndex,
    Expression<String>? explanation,
    Expression<String>? explanationSimple,
    Expression<String>? tagsJson,
    Expression<String>? status,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (levels != null) 'levels': levels,
      if (difficulty != null) 'difficulty': difficulty,
      if (text$ != null) 'text': text$,
      if (choicesJson != null) 'choices_json': choicesJson,
      if (answerIndex != null) 'answer_index': answerIndex,
      if (explanation != null) 'explanation': explanation,
      if (explanationSimple != null) 'explanation_simple': explanationSimple,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsCompanion copyWith({
    Value<String>? id,
    Value<String>? topicId,
    Value<int>? levels,
    Value<String>? difficulty,
    Value<String>? text$,
    Value<String>? choicesJson,
    Value<int>? answerIndex,
    Value<String>? explanation,
    Value<String?>? explanationSimple,
    Value<String>? tagsJson,
    Value<String>? status,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return QuestionsCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      levels: levels ?? this.levels,
      difficulty: difficulty ?? this.difficulty,
      text$: text$ ?? this.text$,
      choicesJson: choicesJson ?? this.choicesJson,
      answerIndex: answerIndex ?? this.answerIndex,
      explanation: explanation ?? this.explanation,
      explanationSimple: explanationSimple ?? this.explanationSimple,
      tagsJson: tagsJson ?? this.tagsJson,
      status: status ?? this.status,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (levels.present) {
      map['levels'] = Variable<int>(levels.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (choicesJson.present) {
      map['choices_json'] = Variable<String>(choicesJson.value);
    }
    if (answerIndex.present) {
      map['answer_index'] = Variable<int>(answerIndex.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (explanationSimple.present) {
      map['explanation_simple'] = Variable<String>(explanationSimple.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('levels: $levels, ')
          ..write('difficulty: $difficulty, ')
          ..write('text\$: ${text$}, ')
          ..write('choicesJson: $choicesJson, ')
          ..write('answerIndex: $answerIndex, ')
          ..write('explanation: $explanation, ')
          ..write('explanationSimple: $explanationSimple, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('status: $status, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sources extends Table with TableInfo<Sources, SourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    author,
    publisher,
    year,
    url,
    license,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      ),
    );
  }

  @override
  Sources createAlias(String alias) {
    return Sources(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SourceRow extends DataClass implements Insertable<SourceRow> {
  final int id;
  final String title;
  final String? author;
  final String? publisher;
  final int? year;
  final String? url;
  final String? license;
  const SourceRow({
    required this.id,
    required this.title,
    this.author,
    this.publisher,
    this.year,
    this.url,
    this.license,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || license != null) {
      map['license'] = Variable<String>(license);
    }
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      title: Value(title),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      license: license == null && nullToAbsent
          ? const Value.absent()
          : Value(license),
    );
  }

  factory SourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      year: serializer.fromJson<int?>(json['year']),
      url: serializer.fromJson<String?>(json['url']),
      license: serializer.fromJson<String?>(json['license']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'publisher': serializer.toJson<String?>(publisher),
      'year': serializer.toJson<int?>(year),
      'url': serializer.toJson<String?>(url),
      'license': serializer.toJson<String?>(license),
    };
  }

  SourceRow copyWith({
    int? id,
    String? title,
    Value<String?> author = const Value.absent(),
    Value<String?> publisher = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> url = const Value.absent(),
    Value<String?> license = const Value.absent(),
  }) => SourceRow(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author.present ? author.value : this.author,
    publisher: publisher.present ? publisher.value : this.publisher,
    year: year.present ? year.value : this.year,
    url: url.present ? url.value : this.url,
    license: license.present ? license.value : this.license,
  );
  SourceRow copyWithCompanion(SourcesCompanion data) {
    return SourceRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      year: data.year.present ? data.year.value : this.year,
      url: data.url.present ? data.url.value : this.url,
      license: data.license.present ? data.license.value : this.license,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('publisher: $publisher, ')
          ..write('year: $year, ')
          ..write('url: $url, ')
          ..write('license: $license')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, author, publisher, year, url, license);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.publisher == this.publisher &&
          other.year == this.year &&
          other.url == this.url &&
          other.license == this.license);
}

class SourcesCompanion extends UpdateCompanion<SourceRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> author;
  final Value<String?> publisher;
  final Value<int?> year;
  final Value<String?> url;
  final Value<String?> license;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.publisher = const Value.absent(),
    this.year = const Value.absent(),
    this.url = const Value.absent(),
    this.license = const Value.absent(),
  });
  SourcesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    this.publisher = const Value.absent(),
    this.year = const Value.absent(),
    this.url = const Value.absent(),
    this.license = const Value.absent(),
  }) : title = Value(title);
  static Insertable<SourceRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? publisher,
    Expression<int>? year,
    Expression<String>? url,
    Expression<String>? license,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (publisher != null) 'publisher': publisher,
      if (year != null) 'year': year,
      if (url != null) 'url': url,
      if (license != null) 'license': license,
    });
  }

  SourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? author,
    Value<String?>? publisher,
    Value<int?>? year,
    Value<String?>? url,
    Value<String?>? license,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      year: year ?? this.year,
      url: url ?? this.url,
      license: license ?? this.license,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('publisher: $publisher, ')
          ..write('year: $year, ')
          ..write('url: $url, ')
          ..write('license: $license')
          ..write(')'))
        .toString();
  }
}

class QuestionSources extends Table
    with TableInfo<QuestionSources, QuestionSourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QuestionSources(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES questions(id)',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES sources(id)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _locatorMeta = const VerificationMeta(
    'locator',
  );
  late final GeneratedColumn<String> locator = GeneratedColumn<String>(
    'locator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    sourceId,
    sortOrder,
    locator,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionSourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('locator')) {
      context.handle(
        _locatorMeta,
        locator.isAcceptableOrUnknown(data['locator']!, _locatorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId, sortOrder};
  @override
  QuestionSourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionSourceRow(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      locator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locator'],
      ),
    );
  }

  @override
  QuestionSources createAlias(String alias) {
    return QuestionSources(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (question_id, sort_order)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class QuestionSourceRow extends DataClass
    implements Insertable<QuestionSourceRow> {
  final String questionId;
  final int sourceId;
  final int sortOrder;
  final String? locator;
  const QuestionSourceRow({
    required this.questionId,
    required this.sourceId,
    required this.sortOrder,
    this.locator,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['source_id'] = Variable<int>(sourceId);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || locator != null) {
      map['locator'] = Variable<String>(locator);
    }
    return map;
  }

  QuestionSourcesCompanion toCompanion(bool nullToAbsent) {
    return QuestionSourcesCompanion(
      questionId: Value(questionId),
      sourceId: Value(sourceId),
      sortOrder: Value(sortOrder),
      locator: locator == null && nullToAbsent
          ? const Value.absent()
          : Value(locator),
    );
  }

  factory QuestionSourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionSourceRow(
      questionId: serializer.fromJson<String>(json['question_id']),
      sourceId: serializer.fromJson<int>(json['source_id']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      locator: serializer.fromJson<String?>(json['locator']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'question_id': serializer.toJson<String>(questionId),
      'source_id': serializer.toJson<int>(sourceId),
      'sort_order': serializer.toJson<int>(sortOrder),
      'locator': serializer.toJson<String?>(locator),
    };
  }

  QuestionSourceRow copyWith({
    String? questionId,
    int? sourceId,
    int? sortOrder,
    Value<String?> locator = const Value.absent(),
  }) => QuestionSourceRow(
    questionId: questionId ?? this.questionId,
    sourceId: sourceId ?? this.sourceId,
    sortOrder: sortOrder ?? this.sortOrder,
    locator: locator.present ? locator.value : this.locator,
  );
  QuestionSourceRow copyWithCompanion(QuestionSourcesCompanion data) {
    return QuestionSourceRow(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      locator: data.locator.present ? data.locator.value : this.locator,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSourceRow(')
          ..write('questionId: $questionId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('locator: $locator')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, sourceId, sortOrder, locator);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionSourceRow &&
          other.questionId == this.questionId &&
          other.sourceId == this.sourceId &&
          other.sortOrder == this.sortOrder &&
          other.locator == this.locator);
}

class QuestionSourcesCompanion extends UpdateCompanion<QuestionSourceRow> {
  final Value<String> questionId;
  final Value<int> sourceId;
  final Value<int> sortOrder;
  final Value<String?> locator;
  final Value<int> rowid;
  const QuestionSourcesCompanion({
    this.questionId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.locator = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionSourcesCompanion.insert({
    required String questionId,
    required int sourceId,
    required int sortOrder,
    this.locator = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       sourceId = Value(sourceId),
       sortOrder = Value(sortOrder);
  static Insertable<QuestionSourceRow> custom({
    Expression<String>? questionId,
    Expression<int>? sourceId,
    Expression<int>? sortOrder,
    Expression<String>? locator,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (sourceId != null) 'source_id': sourceId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (locator != null) 'locator': locator,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionSourcesCompanion copyWith({
    Value<String>? questionId,
    Value<int>? sourceId,
    Value<int>? sortOrder,
    Value<String?>? locator,
    Value<int>? rowid,
  }) {
    return QuestionSourcesCompanion(
      questionId: questionId ?? this.questionId,
      sourceId: sourceId ?? this.sourceId,
      sortOrder: sortOrder ?? this.sortOrder,
      locator: locator ?? this.locator,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (locator.present) {
      map['locator'] = Variable<String>(locator.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSourcesCompanion(')
          ..write('questionId: $questionId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('locator: $locator, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class HadithRefs extends Table with TableInfo<HadithRefs, HadithRefRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HadithRefs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES questions(id)',
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _numberingMeta = const VerificationMeta(
    'numbering',
  );
  late final GeneratedColumn<String> numbering = GeneratedColumn<String>(
    'numbering',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  late final GeneratedColumn<String> grade = GeneratedColumn<String>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (grade IN (\'sahih\', \'hasen\', \'zayif\', \'mevzu\'))',
  );
  static const VerificationMeta _graderMeta = const VerificationMeta('grader');
  late final GeneratedColumn<String> grader = GeneratedColumn<String>(
    'grader',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _translationSourceMeta = const VerificationMeta(
    'translationSource',
  );
  late final GeneratedColumn<String> translationSource =
      GeneratedColumn<String>(
        'translation_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    collection,
    number,
    numbering,
    grade,
    grader,
    translationSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith_refs';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithRefRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('numbering')) {
      context.handle(
        _numberingMeta,
        numbering.isAcceptableOrUnknown(data['numbering']!, _numberingMeta),
      );
    } else if (isInserting) {
      context.missing(_numberingMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('grader')) {
      context.handle(
        _graderMeta,
        grader.isAcceptableOrUnknown(data['grader']!, _graderMeta),
      );
    } else if (isInserting) {
      context.missing(_graderMeta);
    }
    if (data.containsKey('translation_source')) {
      context.handle(
        _translationSourceMeta,
        translationSource.isAcceptableOrUnknown(
          data['translation_source']!,
          _translationSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationSourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  HadithRefRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithRefRow(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      numbering: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numbering'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade'],
      )!,
      grader: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grader'],
      )!,
      translationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_source'],
      )!,
    );
  }

  @override
  HadithRefs createAlias(String alias) {
    return HadithRefs(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class HadithRefRow extends DataClass implements Insertable<HadithRefRow> {
  final String questionId;
  final String collection;
  final String number;
  final String numbering;
  final String grade;
  final String grader;
  final String translationSource;
  const HadithRefRow({
    required this.questionId,
    required this.collection,
    required this.number,
    required this.numbering,
    required this.grade,
    required this.grader,
    required this.translationSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['collection'] = Variable<String>(collection);
    map['number'] = Variable<String>(number);
    map['numbering'] = Variable<String>(numbering);
    map['grade'] = Variable<String>(grade);
    map['grader'] = Variable<String>(grader);
    map['translation_source'] = Variable<String>(translationSource);
    return map;
  }

  HadithRefsCompanion toCompanion(bool nullToAbsent) {
    return HadithRefsCompanion(
      questionId: Value(questionId),
      collection: Value(collection),
      number: Value(number),
      numbering: Value(numbering),
      grade: Value(grade),
      grader: Value(grader),
      translationSource: Value(translationSource),
    );
  }

  factory HadithRefRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithRefRow(
      questionId: serializer.fromJson<String>(json['question_id']),
      collection: serializer.fromJson<String>(json['collection']),
      number: serializer.fromJson<String>(json['number']),
      numbering: serializer.fromJson<String>(json['numbering']),
      grade: serializer.fromJson<String>(json['grade']),
      grader: serializer.fromJson<String>(json['grader']),
      translationSource: serializer.fromJson<String>(
        json['translation_source'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'question_id': serializer.toJson<String>(questionId),
      'collection': serializer.toJson<String>(collection),
      'number': serializer.toJson<String>(number),
      'numbering': serializer.toJson<String>(numbering),
      'grade': serializer.toJson<String>(grade),
      'grader': serializer.toJson<String>(grader),
      'translation_source': serializer.toJson<String>(translationSource),
    };
  }

  HadithRefRow copyWith({
    String? questionId,
    String? collection,
    String? number,
    String? numbering,
    String? grade,
    String? grader,
    String? translationSource,
  }) => HadithRefRow(
    questionId: questionId ?? this.questionId,
    collection: collection ?? this.collection,
    number: number ?? this.number,
    numbering: numbering ?? this.numbering,
    grade: grade ?? this.grade,
    grader: grader ?? this.grader,
    translationSource: translationSource ?? this.translationSource,
  );
  HadithRefRow copyWithCompanion(HadithRefsCompanion data) {
    return HadithRefRow(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      number: data.number.present ? data.number.value : this.number,
      numbering: data.numbering.present ? data.numbering.value : this.numbering,
      grade: data.grade.present ? data.grade.value : this.grade,
      grader: data.grader.present ? data.grader.value : this.grader,
      translationSource: data.translationSource.present
          ? data.translationSource.value
          : this.translationSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithRefRow(')
          ..write('questionId: $questionId, ')
          ..write('collection: $collection, ')
          ..write('number: $number, ')
          ..write('numbering: $numbering, ')
          ..write('grade: $grade, ')
          ..write('grader: $grader, ')
          ..write('translationSource: $translationSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    questionId,
    collection,
    number,
    numbering,
    grade,
    grader,
    translationSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithRefRow &&
          other.questionId == this.questionId &&
          other.collection == this.collection &&
          other.number == this.number &&
          other.numbering == this.numbering &&
          other.grade == this.grade &&
          other.grader == this.grader &&
          other.translationSource == this.translationSource);
}

class HadithRefsCompanion extends UpdateCompanion<HadithRefRow> {
  final Value<String> questionId;
  final Value<String> collection;
  final Value<String> number;
  final Value<String> numbering;
  final Value<String> grade;
  final Value<String> grader;
  final Value<String> translationSource;
  final Value<int> rowid;
  const HadithRefsCompanion({
    this.questionId = const Value.absent(),
    this.collection = const Value.absent(),
    this.number = const Value.absent(),
    this.numbering = const Value.absent(),
    this.grade = const Value.absent(),
    this.grader = const Value.absent(),
    this.translationSource = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HadithRefsCompanion.insert({
    required String questionId,
    required String collection,
    required String number,
    required String numbering,
    required String grade,
    required String grader,
    required String translationSource,
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       collection = Value(collection),
       number = Value(number),
       numbering = Value(numbering),
       grade = Value(grade),
       grader = Value(grader),
       translationSource = Value(translationSource);
  static Insertable<HadithRefRow> custom({
    Expression<String>? questionId,
    Expression<String>? collection,
    Expression<String>? number,
    Expression<String>? numbering,
    Expression<String>? grade,
    Expression<String>? grader,
    Expression<String>? translationSource,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (collection != null) 'collection': collection,
      if (number != null) 'number': number,
      if (numbering != null) 'numbering': numbering,
      if (grade != null) 'grade': grade,
      if (grader != null) 'grader': grader,
      if (translationSource != null) 'translation_source': translationSource,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HadithRefsCompanion copyWith({
    Value<String>? questionId,
    Value<String>? collection,
    Value<String>? number,
    Value<String>? numbering,
    Value<String>? grade,
    Value<String>? grader,
    Value<String>? translationSource,
    Value<int>? rowid,
  }) {
    return HadithRefsCompanion(
      questionId: questionId ?? this.questionId,
      collection: collection ?? this.collection,
      number: number ?? this.number,
      numbering: numbering ?? this.numbering,
      grade: grade ?? this.grade,
      grader: grader ?? this.grader,
      translationSource: translationSource ?? this.translationSource,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (numbering.present) {
      map['numbering'] = Variable<String>(numbering.value);
    }
    if (grade.present) {
      map['grade'] = Variable<String>(grade.value);
    }
    if (grader.present) {
      map['grader'] = Variable<String>(grader.value);
    }
    if (translationSource.present) {
      map['translation_source'] = Variable<String>(translationSource.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithRefsCompanion(')
          ..write('questionId: $questionId, ')
          ..write('collection: $collection, ')
          ..write('number: $number, ')
          ..write('numbering: $numbering, ')
          ..write('grade: $grade, ')
          ..write('grader: $grader, ')
          ..write('translationSource: $translationSource, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AyahRefs extends Table with TableInfo<AyahRefs, AyahRefRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AyahRefs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES questions(id)',
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  late final GeneratedColumn<String> surah = GeneratedColumn<String>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  late final GeneratedColumn<String> ayah = GeneratedColumn<String>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _translationSourceMeta = const VerificationMeta(
    'translationSource',
  );
  late final GeneratedColumn<String> translationSource =
      GeneratedColumn<String>(
        'translation_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    surah,
    ayah,
    translationSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_refs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahRefRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('translation_source')) {
      context.handle(
        _translationSourceMeta,
        translationSource.isAcceptableOrUnknown(
          data['translation_source']!,
          _translationSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationSourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  AyahRefRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahRefRow(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayah'],
      )!,
      translationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_source'],
      )!,
    );
  }

  @override
  AyahRefs createAlias(String alias) {
    return AyahRefs(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AyahRefRow extends DataClass implements Insertable<AyahRefRow> {
  final String questionId;
  final String surah;
  final String ayah;
  final String translationSource;
  const AyahRefRow({
    required this.questionId,
    required this.surah,
    required this.ayah,
    required this.translationSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['surah'] = Variable<String>(surah);
    map['ayah'] = Variable<String>(ayah);
    map['translation_source'] = Variable<String>(translationSource);
    return map;
  }

  AyahRefsCompanion toCompanion(bool nullToAbsent) {
    return AyahRefsCompanion(
      questionId: Value(questionId),
      surah: Value(surah),
      ayah: Value(ayah),
      translationSource: Value(translationSource),
    );
  }

  factory AyahRefRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahRefRow(
      questionId: serializer.fromJson<String>(json['question_id']),
      surah: serializer.fromJson<String>(json['surah']),
      ayah: serializer.fromJson<String>(json['ayah']),
      translationSource: serializer.fromJson<String>(
        json['translation_source'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'question_id': serializer.toJson<String>(questionId),
      'surah': serializer.toJson<String>(surah),
      'ayah': serializer.toJson<String>(ayah),
      'translation_source': serializer.toJson<String>(translationSource),
    };
  }

  AyahRefRow copyWith({
    String? questionId,
    String? surah,
    String? ayah,
    String? translationSource,
  }) => AyahRefRow(
    questionId: questionId ?? this.questionId,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    translationSource: translationSource ?? this.translationSource,
  );
  AyahRefRow copyWithCompanion(AyahRefsCompanion data) {
    return AyahRefRow(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      translationSource: data.translationSource.present
          ? data.translationSource.value
          : this.translationSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahRefRow(')
          ..write('questionId: $questionId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('translationSource: $translationSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, surah, ayah, translationSource);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahRefRow &&
          other.questionId == this.questionId &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.translationSource == this.translationSource);
}

class AyahRefsCompanion extends UpdateCompanion<AyahRefRow> {
  final Value<String> questionId;
  final Value<String> surah;
  final Value<String> ayah;
  final Value<String> translationSource;
  final Value<int> rowid;
  const AyahRefsCompanion({
    this.questionId = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.translationSource = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyahRefsCompanion.insert({
    required String questionId,
    required String surah,
    required String ayah,
    required String translationSource,
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       surah = Value(surah),
       ayah = Value(ayah),
       translationSource = Value(translationSource);
  static Insertable<AyahRefRow> custom({
    Expression<String>? questionId,
    Expression<String>? surah,
    Expression<String>? ayah,
    Expression<String>? translationSource,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (translationSource != null) 'translation_source': translationSource,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyahRefsCompanion copyWith({
    Value<String>? questionId,
    Value<String>? surah,
    Value<String>? ayah,
    Value<String>? translationSource,
    Value<int>? rowid,
  }) {
    return AyahRefsCompanion(
      questionId: questionId ?? this.questionId,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      translationSource: translationSource ?? this.translationSource,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (surah.present) {
      map['surah'] = Variable<String>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<String>(ayah.value);
    }
    if (translationSource.present) {
      map['translation_source'] = Variable<String>(translationSource.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahRefsCompanion(')
          ..write('questionId: $questionId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('translationSource: $translationSource, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class QuestionsFts extends Table
    with
        TableInfo<QuestionsFts, QuestionsFt>,
        VirtualTableInfo<QuestionsFts, QuestionsFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QuestionsFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _topicNameMeta = const VerificationMeta(
    'topicName',
  );
  late final GeneratedColumn<String> topicName = GeneratedColumn<String>(
    'topic_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [questionId, text$, topicName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionsFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    if (data.containsKey('topic_name')) {
      context.handle(
        _topicNameMeta,
        topicName.isAcceptableOrUnknown(data['topic_name']!, _topicNameMeta),
      );
    } else if (isInserting) {
      context.missing(_topicNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  QuestionsFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionsFt(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      topicName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_name'],
      )!,
    );
  }

  @override
  QuestionsFts createAlias(String alias) {
    return QuestionsFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(question_id UNINDEXED, text, topic_name, tokenize = \'unicode61 remove_diacritics 2\')';
}

class QuestionsFt extends DataClass implements Insertable<QuestionsFt> {
  final String questionId;
  final String text$;
  final String topicName;
  const QuestionsFt({
    required this.questionId,
    required this.text$,
    required this.topicName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    map['text'] = Variable<String>(text$);
    map['topic_name'] = Variable<String>(topicName);
    return map;
  }

  QuestionsFtsCompanion toCompanion(bool nullToAbsent) {
    return QuestionsFtsCompanion(
      questionId: Value(questionId),
      text$: Value(text$),
      topicName: Value(topicName),
    );
  }

  factory QuestionsFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionsFt(
      questionId: serializer.fromJson<String>(json['question_id']),
      text$: serializer.fromJson<String>(json['text']),
      topicName: serializer.fromJson<String>(json['topic_name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'question_id': serializer.toJson<String>(questionId),
      'text': serializer.toJson<String>(text$),
      'topic_name': serializer.toJson<String>(topicName),
    };
  }

  QuestionsFt copyWith({
    String? questionId,
    String? text$,
    String? topicName,
  }) => QuestionsFt(
    questionId: questionId ?? this.questionId,
    text$: text$ ?? this.text$,
    topicName: topicName ?? this.topicName,
  );
  QuestionsFt copyWithCompanion(QuestionsFtsCompanion data) {
    return QuestionsFt(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      text$: data.text$.present ? data.text$.value : this.text$,
      topicName: data.topicName.present ? data.topicName.value : this.topicName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsFt(')
          ..write('questionId: $questionId, ')
          ..write('text\$: ${text$}, ')
          ..write('topicName: $topicName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(questionId, text$, topicName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionsFt &&
          other.questionId == this.questionId &&
          other.text$ == this.text$ &&
          other.topicName == this.topicName);
}

class QuestionsFtsCompanion extends UpdateCompanion<QuestionsFt> {
  final Value<String> questionId;
  final Value<String> text$;
  final Value<String> topicName;
  final Value<int> rowid;
  const QuestionsFtsCompanion({
    this.questionId = const Value.absent(),
    this.text$ = const Value.absent(),
    this.topicName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsFtsCompanion.insert({
    required String questionId,
    required String text$,
    required String topicName,
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       text$ = Value(text$),
       topicName = Value(topicName);
  static Insertable<QuestionsFt> custom({
    Expression<String>? questionId,
    Expression<String>? text$,
    Expression<String>? topicName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (text$ != null) 'text': text$,
      if (topicName != null) 'topic_name': topicName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsFtsCompanion copyWith({
    Value<String>? questionId,
    Value<String>? text$,
    Value<String>? topicName,
    Value<int>? rowid,
  }) {
    return QuestionsFtsCompanion(
      questionId: questionId ?? this.questionId,
      text$: text$ ?? this.text$,
      topicName: topicName ?? this.topicName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (topicName.present) {
      map['topic_name'] = Variable<String>(topicName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsFtsCompanion(')
          ..write('questionId: $questionId, ')
          ..write('text\$: ${text$}, ')
          ..write('topicName: $topicName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ContentDatabase extends GeneratedDatabase {
  _$ContentDatabase(QueryExecutor e) : super(e);
  $ContentDatabaseManager get managers => $ContentDatabaseManager(this);
  late final PackMeta packMeta = PackMeta(this);
  late final Topics topics = Topics(this);
  late final TopicAliases topicAliases = TopicAliases(this);
  late final Questions questions = Questions(this);
  late final Index questionsTopic = Index(
    'questions_topic',
    'CREATE INDEX questions_topic ON questions (topic_id, difficulty)',
  );
  late final Sources sources = Sources(this);
  late final QuestionSources questionSources = QuestionSources(this);
  late final HadithRefs hadithRefs = HadithRefs(this);
  late final AyahRefs ayahRefs = AyahRefs(this);
  late final QuestionsFts questionsFts = QuestionsFts(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    packMeta,
    topics,
    topicAliases,
    questions,
    questionsTopic,
    sources,
    questionSources,
    hadithRefs,
    ayahRefs,
    questionsFts,
  ];
}

typedef $PackMetaCreateCompanionBuilder = PackMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $PackMetaUpdateCompanionBuilder = PackMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $PackMetaFilterComposer extends Composer<_$ContentDatabase, PackMeta> {
  $PackMetaFilterComposer({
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
}

class $PackMetaOrderingComposer extends Composer<_$ContentDatabase, PackMeta> {
  $PackMetaOrderingComposer({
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
}

class $PackMetaAnnotationComposer
    extends Composer<_$ContentDatabase, PackMeta> {
  $PackMetaAnnotationComposer({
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

class $PackMetaTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          PackMeta,
          PackMetaRow,
          $PackMetaFilterComposer,
          $PackMetaOrderingComposer,
          $PackMetaAnnotationComposer,
          $PackMetaCreateCompanionBuilder,
          $PackMetaUpdateCompanionBuilder,
          (
            PackMetaRow,
            BaseReferences<_$ContentDatabase, PackMeta, PackMetaRow>,
          ),
          PackMetaRow,
          PrefetchHooks Function()
        > {
  $PackMetaTableManager(_$ContentDatabase db, PackMeta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PackMetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PackMetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PackMetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PackMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => PackMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PackMeta, PackMetaRow>(table),
                  BaseReferences<_$ContentDatabase, PackMeta, PackMetaRow>(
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

typedef $PackMetaProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      PackMeta,
      PackMetaRow,
      $PackMetaFilterComposer,
      $PackMetaOrderingComposer,
      $PackMetaAnnotationComposer,
      $PackMetaCreateCompanionBuilder,
      $PackMetaUpdateCompanionBuilder,
      (PackMetaRow, BaseReferences<_$ContentDatabase, PackMeta, PackMetaRow>),
      PackMetaRow,
      PrefetchHooks Function()
    >;
typedef $TopicsCreateCompanionBuilder = TopicsCompanion Function({
  required String id,
  required String groupId,
  Value<String?> parentId,
  required String name,
  required int sortOrder,
  Value<int?> minLevel,
  Value<String?> icon,
  Value<int> rowid,
});
typedef $TopicsUpdateCompanionBuilder = TopicsCompanion Function({
  Value<String> id,
  Value<String> groupId,
  Value<String?> parentId,
  Value<String> name,
  Value<int> sortOrder,
  Value<int?> minLevel,
  Value<String?> icon,
  Value<int> rowid,
});

final class $TopicsReferences
    extends BaseReferences<_$ContentDatabase, Topics, TopicRow> {
  $TopicsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Topics _groupIdTable(_$ContentDatabase db) =>
      db.topics.createAlias('topics__group_id__topics__id');

  $TopicsProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $TopicsTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Topics _parentIdTable(_$ContentDatabase db) =>
      db.topics.createAlias('topics__parent_id__topics__id');

  $TopicsProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $TopicsTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<TopicAliases, List<TopicAliasRow>>
  _topicAliasesRefsTable(_$ContentDatabase db) => MultiTypedResultKey.fromTable(
    db.topicAliases,
    aliasName: 'topics__id__topic_aliases__topic_id',
  );

  $TopicAliasesProcessedTableManager get topicAliasesRefs {
    final manager = $TopicAliasesTableManager(
      $_db,
      $_db.topicAliases,
    ).filter((f) => f.topicId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_topicAliasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Questions, List<QuestionRow>> _questionsRefsTable(
    _$ContentDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.questions,
    aliasName: 'topics__id__questions__topic_id',
  );

  $QuestionsProcessedTableManager get questionsRefs {
    final manager = $QuestionsTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.topicId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_questionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TopicsFilterComposer extends Composer<_$ContentDatabase, Topics> {
  $TopicsFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minLevel => $composableBuilder(
    column: $table.minLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  $TopicsFilterComposer get groupId {
    final $TopicsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TopicsFilterComposer get parentId {
    final $TopicsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> topicAliasesRefs(
    Expression<bool> Function($TopicAliasesFilterComposer f) f,
  ) {
    final $TopicAliasesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.topicAliases,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicAliasesFilterComposer(
            $db: $db,
            $table: $db.topicAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> questionsRefs(
    Expression<bool> Function($QuestionsFilterComposer f) f,
  ) {
    final $QuestionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TopicsOrderingComposer extends Composer<_$ContentDatabase, Topics> {
  $TopicsOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minLevel => $composableBuilder(
    column: $table.minLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  $TopicsOrderingComposer get groupId {
    final $TopicsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsOrderingComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TopicsOrderingComposer get parentId {
    final $TopicsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsOrderingComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TopicsAnnotationComposer extends Composer<_$ContentDatabase, Topics> {
  $TopicsAnnotationComposer({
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

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get minLevel =>
      $composableBuilder(column: $table.minLevel, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  $TopicsAnnotationComposer get groupId {
    final $TopicsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TopicsAnnotationComposer get parentId {
    final $TopicsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> topicAliasesRefs<T extends Object>(
    Expression<T> Function($TopicAliasesAnnotationComposer a) f,
  ) {
    final $TopicAliasesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.topicAliases,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicAliasesAnnotationComposer(
            $db: $db,
            $table: $db.topicAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsRefs<T extends Object>(
    Expression<T> Function($QuestionsAnnotationComposer a) f,
  ) {
    final $QuestionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.topicId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TopicsTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          Topics,
          TopicRow,
          $TopicsFilterComposer,
          $TopicsOrderingComposer,
          $TopicsAnnotationComposer,
          $TopicsCreateCompanionBuilder,
          $TopicsUpdateCompanionBuilder,
          (TopicRow, $TopicsReferences),
          TopicRow,
          PrefetchHooks Function({
            bool groupId,
            bool parentId,
            bool topicAliasesRefs,
            bool questionsRefs,
          })
        > {
  $TopicsTableManager(_$ContentDatabase db, Topics table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TopicsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TopicsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TopicsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> minLevel = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicsCompanion(
                id: id,
                groupId: groupId,
                parentId: parentId,
                name: name,
                sortOrder: sortOrder,
                minLevel: minLevel,
                icon: icon,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                Value<String?> parentId = const Value.absent(),
                required String name,
                required int sortOrder,
                Value<int?> minLevel = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicsCompanion.insert(
                id: id,
                groupId: groupId,
                parentId: parentId,
                name: name,
                sortOrder: sortOrder,
                minLevel: minLevel,
                icon: icon,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Topics, TopicRow>(table),
                  $TopicsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                parentId = false,
                topicAliasesRefs = false,
                questionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (topicAliasesRefs) db.topicAliases,
                    if (questionsRefs) db.questions,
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
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable: $TopicsReferences._groupIdTable(
                              db,
                            ),
                            referencedColumn: $TopicsReferences
                                ._groupIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $TopicsReferences._parentIdTable(
                              db,
                            ),
                            referencedColumn: $TopicsReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (topicAliasesRefs)
                        await $_getPrefetchedDataByColumns<
                          TopicRow,
                          Topics,
                          TopicAliasRow,
                          TopicAliases
                        >(
                          currentTable: table,
                          referencedTable: $TopicsReferences
                              ._topicAliasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TopicsReferences(db, table, p0).topicAliasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'topic_id',
                          typedResults: items,
                        ),
                      if (questionsRefs)
                        await $_getPrefetchedDataByColumns<
                          TopicRow,
                          Topics,
                          QuestionRow,
                          Questions
                        >(
                          currentTable: table,
                          referencedTable: $TopicsReferences
                              ._questionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $TopicsReferences(db, table, p0).questionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'topic_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $TopicsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      Topics,
      TopicRow,
      $TopicsFilterComposer,
      $TopicsOrderingComposer,
      $TopicsAnnotationComposer,
      $TopicsCreateCompanionBuilder,
      $TopicsUpdateCompanionBuilder,
      (TopicRow, $TopicsReferences),
      TopicRow,
      PrefetchHooks Function({
        bool groupId,
        bool parentId,
        bool topicAliasesRefs,
        bool questionsRefs,
      })
    >;
typedef $TopicAliasesCreateCompanionBuilder = TopicAliasesCompanion Function({
  required String topicId,
  required String alias,
  required String aliasNorm,
  Value<int> rowid,
});
typedef $TopicAliasesUpdateCompanionBuilder = TopicAliasesCompanion Function({
  Value<String> topicId,
  Value<String> alias,
  Value<String> aliasNorm,
  Value<int> rowid,
});

final class $TopicAliasesReferences
    extends BaseReferences<_$ContentDatabase, TopicAliases, TopicAliasRow> {
  $TopicAliasesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Topics _topicIdTable(_$ContentDatabase db) =>
      db.topics.createAlias('topic_aliases__topic_id__topics__id');

  $TopicsProcessedTableManager get topicId {
    final $_column = $_itemColumn<String>('topic_id')!;

    final manager = $TopicsTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_topicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $TopicAliasesFilterComposer
    extends Composer<_$ContentDatabase, TopicAliases> {
  $TopicAliasesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliasNorm => $composableBuilder(
    column: $table.aliasNorm,
    builder: (column) => ColumnFilters(column),
  );

  $TopicsFilterComposer get topicId {
    final $TopicsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TopicAliasesOrderingComposer
    extends Composer<_$ContentDatabase, TopicAliases> {
  $TopicAliasesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliasNorm => $composableBuilder(
    column: $table.aliasNorm,
    builder: (column) => ColumnOrderings(column),
  );

  $TopicsOrderingComposer get topicId {
    final $TopicsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsOrderingComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TopicAliasesAnnotationComposer
    extends Composer<_$ContentDatabase, TopicAliases> {
  $TopicAliasesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get aliasNorm =>
      $composableBuilder(column: $table.aliasNorm, builder: (column) => column);

  $TopicsAnnotationComposer get topicId {
    final $TopicsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TopicAliasesTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          TopicAliases,
          TopicAliasRow,
          $TopicAliasesFilterComposer,
          $TopicAliasesOrderingComposer,
          $TopicAliasesAnnotationComposer,
          $TopicAliasesCreateCompanionBuilder,
          $TopicAliasesUpdateCompanionBuilder,
          (TopicAliasRow, $TopicAliasesReferences),
          TopicAliasRow,
          PrefetchHooks Function({bool topicId})
        > {
  $TopicAliasesTableManager(_$ContentDatabase db, TopicAliases table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TopicAliasesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TopicAliasesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TopicAliasesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> topicId = const Value.absent(),
                Value<String> alias = const Value.absent(),
                Value<String> aliasNorm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TopicAliasesCompanion(
                topicId: topicId,
                alias: alias,
                aliasNorm: aliasNorm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String topicId,
                required String alias,
                required String aliasNorm,
                Value<int> rowid = const Value.absent(),
              }) => TopicAliasesCompanion.insert(
                topicId: topicId,
                alias: alias,
                aliasNorm: aliasNorm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TopicAliases, TopicAliasRow>(table),
                  $TopicAliasesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({topicId = false}) {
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
                    if (topicId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.topicId,
                        referencedTable: $TopicAliasesReferences._topicIdTable(
                          db,
                        ),
                        referencedColumn: $TopicAliasesReferences
                            ._topicIdTable(db)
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

typedef $TopicAliasesProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      TopicAliases,
      TopicAliasRow,
      $TopicAliasesFilterComposer,
      $TopicAliasesOrderingComposer,
      $TopicAliasesAnnotationComposer,
      $TopicAliasesCreateCompanionBuilder,
      $TopicAliasesUpdateCompanionBuilder,
      (TopicAliasRow, $TopicAliasesReferences),
      TopicAliasRow,
      PrefetchHooks Function({bool topicId})
    >;
typedef $QuestionsCreateCompanionBuilder = QuestionsCompanion Function({
  required String id,
  required String topicId,
  required int levels,
  required String difficulty,
  required String text$,
  required String choicesJson,
  required int answerIndex,
  required String explanation,
  Value<String?> explanationSimple,
  required String tagsJson,
  required String status,
  required int version,
  Value<int> rowid,
});
typedef $QuestionsUpdateCompanionBuilder = QuestionsCompanion Function({
  Value<String> id,
  Value<String> topicId,
  Value<int> levels,
  Value<String> difficulty,
  Value<String> text$,
  Value<String> choicesJson,
  Value<int> answerIndex,
  Value<String> explanation,
  Value<String?> explanationSimple,
  Value<String> tagsJson,
  Value<String> status,
  Value<int> version,
  Value<int> rowid,
});

final class $QuestionsReferences
    extends BaseReferences<_$ContentDatabase, Questions, QuestionRow> {
  $QuestionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Topics _topicIdTable(_$ContentDatabase db) =>
      db.topics.createAlias('questions__topic_id__topics__id');

  $TopicsProcessedTableManager get topicId {
    final $_column = $_itemColumn<String>('topic_id')!;

    final manager = $TopicsTableManager(
      $_db,
      $_db.topics,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_topicIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<QuestionSources, List<QuestionSourceRow>>
  _questionSourcesRefsTable(_$ContentDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.questionSources,
        aliasName: 'questions__id__question_sources__question_id',
      );

  $QuestionSourcesProcessedTableManager get questionSourcesRefs {
    final manager = $QuestionSourcesTableManager(
      $_db,
      $_db.questionSources,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionSourcesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<HadithRefs, List<HadithRefRow>>
  _hadithRefsRefsTable(_$ContentDatabase db) => MultiTypedResultKey.fromTable(
    db.hadithRefs,
    aliasName: 'questions__id__hadith_refs__question_id',
  );

  $HadithRefsProcessedTableManager get hadithRefsRefs {
    final manager = $HadithRefsTableManager(
      $_db,
      $_db.hadithRefs,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_hadithRefsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<AyahRefs, List<AyahRefRow>> _ayahRefsRefsTable(
    _$ContentDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ayahRefs,
    aliasName: 'questions__id__ayah_refs__question_id',
  );

  $AyahRefsProcessedTableManager get ayahRefsRefs {
    final manager = $AyahRefsTableManager(
      $_db,
      $_db.ayahRefs,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ayahRefsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $QuestionsFilterComposer extends Composer<_$ContentDatabase, Questions> {
  $QuestionsFilterComposer({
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

  ColumnFilters<int> get levels => $composableBuilder(
    column: $table.levels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get choicesJson => $composableBuilder(
    column: $table.choicesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanationSimple => $composableBuilder(
    column: $table.explanationSimple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  $TopicsFilterComposer get topicId {
    final $TopicsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsFilterComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> questionSourcesRefs(
    Expression<bool> Function($QuestionSourcesFilterComposer f) f,
  ) {
    final $QuestionSourcesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionSources,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionSourcesFilterComposer(
            $db: $db,
            $table: $db.questionSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> hadithRefsRefs(
    Expression<bool> Function($HadithRefsFilterComposer f) f,
  ) {
    final $HadithRefsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.hadithRefs,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $HadithRefsFilterComposer(
            $db: $db,
            $table: $db.hadithRefs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ayahRefsRefs(
    Expression<bool> Function($AyahRefsFilterComposer f) f,
  ) {
    final $AyahRefsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahRefs,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AyahRefsFilterComposer(
            $db: $db,
            $table: $db.ayahRefs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $QuestionsOrderingComposer
    extends Composer<_$ContentDatabase, Questions> {
  $QuestionsOrderingComposer({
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

  ColumnOrderings<int> get levels => $composableBuilder(
    column: $table.levels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get choicesJson => $composableBuilder(
    column: $table.choicesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanationSimple => $composableBuilder(
    column: $table.explanationSimple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  $TopicsOrderingComposer get topicId {
    final $TopicsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsOrderingComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QuestionsAnnotationComposer
    extends Composer<_$ContentDatabase, Questions> {
  $QuestionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get levels =>
      $composableBuilder(column: $table.levels, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get choicesJson => $composableBuilder(
    column: $table.choicesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get answerIndex => $composableBuilder(
    column: $table.answerIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanationSimple => $composableBuilder(
    column: $table.explanationSimple,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  $TopicsAnnotationComposer get topicId {
    final $TopicsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.topicId,
      referencedTable: $db.topics,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TopicsAnnotationComposer(
            $db: $db,
            $table: $db.topics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> questionSourcesRefs<T extends Object>(
    Expression<T> Function($QuestionSourcesAnnotationComposer a) f,
  ) {
    final $QuestionSourcesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionSources,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionSourcesAnnotationComposer(
            $db: $db,
            $table: $db.questionSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> hadithRefsRefs<T extends Object>(
    Expression<T> Function($HadithRefsAnnotationComposer a) f,
  ) {
    final $HadithRefsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.hadithRefs,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $HadithRefsAnnotationComposer(
            $db: $db,
            $table: $db.hadithRefs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ayahRefsRefs<T extends Object>(
    Expression<T> Function($AyahRefsAnnotationComposer a) f,
  ) {
    final $AyahRefsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ayahRefs,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AyahRefsAnnotationComposer(
            $db: $db,
            $table: $db.ayahRefs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $QuestionsTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          Questions,
          QuestionRow,
          $QuestionsFilterComposer,
          $QuestionsOrderingComposer,
          $QuestionsAnnotationComposer,
          $QuestionsCreateCompanionBuilder,
          $QuestionsUpdateCompanionBuilder,
          (QuestionRow, $QuestionsReferences),
          QuestionRow,
          PrefetchHooks Function({
            bool topicId,
            bool questionSourcesRefs,
            bool hadithRefsRefs,
            bool ayahRefsRefs,
          })
        > {
  $QuestionsTableManager(_$ContentDatabase db, Questions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QuestionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QuestionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QuestionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<int> levels = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String> choicesJson = const Value.absent(),
                Value<int> answerIndex = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String?> explanationSimple = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion(
                id: id,
                topicId: topicId,
                levels: levels,
                difficulty: difficulty,
                text$: text$,
                choicesJson: choicesJson,
                answerIndex: answerIndex,
                explanation: explanation,
                explanationSimple: explanationSimple,
                tagsJson: tagsJson,
                status: status,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String topicId,
                required int levels,
                required String difficulty,
                required String text$,
                required String choicesJson,
                required int answerIndex,
                required String explanation,
                Value<String?> explanationSimple = const Value.absent(),
                required String tagsJson,
                required String status,
                required int version,
                Value<int> rowid = const Value.absent(),
              }) => QuestionsCompanion.insert(
                id: id,
                topicId: topicId,
                levels: levels,
                difficulty: difficulty,
                text$: text$,
                choicesJson: choicesJson,
                answerIndex: answerIndex,
                explanation: explanation,
                explanationSimple: explanationSimple,
                tagsJson: tagsJson,
                status: status,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Questions, QuestionRow>(table),
                  $QuestionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                topicId = false,
                questionSourcesRefs = false,
                hadithRefsRefs = false,
                ayahRefsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (questionSourcesRefs) db.questionSources,
                    if (hadithRefsRefs) db.hadithRefs,
                    if (ayahRefsRefs) db.ayahRefs,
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
                        if (topicId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.topicId,
                            referencedTable: $QuestionsReferences._topicIdTable(
                              db,
                            ),
                            referencedColumn: $QuestionsReferences
                                ._topicIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (questionSourcesRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionRow,
                          Questions,
                          QuestionSourceRow,
                          QuestionSources
                        >(
                          currentTable: table,
                          referencedTable: $QuestionsReferences
                              ._questionSourcesRefsTable(db),
                          managerFromTypedResult: (p0) => $QuestionsReferences(
                            db,
                            table,
                            p0,
                          ).questionSourcesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (hadithRefsRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionRow,
                          Questions,
                          HadithRefRow,
                          HadithRefs
                        >(
                          currentTable: table,
                          referencedTable: $QuestionsReferences
                              ._hadithRefsRefsTable(db),
                          managerFromTypedResult: (p0) => $QuestionsReferences(
                            db,
                            table,
                            p0,
                          ).hadithRefsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (ayahRefsRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionRow,
                          Questions,
                          AyahRefRow,
                          AyahRefs
                        >(
                          currentTable: table,
                          referencedTable: $QuestionsReferences
                              ._ayahRefsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $QuestionsReferences(db, table, p0).ayahRefsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $QuestionsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      Questions,
      QuestionRow,
      $QuestionsFilterComposer,
      $QuestionsOrderingComposer,
      $QuestionsAnnotationComposer,
      $QuestionsCreateCompanionBuilder,
      $QuestionsUpdateCompanionBuilder,
      (QuestionRow, $QuestionsReferences),
      QuestionRow,
      PrefetchHooks Function({
        bool topicId,
        bool questionSourcesRefs,
        bool hadithRefsRefs,
        bool ayahRefsRefs,
      })
    >;
typedef $SourcesCreateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> author,
  Value<String?> publisher,
  Value<int?> year,
  Value<String?> url,
  Value<String?> license,
});
typedef $SourcesUpdateCompanionBuilder = SourcesCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> author,
  Value<String?> publisher,
  Value<int?> year,
  Value<String?> url,
  Value<String?> license,
});

final class $SourcesReferences
    extends BaseReferences<_$ContentDatabase, Sources, SourceRow> {
  $SourcesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<QuestionSources, List<QuestionSourceRow>>
  _questionSourcesRefsTable(_$ContentDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.questionSources,
        aliasName: 'sources__id__question_sources__source_id',
      );

  $QuestionSourcesProcessedTableManager get questionSourcesRefs {
    final manager = $QuestionSourcesTableManager(
      $_db,
      $_db.questionSources,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionSourcesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $SourcesFilterComposer extends Composer<_$ContentDatabase, Sources> {
  $SourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> questionSourcesRefs(
    Expression<bool> Function($QuestionSourcesFilterComposer f) f,
  ) {
    final $QuestionSourcesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionSourcesFilterComposer(
            $db: $db,
            $table: $db.questionSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SourcesOrderingComposer extends Composer<_$ContentDatabase, Sources> {
  $SourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourcesAnnotationComposer extends Composer<_$ContentDatabase, Sources> {
  $SourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  Expression<T> questionSourcesRefs<T extends Object>(
    Expression<T> Function($QuestionSourcesAnnotationComposer a) f,
  ) {
    final $QuestionSourcesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionSources,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionSourcesAnnotationComposer(
            $db: $db,
            $table: $db.questionSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $SourcesTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          Sources,
          SourceRow,
          $SourcesFilterComposer,
          $SourcesOrderingComposer,
          $SourcesAnnotationComposer,
          $SourcesCreateCompanionBuilder,
          $SourcesUpdateCompanionBuilder,
          (SourceRow, $SourcesReferences),
          SourceRow,
          PrefetchHooks Function({bool questionSourcesRefs})
        > {
  $SourcesTableManager(_$ContentDatabase db, Sources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> license = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                title: title,
                author: author,
                publisher: publisher,
                year: year,
                url: url,
                license: license,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<String?> author = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> license = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                title: title,
                author: author,
                publisher: publisher,
                year: year,
                url: url,
                license: license,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sources, SourceRow>(table),
                  $SourcesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionSourcesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (questionSourcesRefs) db.questionSources,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (questionSourcesRefs)
                    await $_getPrefetchedDataByColumns<
                      SourceRow,
                      Sources,
                      QuestionSourceRow,
                      QuestionSources
                    >(
                      currentTable: table,
                      referencedTable: $SourcesReferences
                          ._questionSourcesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $SourcesReferences(db, table, p0).questionSourcesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'source_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $SourcesProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      Sources,
      SourceRow,
      $SourcesFilterComposer,
      $SourcesOrderingComposer,
      $SourcesAnnotationComposer,
      $SourcesCreateCompanionBuilder,
      $SourcesUpdateCompanionBuilder,
      (SourceRow, $SourcesReferences),
      SourceRow,
      PrefetchHooks Function({bool questionSourcesRefs})
    >;
typedef $QuestionSourcesCreateCompanionBuilder =
    QuestionSourcesCompanion Function({
      required String questionId,
      required int sourceId,
      required int sortOrder,
      Value<String?> locator,
      Value<int> rowid,
    });
typedef $QuestionSourcesUpdateCompanionBuilder =
    QuestionSourcesCompanion Function({
      Value<String> questionId,
      Value<int> sourceId,
      Value<int> sortOrder,
      Value<String?> locator,
      Value<int> rowid,
    });

final class $QuestionSourcesReferences
    extends
        BaseReferences<_$ContentDatabase, QuestionSources, QuestionSourceRow> {
  $QuestionSourcesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Questions _questionIdTable(_$ContentDatabase db) =>
      db.questions.createAlias('question_sources__question_id__questions__id');

  $QuestionsProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $QuestionsTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Sources _sourceIdTable(_$ContentDatabase db) =>
      db.sources.createAlias('question_sources__source_id__sources__id');

  $SourcesProcessedTableManager get sourceId {
    final $_column = $_itemColumn<int>('source_id')!;

    final manager = $SourcesTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $QuestionSourcesFilterComposer
    extends Composer<_$ContentDatabase, QuestionSources> {
  $QuestionSourcesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnFilters(column),
  );

  $QuestionsFilterComposer get questionId {
    final $QuestionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $SourcesFilterComposer get sourceId {
    final $SourcesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SourcesFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QuestionSourcesOrderingComposer
    extends Composer<_$ContentDatabase, QuestionSources> {
  $QuestionSourcesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locator => $composableBuilder(
    column: $table.locator,
    builder: (column) => ColumnOrderings(column),
  );

  $QuestionsOrderingComposer get questionId {
    final $QuestionsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $SourcesOrderingComposer get sourceId {
    final $SourcesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SourcesOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QuestionSourcesAnnotationComposer
    extends Composer<_$ContentDatabase, QuestionSources> {
  $QuestionSourcesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get locator =>
      $composableBuilder(column: $table.locator, builder: (column) => column);

  $QuestionsAnnotationComposer get questionId {
    final $QuestionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $SourcesAnnotationComposer get sourceId {
    final $SourcesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SourcesAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $QuestionSourcesTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          QuestionSources,
          QuestionSourceRow,
          $QuestionSourcesFilterComposer,
          $QuestionSourcesOrderingComposer,
          $QuestionSourcesAnnotationComposer,
          $QuestionSourcesCreateCompanionBuilder,
          $QuestionSourcesUpdateCompanionBuilder,
          (QuestionSourceRow, $QuestionSourcesReferences),
          QuestionSourceRow,
          PrefetchHooks Function({bool questionId, bool sourceId})
        > {
  $QuestionSourcesTableManager(_$ContentDatabase db, QuestionSources table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QuestionSourcesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QuestionSourcesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QuestionSourcesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<int> sourceId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> locator = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSourcesCompanion(
                questionId: questionId,
                sourceId: sourceId,
                sortOrder: sortOrder,
                locator: locator,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required int sourceId,
                required int sortOrder,
                Value<String?> locator = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSourcesCompanion.insert(
                questionId: questionId,
                sourceId: sourceId,
                sortOrder: sortOrder,
                locator: locator,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<QuestionSources, QuestionSourceRow>(table),
                  $QuestionSourcesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false, sourceId = false}) {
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
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $QuestionSourcesReferences
                            ._questionIdTable(db),
                        referencedColumn: $QuestionSourcesReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $QuestionSourcesReferences
                            ._sourceIdTable(db),
                        referencedColumn: $QuestionSourcesReferences
                            ._sourceIdTable(db)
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

typedef $QuestionSourcesProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      QuestionSources,
      QuestionSourceRow,
      $QuestionSourcesFilterComposer,
      $QuestionSourcesOrderingComposer,
      $QuestionSourcesAnnotationComposer,
      $QuestionSourcesCreateCompanionBuilder,
      $QuestionSourcesUpdateCompanionBuilder,
      (QuestionSourceRow, $QuestionSourcesReferences),
      QuestionSourceRow,
      PrefetchHooks Function({bool questionId, bool sourceId})
    >;
typedef $HadithRefsCreateCompanionBuilder = HadithRefsCompanion Function({
  required String questionId,
  required String collection,
  required String number,
  required String numbering,
  required String grade,
  required String grader,
  required String translationSource,
  Value<int> rowid,
});
typedef $HadithRefsUpdateCompanionBuilder = HadithRefsCompanion Function({
  Value<String> questionId,
  Value<String> collection,
  Value<String> number,
  Value<String> numbering,
  Value<String> grade,
  Value<String> grader,
  Value<String> translationSource,
  Value<int> rowid,
});

final class $HadithRefsReferences
    extends BaseReferences<_$ContentDatabase, HadithRefs, HadithRefRow> {
  $HadithRefsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Questions _questionIdTable(_$ContentDatabase db) =>
      db.questions.createAlias('hadith_refs__question_id__questions__id');

  $QuestionsProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $QuestionsTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $HadithRefsFilterComposer
    extends Composer<_$ContentDatabase, HadithRefs> {
  $HadithRefsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numbering => $composableBuilder(
    column: $table.numbering,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grader => $composableBuilder(
    column: $table.grader,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => ColumnFilters(column),
  );

  $QuestionsFilterComposer get questionId {
    final $QuestionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $HadithRefsOrderingComposer
    extends Composer<_$ContentDatabase, HadithRefs> {
  $HadithRefsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numbering => $composableBuilder(
    column: $table.numbering,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grader => $composableBuilder(
    column: $table.grader,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => ColumnOrderings(column),
  );

  $QuestionsOrderingComposer get questionId {
    final $QuestionsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $HadithRefsAnnotationComposer
    extends Composer<_$ContentDatabase, HadithRefs> {
  $HadithRefsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get numbering =>
      $composableBuilder(column: $table.numbering, builder: (column) => column);

  GeneratedColumn<String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get grader =>
      $composableBuilder(column: $table.grader, builder: (column) => column);

  GeneratedColumn<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => column,
  );

  $QuestionsAnnotationComposer get questionId {
    final $QuestionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $HadithRefsTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          HadithRefs,
          HadithRefRow,
          $HadithRefsFilterComposer,
          $HadithRefsOrderingComposer,
          $HadithRefsAnnotationComposer,
          $HadithRefsCreateCompanionBuilder,
          $HadithRefsUpdateCompanionBuilder,
          (HadithRefRow, $HadithRefsReferences),
          HadithRefRow,
          PrefetchHooks Function({bool questionId})
        > {
  $HadithRefsTableManager(_$ContentDatabase db, HadithRefs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $HadithRefsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $HadithRefsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $HadithRefsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> numbering = const Value.absent(),
                Value<String> grade = const Value.absent(),
                Value<String> grader = const Value.absent(),
                Value<String> translationSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HadithRefsCompanion(
                questionId: questionId,
                collection: collection,
                number: number,
                numbering: numbering,
                grade: grade,
                grader: grader,
                translationSource: translationSource,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required String collection,
                required String number,
                required String numbering,
                required String grade,
                required String grader,
                required String translationSource,
                Value<int> rowid = const Value.absent(),
              }) => HadithRefsCompanion.insert(
                questionId: questionId,
                collection: collection,
                number: number,
                numbering: numbering,
                grade: grade,
                grader: grader,
                translationSource: translationSource,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<HadithRefs, HadithRefRow>(table),
                  $HadithRefsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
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
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $HadithRefsReferences._questionIdTable(
                          db,
                        ),
                        referencedColumn: $HadithRefsReferences
                            ._questionIdTable(db)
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

typedef $HadithRefsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      HadithRefs,
      HadithRefRow,
      $HadithRefsFilterComposer,
      $HadithRefsOrderingComposer,
      $HadithRefsAnnotationComposer,
      $HadithRefsCreateCompanionBuilder,
      $HadithRefsUpdateCompanionBuilder,
      (HadithRefRow, $HadithRefsReferences),
      HadithRefRow,
      PrefetchHooks Function({bool questionId})
    >;
typedef $AyahRefsCreateCompanionBuilder = AyahRefsCompanion Function({
  required String questionId,
  required String surah,
  required String ayah,
  required String translationSource,
  Value<int> rowid,
});
typedef $AyahRefsUpdateCompanionBuilder = AyahRefsCompanion Function({
  Value<String> questionId,
  Value<String> surah,
  Value<String> ayah,
  Value<String> translationSource,
  Value<int> rowid,
});

final class $AyahRefsReferences
    extends BaseReferences<_$ContentDatabase, AyahRefs, AyahRefRow> {
  $AyahRefsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Questions _questionIdTable(_$ContentDatabase db) =>
      db.questions.createAlias('ayah_refs__question_id__questions__id');

  $QuestionsProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $QuestionsTableManager(
      $_db,
      $_db.questions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AyahRefsFilterComposer extends Composer<_$ContentDatabase, AyahRefs> {
  $AyahRefsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => ColumnFilters(column),
  );

  $QuestionsFilterComposer get questionId {
    final $QuestionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsFilterComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AyahRefsOrderingComposer extends Composer<_$ContentDatabase, AyahRefs> {
  $AyahRefsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => ColumnOrderings(column),
  );

  $QuestionsOrderingComposer get questionId {
    final $QuestionsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsOrderingComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AyahRefsAnnotationComposer
    extends Composer<_$ContentDatabase, AyahRefs> {
  $AyahRefsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<String> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get translationSource => $composableBuilder(
    column: $table.translationSource,
    builder: (column) => column,
  );

  $QuestionsAnnotationComposer get questionId {
    final $QuestionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $QuestionsAnnotationComposer(
            $db: $db,
            $table: $db.questions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AyahRefsTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          AyahRefs,
          AyahRefRow,
          $AyahRefsFilterComposer,
          $AyahRefsOrderingComposer,
          $AyahRefsAnnotationComposer,
          $AyahRefsCreateCompanionBuilder,
          $AyahRefsUpdateCompanionBuilder,
          (AyahRefRow, $AyahRefsReferences),
          AyahRefRow,
          PrefetchHooks Function({bool questionId})
        > {
  $AyahRefsTableManager(_$ContentDatabase db, AyahRefs table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AyahRefsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AyahRefsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AyahRefsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<String> surah = const Value.absent(),
                Value<String> ayah = const Value.absent(),
                Value<String> translationSource = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyahRefsCompanion(
                questionId: questionId,
                surah: surah,
                ayah: ayah,
                translationSource: translationSource,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required String surah,
                required String ayah,
                required String translationSource,
                Value<int> rowid = const Value.absent(),
              }) => AyahRefsCompanion.insert(
                questionId: questionId,
                surah: surah,
                ayah: ayah,
                translationSource: translationSource,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AyahRefs, AyahRefRow>(table),
                  $AyahRefsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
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
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $AyahRefsReferences._questionIdTable(
                          db,
                        ),
                        referencedColumn: $AyahRefsReferences
                            ._questionIdTable(db)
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

typedef $AyahRefsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      AyahRefs,
      AyahRefRow,
      $AyahRefsFilterComposer,
      $AyahRefsOrderingComposer,
      $AyahRefsAnnotationComposer,
      $AyahRefsCreateCompanionBuilder,
      $AyahRefsUpdateCompanionBuilder,
      (AyahRefRow, $AyahRefsReferences),
      AyahRefRow,
      PrefetchHooks Function({bool questionId})
    >;
typedef $QuestionsFtsCreateCompanionBuilder = QuestionsFtsCompanion Function({
  required String questionId,
  required String text$,
  required String topicName,
  Value<int> rowid,
});
typedef $QuestionsFtsUpdateCompanionBuilder = QuestionsFtsCompanion Function({
  Value<String> questionId,
  Value<String> text$,
  Value<String> topicName,
  Value<int> rowid,
});

class $QuestionsFtsFilterComposer
    extends Composer<_$ContentDatabase, QuestionsFts> {
  $QuestionsFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicName => $composableBuilder(
    column: $table.topicName,
    builder: (column) => ColumnFilters(column),
  );
}

class $QuestionsFtsOrderingComposer
    extends Composer<_$ContentDatabase, QuestionsFts> {
  $QuestionsFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicName => $composableBuilder(
    column: $table.topicName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $QuestionsFtsAnnotationComposer
    extends Composer<_$ContentDatabase, QuestionsFts> {
  $QuestionsFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get topicName =>
      $composableBuilder(column: $table.topicName, builder: (column) => column);
}

class $QuestionsFtsTableManager
    extends
        RootTableManager<
          _$ContentDatabase,
          QuestionsFts,
          QuestionsFt,
          $QuestionsFtsFilterComposer,
          $QuestionsFtsOrderingComposer,
          $QuestionsFtsAnnotationComposer,
          $QuestionsFtsCreateCompanionBuilder,
          $QuestionsFtsUpdateCompanionBuilder,
          (
            QuestionsFt,
            BaseReferences<_$ContentDatabase, QuestionsFts, QuestionsFt>,
          ),
          QuestionsFt,
          PrefetchHooks Function()
        > {
  $QuestionsFtsTableManager(_$ContentDatabase db, QuestionsFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QuestionsFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QuestionsFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QuestionsFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String> topicName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsFtsCompanion(
                questionId: questionId,
                text$: text$,
                topicName: topicName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required String text$,
                required String topicName,
                Value<int> rowid = const Value.absent(),
              }) => QuestionsFtsCompanion.insert(
                questionId: questionId,
                text$: text$,
                topicName: topicName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<QuestionsFts, QuestionsFt>(table),
                  BaseReferences<_$ContentDatabase, QuestionsFts, QuestionsFt>(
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

typedef $QuestionsFtsProcessedTableManager =
    ProcessedTableManager<
      _$ContentDatabase,
      QuestionsFts,
      QuestionsFt,
      $QuestionsFtsFilterComposer,
      $QuestionsFtsOrderingComposer,
      $QuestionsFtsAnnotationComposer,
      $QuestionsFtsCreateCompanionBuilder,
      $QuestionsFtsUpdateCompanionBuilder,
      (
        QuestionsFt,
        BaseReferences<_$ContentDatabase, QuestionsFts, QuestionsFt>,
      ),
      QuestionsFt,
      PrefetchHooks Function()
    >;

class $ContentDatabaseManager {
  final _$ContentDatabase _db;
  $ContentDatabaseManager(this._db);
  $PackMetaTableManager get packMeta =>
      $PackMetaTableManager(_db, _db.packMeta);
  $TopicsTableManager get topics => $TopicsTableManager(_db, _db.topics);
  $TopicAliasesTableManager get topicAliases =>
      $TopicAliasesTableManager(_db, _db.topicAliases);
  $QuestionsTableManager get questions =>
      $QuestionsTableManager(_db, _db.questions);
  $SourcesTableManager get sources => $SourcesTableManager(_db, _db.sources);
  $QuestionSourcesTableManager get questionSources =>
      $QuestionSourcesTableManager(_db, _db.questionSources);
  $HadithRefsTableManager get hadithRefs =>
      $HadithRefsTableManager(_db, _db.hadithRefs);
  $AyahRefsTableManager get ayahRefs =>
      $AyahRefsTableManager(_db, _db.ayahRefs);
  $QuestionsFtsTableManager get questionsFts =>
      $QuestionsFtsTableManager(_db, _db.questionsFts);
}
