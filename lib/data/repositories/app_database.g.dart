// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _flavorNameMeta = const VerificationMeta(
    'flavorName',
  );
  @override
  late final GeneratedColumn<String> flavorName = GeneratedColumn<String>(
    'flavor_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, double>, String>
  ratios = GeneratedColumn<String>(
    'ratios',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, double>>($RecipesTable.$converterratios);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    flavorName,
    ratios,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('flavor_name')) {
      context.handle(
        _flavorNameMeta,
        flavorName.isAcceptableOrUnknown(data['flavor_name']!, _flavorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_flavorNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      flavorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_name'],
      )!,
      ratios: $RecipesTable.$converterratios.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ratios'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, double>, String> $converterratios =
      const MapConverter();
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final int id;
  final String flavorName;
  final Map<String, double> ratios;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Recipe({
    required this.id,
    required this.flavorName,
    required this.ratios,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['flavor_name'] = Variable<String>(flavorName);
    {
      map['ratios'] = Variable<String>(
        $RecipesTable.$converterratios.toSql(ratios),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      flavorName: Value(flavorName),
      ratios: Value(ratios),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      id: serializer.fromJson<int>(json['id']),
      flavorName: serializer.fromJson<String>(json['flavorName']),
      ratios: serializer.fromJson<Map<String, double>>(json['ratios']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'flavorName': serializer.toJson<String>(flavorName),
      'ratios': serializer.toJson<Map<String, double>>(ratios),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Recipe copyWith({
    int? id,
    String? flavorName,
    Map<String, double>? ratios,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Recipe(
    id: id ?? this.id,
    flavorName: flavorName ?? this.flavorName,
    ratios: ratios ?? this.ratios,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      id: data.id.present ? data.id.value : this.id,
      flavorName: data.flavorName.present
          ? data.flavorName.value
          : this.flavorName,
      ratios: data.ratios.present ? data.ratios.value : this.ratios,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('id: $id, ')
          ..write('flavorName: $flavorName, ')
          ..write('ratios: $ratios, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, flavorName, ratios, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.id == this.id &&
          other.flavorName == this.flavorName &&
          other.ratios == this.ratios &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<int> id;
  final Value<String> flavorName;
  final Value<Map<String, double>> ratios;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.flavorName = const Value.absent(),
    this.ratios = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.id = const Value.absent(),
    required String flavorName,
    this.ratios = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : flavorName = Value(flavorName);
  static Insertable<Recipe> custom({
    Expression<int>? id,
    Expression<String>? flavorName,
    Expression<String>? ratios,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (flavorName != null) 'flavor_name': flavorName,
      if (ratios != null) 'ratios': ratios,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RecipesCompanion copyWith({
    Value<int>? id,
    Value<String>? flavorName,
    Value<Map<String, double>>? ratios,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      flavorName: flavorName ?? this.flavorName,
      ratios: ratios ?? this.ratios,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (flavorName.present) {
      map['flavor_name'] = Variable<String>(flavorName.value);
    }
    if (ratios.present) {
      map['ratios'] = Variable<String>(
        $RecipesTable.$converterratios.toSql(ratios.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('flavorName: $flavorName, ')
          ..write('ratios: $ratios, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BatchesTable extends Batches with TableInfo<$BatchesTable, Batche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _flavorNameMeta = const VerificationMeta(
    'flavorName',
  );
  @override
  late final GeneratedColumn<String> flavorName = GeneratedColumn<String>(
    'flavor_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _mainFruitVolumeMeta = const VerificationMeta(
    'mainFruitVolume',
  );
  @override
  late final GeneratedColumn<double> mainFruitVolume = GeneratedColumn<double>(
    'main_fruit_volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, double>, String>
  volumesUsed = GeneratedColumn<String>(
    'volumes_used',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, double>>($BatchesTable.$convertervolumesUsed);
  static const VerificationMeta _wasAppliedToMasterMeta =
      const VerificationMeta('wasAppliedToMaster');
  @override
  late final GeneratedColumn<bool> wasAppliedToMaster = GeneratedColumn<bool>(
    'was_applied_to_master',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("was_applied_to_master" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    flavorName,
    date,
    mainFruitVolume,
    volumesUsed,
    wasAppliedToMaster,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Batche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('flavor_name')) {
      context.handle(
        _flavorNameMeta,
        flavorName.isAcceptableOrUnknown(data['flavor_name']!, _flavorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_flavorNameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('main_fruit_volume')) {
      context.handle(
        _mainFruitVolumeMeta,
        mainFruitVolume.isAcceptableOrUnknown(
          data['main_fruit_volume']!,
          _mainFruitVolumeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mainFruitVolumeMeta);
    }
    if (data.containsKey('was_applied_to_master')) {
      context.handle(
        _wasAppliedToMasterMeta,
        wasAppliedToMaster.isAcceptableOrUnknown(
          data['was_applied_to_master']!,
          _wasAppliedToMasterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Batche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Batche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      flavorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavor_name'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      mainFruitVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}main_fruit_volume'],
      )!,
      volumesUsed: $BatchesTable.$convertervolumesUsed.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}volumes_used'],
        )!,
      ),
      wasAppliedToMaster: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}was_applied_to_master'],
      )!,
    );
  }

  @override
  $BatchesTable createAlias(String alias) {
    return $BatchesTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, double>, String> $convertervolumesUsed =
      const MapConverter();
}

class Batche extends DataClass implements Insertable<Batche> {
  final int id;
  final String flavorName;
  final DateTime date;
  final double mainFruitVolume;
  final Map<String, double> volumesUsed;
  final bool wasAppliedToMaster;
  const Batche({
    required this.id,
    required this.flavorName,
    required this.date,
    required this.mainFruitVolume,
    required this.volumesUsed,
    required this.wasAppliedToMaster,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['flavor_name'] = Variable<String>(flavorName);
    map['date'] = Variable<DateTime>(date);
    map['main_fruit_volume'] = Variable<double>(mainFruitVolume);
    {
      map['volumes_used'] = Variable<String>(
        $BatchesTable.$convertervolumesUsed.toSql(volumesUsed),
      );
    }
    map['was_applied_to_master'] = Variable<bool>(wasAppliedToMaster);
    return map;
  }

  BatchesCompanion toCompanion(bool nullToAbsent) {
    return BatchesCompanion(
      id: Value(id),
      flavorName: Value(flavorName),
      date: Value(date),
      mainFruitVolume: Value(mainFruitVolume),
      volumesUsed: Value(volumesUsed),
      wasAppliedToMaster: Value(wasAppliedToMaster),
    );
  }

  factory Batche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Batche(
      id: serializer.fromJson<int>(json['id']),
      flavorName: serializer.fromJson<String>(json['flavorName']),
      date: serializer.fromJson<DateTime>(json['date']),
      mainFruitVolume: serializer.fromJson<double>(json['mainFruitVolume']),
      volumesUsed: serializer.fromJson<Map<String, double>>(
        json['volumesUsed'],
      ),
      wasAppliedToMaster: serializer.fromJson<bool>(json['wasAppliedToMaster']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'flavorName': serializer.toJson<String>(flavorName),
      'date': serializer.toJson<DateTime>(date),
      'mainFruitVolume': serializer.toJson<double>(mainFruitVolume),
      'volumesUsed': serializer.toJson<Map<String, double>>(volumesUsed),
      'wasAppliedToMaster': serializer.toJson<bool>(wasAppliedToMaster),
    };
  }

  Batche copyWith({
    int? id,
    String? flavorName,
    DateTime? date,
    double? mainFruitVolume,
    Map<String, double>? volumesUsed,
    bool? wasAppliedToMaster,
  }) => Batche(
    id: id ?? this.id,
    flavorName: flavorName ?? this.flavorName,
    date: date ?? this.date,
    mainFruitVolume: mainFruitVolume ?? this.mainFruitVolume,
    volumesUsed: volumesUsed ?? this.volumesUsed,
    wasAppliedToMaster: wasAppliedToMaster ?? this.wasAppliedToMaster,
  );
  Batche copyWithCompanion(BatchesCompanion data) {
    return Batche(
      id: data.id.present ? data.id.value : this.id,
      flavorName: data.flavorName.present
          ? data.flavorName.value
          : this.flavorName,
      date: data.date.present ? data.date.value : this.date,
      mainFruitVolume: data.mainFruitVolume.present
          ? data.mainFruitVolume.value
          : this.mainFruitVolume,
      volumesUsed: data.volumesUsed.present
          ? data.volumesUsed.value
          : this.volumesUsed,
      wasAppliedToMaster: data.wasAppliedToMaster.present
          ? data.wasAppliedToMaster.value
          : this.wasAppliedToMaster,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Batche(')
          ..write('id: $id, ')
          ..write('flavorName: $flavorName, ')
          ..write('date: $date, ')
          ..write('mainFruitVolume: $mainFruitVolume, ')
          ..write('volumesUsed: $volumesUsed, ')
          ..write('wasAppliedToMaster: $wasAppliedToMaster')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    flavorName,
    date,
    mainFruitVolume,
    volumesUsed,
    wasAppliedToMaster,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Batche &&
          other.id == this.id &&
          other.flavorName == this.flavorName &&
          other.date == this.date &&
          other.mainFruitVolume == this.mainFruitVolume &&
          other.volumesUsed == this.volumesUsed &&
          other.wasAppliedToMaster == this.wasAppliedToMaster);
}

class BatchesCompanion extends UpdateCompanion<Batche> {
  final Value<int> id;
  final Value<String> flavorName;
  final Value<DateTime> date;
  final Value<double> mainFruitVolume;
  final Value<Map<String, double>> volumesUsed;
  final Value<bool> wasAppliedToMaster;
  const BatchesCompanion({
    this.id = const Value.absent(),
    this.flavorName = const Value.absent(),
    this.date = const Value.absent(),
    this.mainFruitVolume = const Value.absent(),
    this.volumesUsed = const Value.absent(),
    this.wasAppliedToMaster = const Value.absent(),
  });
  BatchesCompanion.insert({
    this.id = const Value.absent(),
    required String flavorName,
    this.date = const Value.absent(),
    required double mainFruitVolume,
    this.volumesUsed = const Value.absent(),
    this.wasAppliedToMaster = const Value.absent(),
  }) : flavorName = Value(flavorName),
       mainFruitVolume = Value(mainFruitVolume);
  static Insertable<Batche> custom({
    Expression<int>? id,
    Expression<String>? flavorName,
    Expression<DateTime>? date,
    Expression<double>? mainFruitVolume,
    Expression<String>? volumesUsed,
    Expression<bool>? wasAppliedToMaster,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (flavorName != null) 'flavor_name': flavorName,
      if (date != null) 'date': date,
      if (mainFruitVolume != null) 'main_fruit_volume': mainFruitVolume,
      if (volumesUsed != null) 'volumes_used': volumesUsed,
      if (wasAppliedToMaster != null)
        'was_applied_to_master': wasAppliedToMaster,
    });
  }

  BatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? flavorName,
    Value<DateTime>? date,
    Value<double>? mainFruitVolume,
    Value<Map<String, double>>? volumesUsed,
    Value<bool>? wasAppliedToMaster,
  }) {
    return BatchesCompanion(
      id: id ?? this.id,
      flavorName: flavorName ?? this.flavorName,
      date: date ?? this.date,
      mainFruitVolume: mainFruitVolume ?? this.mainFruitVolume,
      volumesUsed: volumesUsed ?? this.volumesUsed,
      wasAppliedToMaster: wasAppliedToMaster ?? this.wasAppliedToMaster,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (flavorName.present) {
      map['flavor_name'] = Variable<String>(flavorName.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (mainFruitVolume.present) {
      map['main_fruit_volume'] = Variable<double>(mainFruitVolume.value);
    }
    if (volumesUsed.present) {
      map['volumes_used'] = Variable<String>(
        $BatchesTable.$convertervolumesUsed.toSql(volumesUsed.value),
      );
    }
    if (wasAppliedToMaster.present) {
      map['was_applied_to_master'] = Variable<bool>(wasAppliedToMaster.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BatchesCompanion(')
          ..write('id: $id, ')
          ..write('flavorName: $flavorName, ')
          ..write('date: $date, ')
          ..write('mainFruitVolume: $mainFruitVolume, ')
          ..write('volumesUsed: $volumesUsed, ')
          ..write('wasAppliedToMaster: $wasAppliedToMaster')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $BatchesTable batches = $BatchesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [recipes, batches];
}

typedef $$RecipesTableCreateCompanionBuilder =
    RecipesCompanion Function({
      Value<int> id,
      required String flavorName,
      Value<Map<String, double>> ratios,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$RecipesTableUpdateCompanionBuilder =
    RecipesCompanion Function({
      Value<int> id,
      Value<String> flavorName,
      Value<Map<String, double>> ratios,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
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

  ColumnFilters<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, double>,
    Map<String, double>,
    String
  >
  get ratios => $composableBuilder(
    column: $table.ratios,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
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

  ColumnOrderings<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ratios => $composableBuilder(
    column: $table.ratios,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, double>, String> get ratios =>
      $composableBuilder(column: $table.ratios, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          Recipe,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (Recipe, BaseReferences<_$AppDatabase, $RecipesTable, Recipe>),
          Recipe,
          PrefetchHooks Function()
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> flavorName = const Value.absent(),
                Value<Map<String, double>> ratios = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RecipesCompanion(
                id: id,
                flavorName: flavorName,
                ratios: ratios,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String flavorName,
                Value<Map<String, double>> ratios = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RecipesCompanion.insert(
                id: id,
                flavorName: flavorName,
                ratios: ratios,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      Recipe,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (Recipe, BaseReferences<_$AppDatabase, $RecipesTable, Recipe>),
      Recipe,
      PrefetchHooks Function()
    >;
typedef $$BatchesTableCreateCompanionBuilder =
    BatchesCompanion Function({
      Value<int> id,
      required String flavorName,
      Value<DateTime> date,
      required double mainFruitVolume,
      Value<Map<String, double>> volumesUsed,
      Value<bool> wasAppliedToMaster,
    });
typedef $$BatchesTableUpdateCompanionBuilder =
    BatchesCompanion Function({
      Value<int> id,
      Value<String> flavorName,
      Value<DateTime> date,
      Value<double> mainFruitVolume,
      Value<Map<String, double>> volumesUsed,
      Value<bool> wasAppliedToMaster,
    });

class $$BatchesTableFilterComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableFilterComposer({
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

  ColumnFilters<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mainFruitVolume => $composableBuilder(
    column: $table.mainFruitVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, double>,
    Map<String, double>,
    String
  >
  get volumesUsed => $composableBuilder(
    column: $table.volumesUsed,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get wasAppliedToMaster => $composableBuilder(
    column: $table.wasAppliedToMaster,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableOrderingComposer({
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

  ColumnOrderings<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mainFruitVolume => $composableBuilder(
    column: $table.mainFruitVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get volumesUsed => $composableBuilder(
    column: $table.volumesUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wasAppliedToMaster => $composableBuilder(
    column: $table.wasAppliedToMaster,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BatchesTable> {
  $$BatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get flavorName => $composableBuilder(
    column: $table.flavorName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get mainFruitVolume => $composableBuilder(
    column: $table.mainFruitVolume,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<String, double>, String>
  get volumesUsed => $composableBuilder(
    column: $table.volumesUsed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wasAppliedToMaster => $composableBuilder(
    column: $table.wasAppliedToMaster,
    builder: (column) => column,
  );
}

class $$BatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BatchesTable,
          Batche,
          $$BatchesTableFilterComposer,
          $$BatchesTableOrderingComposer,
          $$BatchesTableAnnotationComposer,
          $$BatchesTableCreateCompanionBuilder,
          $$BatchesTableUpdateCompanionBuilder,
          (Batche, BaseReferences<_$AppDatabase, $BatchesTable, Batche>),
          Batche,
          PrefetchHooks Function()
        > {
  $$BatchesTableTableManager(_$AppDatabase db, $BatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> flavorName = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> mainFruitVolume = const Value.absent(),
                Value<Map<String, double>> volumesUsed = const Value.absent(),
                Value<bool> wasAppliedToMaster = const Value.absent(),
              }) => BatchesCompanion(
                id: id,
                flavorName: flavorName,
                date: date,
                mainFruitVolume: mainFruitVolume,
                volumesUsed: volumesUsed,
                wasAppliedToMaster: wasAppliedToMaster,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String flavorName,
                Value<DateTime> date = const Value.absent(),
                required double mainFruitVolume,
                Value<Map<String, double>> volumesUsed = const Value.absent(),
                Value<bool> wasAppliedToMaster = const Value.absent(),
              }) => BatchesCompanion.insert(
                id: id,
                flavorName: flavorName,
                date: date,
                mainFruitVolume: mainFruitVolume,
                volumesUsed: volumesUsed,
                wasAppliedToMaster: wasAppliedToMaster,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BatchesTable,
      Batche,
      $$BatchesTableFilterComposer,
      $$BatchesTableOrderingComposer,
      $$BatchesTableAnnotationComposer,
      $$BatchesTableCreateCompanionBuilder,
      $$BatchesTableUpdateCompanionBuilder,
      (Batche, BaseReferences<_$AppDatabase, $BatchesTable, Batche>),
      Batche,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$BatchesTableTableManager get batches =>
      $$BatchesTableTableManager(_db, _db.batches);
}
