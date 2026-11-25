// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ComponentsTable extends Components
    with TableInfo<$ComponentsTable, Component> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComponentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manufacturerMeta = const VerificationMeta(
    'manufacturer',
  );
  @override
  late final GeneratedColumn<String> manufacturer = GeneratedColumn<String>(
    'manufacturer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownershipStatusMeta = const VerificationMeta(
    'ownershipStatus',
  );
  @override
  late final GeneratedColumn<String> ownershipStatus = GeneratedColumn<String>(
    'ownership_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('user-owned'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    manufacturer,
    category,
    ownershipStatus,
    quantity,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'components';
  @override
  VerificationContext validateIntegrity(
    Insertable<Component> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('manufacturer')) {
      context.handle(
        _manufacturerMeta,
        manufacturer.isAcceptableOrUnknown(
          data['manufacturer']!,
          _manufacturerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manufacturerMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('ownership_status')) {
      context.handle(
        _ownershipStatusMeta,
        ownershipStatus.isAcceptableOrUnknown(
          data['ownership_status']!,
          _ownershipStatusMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Component map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Component(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      manufacturer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manufacturer'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      ownershipStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ownership_status'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ComponentsTable createAlias(String alias) {
    return $ComponentsTable(attachedDatabase, alias);
  }
}

class Component extends DataClass implements Insertable<Component> {
  final int id;
  final String name;
  final String manufacturer;
  final String category;
  final String ownershipStatus;
  final int quantity;
  final DateTime createdAt;
  const Component({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.category,
    required this.ownershipStatus,
    required this.quantity,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['manufacturer'] = Variable<String>(manufacturer);
    map['category'] = Variable<String>(category);
    map['ownership_status'] = Variable<String>(ownershipStatus);
    map['quantity'] = Variable<int>(quantity);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ComponentsCompanion toCompanion(bool nullToAbsent) {
    return ComponentsCompanion(
      id: Value(id),
      name: Value(name),
      manufacturer: Value(manufacturer),
      category: Value(category),
      ownershipStatus: Value(ownershipStatus),
      quantity: Value(quantity),
      createdAt: Value(createdAt),
    );
  }

  factory Component.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Component(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      manufacturer: serializer.fromJson<String>(json['manufacturer']),
      category: serializer.fromJson<String>(json['category']),
      ownershipStatus: serializer.fromJson<String>(json['ownershipStatus']),
      quantity: serializer.fromJson<int>(json['quantity']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'manufacturer': serializer.toJson<String>(manufacturer),
      'category': serializer.toJson<String>(category),
      'ownershipStatus': serializer.toJson<String>(ownershipStatus),
      'quantity': serializer.toJson<int>(quantity),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Component copyWith({
    int? id,
    String? name,
    String? manufacturer,
    String? category,
    String? ownershipStatus,
    int? quantity,
    DateTime? createdAt,
  }) => Component(
    id: id ?? this.id,
    name: name ?? this.name,
    manufacturer: manufacturer ?? this.manufacturer,
    category: category ?? this.category,
    ownershipStatus: ownershipStatus ?? this.ownershipStatus,
    quantity: quantity ?? this.quantity,
    createdAt: createdAt ?? this.createdAt,
  );
  Component copyWithCompanion(ComponentsCompanion data) {
    return Component(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      manufacturer: data.manufacturer.present
          ? data.manufacturer.value
          : this.manufacturer,
      category: data.category.present ? data.category.value : this.category,
      ownershipStatus: data.ownershipStatus.present
          ? data.ownershipStatus.value
          : this.ownershipStatus,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Component(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('category: $category, ')
          ..write('ownershipStatus: $ownershipStatus, ')
          ..write('quantity: $quantity, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    manufacturer,
    category,
    ownershipStatus,
    quantity,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Component &&
          other.id == this.id &&
          other.name == this.name &&
          other.manufacturer == this.manufacturer &&
          other.category == this.category &&
          other.ownershipStatus == this.ownershipStatus &&
          other.quantity == this.quantity &&
          other.createdAt == this.createdAt);
}

class ComponentsCompanion extends UpdateCompanion<Component> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> manufacturer;
  final Value<String> category;
  final Value<String> ownershipStatus;
  final Value<int> quantity;
  final Value<DateTime> createdAt;
  const ComponentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.manufacturer = const Value.absent(),
    this.category = const Value.absent(),
    this.ownershipStatus = const Value.absent(),
    this.quantity = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ComponentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String manufacturer,
    required String category,
    this.ownershipStatus = const Value.absent(),
    this.quantity = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       manufacturer = Value(manufacturer),
       category = Value(category);
  static Insertable<Component> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? manufacturer,
    Expression<String>? category,
    Expression<String>? ownershipStatus,
    Expression<int>? quantity,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (manufacturer != null) 'manufacturer': manufacturer,
      if (category != null) 'category': category,
      if (ownershipStatus != null) 'ownership_status': ownershipStatus,
      if (quantity != null) 'quantity': quantity,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ComponentsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? manufacturer,
    Value<String>? category,
    Value<String>? ownershipStatus,
    Value<int>? quantity,
    Value<DateTime>? createdAt,
  }) {
    return ComponentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      manufacturer: manufacturer ?? this.manufacturer,
      category: category ?? this.category,
      ownershipStatus: ownershipStatus ?? this.ownershipStatus,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (manufacturer.present) {
      map['manufacturer'] = Variable<String>(manufacturer.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (ownershipStatus.present) {
      map['ownership_status'] = Variable<String>(ownershipStatus.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComponentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('manufacturer: $manufacturer, ')
          ..write('category: $category, ')
          ..write('ownershipStatus: $ownershipStatus, ')
          ..write('quantity: $quantity, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ComponentSpecsTable extends ComponentSpecs
    with TableInfo<$ComponentSpecsTable, ComponentSpec> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComponentSpecsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _componentIdMeta = const VerificationMeta(
    'componentId',
  );
  @override
  late final GeneratedColumn<int> componentId = GeneratedColumn<int>(
    'component_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES components (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _specKeyMeta = const VerificationMeta(
    'specKey',
  );
  @override
  late final GeneratedColumn<String> specKey = GeneratedColumn<String>(
    'spec_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specValueMeta = const VerificationMeta(
    'specValue',
  );
  @override
  late final GeneratedColumn<String> specValue = GeneratedColumn<String>(
    'spec_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, componentId, specKey, specValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'component_specs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ComponentSpec> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('component_id')) {
      context.handle(
        _componentIdMeta,
        componentId.isAcceptableOrUnknown(
          data['component_id']!,
          _componentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_componentIdMeta);
    }
    if (data.containsKey('spec_key')) {
      context.handle(
        _specKeyMeta,
        specKey.isAcceptableOrUnknown(data['spec_key']!, _specKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_specKeyMeta);
    }
    if (data.containsKey('spec_value')) {
      context.handle(
        _specValueMeta,
        specValue.isAcceptableOrUnknown(data['spec_value']!, _specValueMeta),
      );
    } else if (isInserting) {
      context.missing(_specValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ComponentSpec map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ComponentSpec(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      componentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}component_id'],
      )!,
      specKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec_key'],
      )!,
      specValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec_value'],
      )!,
    );
  }

  @override
  $ComponentSpecsTable createAlias(String alias) {
    return $ComponentSpecsTable(attachedDatabase, alias);
  }
}

class ComponentSpec extends DataClass implements Insertable<ComponentSpec> {
  final int id;
  final int componentId;
  final String specKey;
  final String specValue;
  const ComponentSpec({
    required this.id,
    required this.componentId,
    required this.specKey,
    required this.specValue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['component_id'] = Variable<int>(componentId);
    map['spec_key'] = Variable<String>(specKey);
    map['spec_value'] = Variable<String>(specValue);
    return map;
  }

  ComponentSpecsCompanion toCompanion(bool nullToAbsent) {
    return ComponentSpecsCompanion(
      id: Value(id),
      componentId: Value(componentId),
      specKey: Value(specKey),
      specValue: Value(specValue),
    );
  }

  factory ComponentSpec.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ComponentSpec(
      id: serializer.fromJson<int>(json['id']),
      componentId: serializer.fromJson<int>(json['componentId']),
      specKey: serializer.fromJson<String>(json['specKey']),
      specValue: serializer.fromJson<String>(json['specValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'componentId': serializer.toJson<int>(componentId),
      'specKey': serializer.toJson<String>(specKey),
      'specValue': serializer.toJson<String>(specValue),
    };
  }

  ComponentSpec copyWith({
    int? id,
    int? componentId,
    String? specKey,
    String? specValue,
  }) => ComponentSpec(
    id: id ?? this.id,
    componentId: componentId ?? this.componentId,
    specKey: specKey ?? this.specKey,
    specValue: specValue ?? this.specValue,
  );
  ComponentSpec copyWithCompanion(ComponentSpecsCompanion data) {
    return ComponentSpec(
      id: data.id.present ? data.id.value : this.id,
      componentId: data.componentId.present
          ? data.componentId.value
          : this.componentId,
      specKey: data.specKey.present ? data.specKey.value : this.specKey,
      specValue: data.specValue.present ? data.specValue.value : this.specValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ComponentSpec(')
          ..write('id: $id, ')
          ..write('componentId: $componentId, ')
          ..write('specKey: $specKey, ')
          ..write('specValue: $specValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, componentId, specKey, specValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ComponentSpec &&
          other.id == this.id &&
          other.componentId == this.componentId &&
          other.specKey == this.specKey &&
          other.specValue == this.specValue);
}

class ComponentSpecsCompanion extends UpdateCompanion<ComponentSpec> {
  final Value<int> id;
  final Value<int> componentId;
  final Value<String> specKey;
  final Value<String> specValue;
  const ComponentSpecsCompanion({
    this.id = const Value.absent(),
    this.componentId = const Value.absent(),
    this.specKey = const Value.absent(),
    this.specValue = const Value.absent(),
  });
  ComponentSpecsCompanion.insert({
    this.id = const Value.absent(),
    required int componentId,
    required String specKey,
    required String specValue,
  }) : componentId = Value(componentId),
       specKey = Value(specKey),
       specValue = Value(specValue);
  static Insertable<ComponentSpec> custom({
    Expression<int>? id,
    Expression<int>? componentId,
    Expression<String>? specKey,
    Expression<String>? specValue,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (componentId != null) 'component_id': componentId,
      if (specKey != null) 'spec_key': specKey,
      if (specValue != null) 'spec_value': specValue,
    });
  }

  ComponentSpecsCompanion copyWith({
    Value<int>? id,
    Value<int>? componentId,
    Value<String>? specKey,
    Value<String>? specValue,
  }) {
    return ComponentSpecsCompanion(
      id: id ?? this.id,
      componentId: componentId ?? this.componentId,
      specKey: specKey ?? this.specKey,
      specValue: specValue ?? this.specValue,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (componentId.present) {
      map['component_id'] = Variable<int>(componentId.value);
    }
    if (specKey.present) {
      map['spec_key'] = Variable<String>(specKey.value);
    }
    if (specValue.present) {
      map['spec_value'] = Variable<String>(specValue.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComponentSpecsCompanion(')
          ..write('id: $id, ')
          ..write('componentId: $componentId, ')
          ..write('specKey: $specKey, ')
          ..write('specValue: $specValue')
          ..write(')'))
        .toString();
  }
}

class $BuildsTable extends Builds with TableInfo<$BuildsTable, Build> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuildsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    defaultValue: const Constant('planned'),
  );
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
  @override
  List<GeneratedColumn> get $columns => [id, name, status, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'builds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Build> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Build map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Build(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BuildsTable createAlias(String alias) {
    return $BuildsTable(attachedDatabase, alias);
  }
}

class Build extends DataClass implements Insertable<Build> {
  final int id;
  final String name;
  final String status;
  final DateTime createdAt;
  const Build({
    required this.id,
    required this.name,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BuildsCompanion toCompanion(bool nullToAbsent) {
    return BuildsCompanion(
      id: Value(id),
      name: Value(name),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Build.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Build(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Build copyWith({
    int? id,
    String? name,
    String? status,
    DateTime? createdAt,
  }) => Build(
    id: id ?? this.id,
    name: name ?? this.name,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Build copyWithCompanion(BuildsCompanion data) {
    return Build(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Build(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Build &&
          other.id == this.id &&
          other.name == this.name &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class BuildsCompanion extends UpdateCompanion<Build> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> status;
  final Value<DateTime> createdAt;
  const BuildsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BuildsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Build> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BuildsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? status,
    Value<DateTime>? createdAt,
  }) {
    return BuildsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuildsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BuildComponentsTable extends BuildComponents
    with TableInfo<$BuildComponentsTable, BuildComponent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuildComponentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _buildIdMeta = const VerificationMeta(
    'buildId',
  );
  @override
  late final GeneratedColumn<int> buildId = GeneratedColumn<int>(
    'build_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES builds (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _componentIdMeta = const VerificationMeta(
    'componentId',
  );
  @override
  late final GeneratedColumn<int> componentId = GeneratedColumn<int>(
    'component_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES components (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _assignedAtMeta = const VerificationMeta(
    'assignedAt',
  );
  @override
  late final GeneratedColumn<DateTime> assignedAt = GeneratedColumn<DateTime>(
    'assigned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    buildId,
    componentId,
    assignedAt,
    quantity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'build_components';
  @override
  VerificationContext validateIntegrity(
    Insertable<BuildComponent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('build_id')) {
      context.handle(
        _buildIdMeta,
        buildId.isAcceptableOrUnknown(data['build_id']!, _buildIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildIdMeta);
    }
    if (data.containsKey('component_id')) {
      context.handle(
        _componentIdMeta,
        componentId.isAcceptableOrUnknown(
          data['component_id']!,
          _componentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_componentIdMeta);
    }
    if (data.containsKey('assigned_at')) {
      context.handle(
        _assignedAtMeta,
        assignedAt.isAcceptableOrUnknown(data['assigned_at']!, _assignedAtMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BuildComponent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BuildComponent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      buildId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}build_id'],
      )!,
      componentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}component_id'],
      )!,
      assignedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}assigned_at'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
    );
  }

  @override
  $BuildComponentsTable createAlias(String alias) {
    return $BuildComponentsTable(attachedDatabase, alias);
  }
}

class BuildComponent extends DataClass implements Insertable<BuildComponent> {
  final int id;
  final int buildId;
  final int componentId;
  final DateTime assignedAt;
  final int quantity;
  const BuildComponent({
    required this.id,
    required this.buildId,
    required this.componentId,
    required this.assignedAt,
    required this.quantity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['build_id'] = Variable<int>(buildId);
    map['component_id'] = Variable<int>(componentId);
    map['assigned_at'] = Variable<DateTime>(assignedAt);
    map['quantity'] = Variable<int>(quantity);
    return map;
  }

  BuildComponentsCompanion toCompanion(bool nullToAbsent) {
    return BuildComponentsCompanion(
      id: Value(id),
      buildId: Value(buildId),
      componentId: Value(componentId),
      assignedAt: Value(assignedAt),
      quantity: Value(quantity),
    );
  }

  factory BuildComponent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BuildComponent(
      id: serializer.fromJson<int>(json['id']),
      buildId: serializer.fromJson<int>(json['buildId']),
      componentId: serializer.fromJson<int>(json['componentId']),
      assignedAt: serializer.fromJson<DateTime>(json['assignedAt']),
      quantity: serializer.fromJson<int>(json['quantity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'buildId': serializer.toJson<int>(buildId),
      'componentId': serializer.toJson<int>(componentId),
      'assignedAt': serializer.toJson<DateTime>(assignedAt),
      'quantity': serializer.toJson<int>(quantity),
    };
  }

  BuildComponent copyWith({
    int? id,
    int? buildId,
    int? componentId,
    DateTime? assignedAt,
    int? quantity,
  }) => BuildComponent(
    id: id ?? this.id,
    buildId: buildId ?? this.buildId,
    componentId: componentId ?? this.componentId,
    assignedAt: assignedAt ?? this.assignedAt,
    quantity: quantity ?? this.quantity,
  );
  BuildComponent copyWithCompanion(BuildComponentsCompanion data) {
    return BuildComponent(
      id: data.id.present ? data.id.value : this.id,
      buildId: data.buildId.present ? data.buildId.value : this.buildId,
      componentId: data.componentId.present
          ? data.componentId.value
          : this.componentId,
      assignedAt: data.assignedAt.present
          ? data.assignedAt.value
          : this.assignedAt,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BuildComponent(')
          ..write('id: $id, ')
          ..write('buildId: $buildId, ')
          ..write('componentId: $componentId, ')
          ..write('assignedAt: $assignedAt, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, buildId, componentId, assignedAt, quantity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BuildComponent &&
          other.id == this.id &&
          other.buildId == this.buildId &&
          other.componentId == this.componentId &&
          other.assignedAt == this.assignedAt &&
          other.quantity == this.quantity);
}

class BuildComponentsCompanion extends UpdateCompanion<BuildComponent> {
  final Value<int> id;
  final Value<int> buildId;
  final Value<int> componentId;
  final Value<DateTime> assignedAt;
  final Value<int> quantity;
  const BuildComponentsCompanion({
    this.id = const Value.absent(),
    this.buildId = const Value.absent(),
    this.componentId = const Value.absent(),
    this.assignedAt = const Value.absent(),
    this.quantity = const Value.absent(),
  });
  BuildComponentsCompanion.insert({
    this.id = const Value.absent(),
    required int buildId,
    required int componentId,
    this.assignedAt = const Value.absent(),
    this.quantity = const Value.absent(),
  }) : buildId = Value(buildId),
       componentId = Value(componentId);
  static Insertable<BuildComponent> custom({
    Expression<int>? id,
    Expression<int>? buildId,
    Expression<int>? componentId,
    Expression<DateTime>? assignedAt,
    Expression<int>? quantity,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (buildId != null) 'build_id': buildId,
      if (componentId != null) 'component_id': componentId,
      if (assignedAt != null) 'assigned_at': assignedAt,
      if (quantity != null) 'quantity': quantity,
    });
  }

  BuildComponentsCompanion copyWith({
    Value<int>? id,
    Value<int>? buildId,
    Value<int>? componentId,
    Value<DateTime>? assignedAt,
    Value<int>? quantity,
  }) {
    return BuildComponentsCompanion(
      id: id ?? this.id,
      buildId: buildId ?? this.buildId,
      componentId: componentId ?? this.componentId,
      assignedAt: assignedAt ?? this.assignedAt,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (buildId.present) {
      map['build_id'] = Variable<int>(buildId.value);
    }
    if (componentId.present) {
      map['component_id'] = Variable<int>(componentId.value);
    }
    if (assignedAt.present) {
      map['assigned_at'] = Variable<DateTime>(assignedAt.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuildComponentsCompanion(')
          ..write('id: $id, ')
          ..write('buildId: $buildId, ')
          ..write('componentId: $componentId, ')
          ..write('assignedAt: $assignedAt, ')
          ..write('quantity: $quantity')
          ..write(')'))
        .toString();
  }
}

class $CompatibilityRulesTable extends CompatibilityRules
    with TableInfo<$CompatibilityRulesTable, CompatibilityRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompatibilityRulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryAMeta = const VerificationMeta(
    'categoryA',
  );
  @override
  late final GeneratedColumn<String> categoryA = GeneratedColumn<String>(
    'category_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryBMeta = const VerificationMeta(
    'categoryB',
  );
  @override
  late final GeneratedColumn<String> categoryB = GeneratedColumn<String>(
    'category_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specKeyAMeta = const VerificationMeta(
    'specKeyA',
  );
  @override
  late final GeneratedColumn<String> specKeyA = GeneratedColumn<String>(
    'spec_key_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _specKeyBMeta = const VerificationMeta(
    'specKeyB',
  );
  @override
  late final GeneratedColumn<String> specKeyB = GeneratedColumn<String>(
    'spec_key_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operatorMeta = const VerificationMeta(
    'operator',
  );
  @override
  late final GeneratedColumn<String> operator = GeneratedColumn<String>(
    'operator',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skipIfPresentMeta = const VerificationMeta(
    'skipIfPresent',
  );
  @override
  late final GeneratedColumn<String> skipIfPresent = GeneratedColumn<String>(
    'skip_if_present',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onlyWhenValueAMeta = const VerificationMeta(
    'onlyWhenValueA',
  );
  @override
  late final GeneratedColumn<String> onlyWhenValueA = GeneratedColumn<String>(
    'only_when_value_a',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requiredValueBMeta = const VerificationMeta(
    'requiredValueB',
  );
  @override
  late final GeneratedColumn<String> requiredValueB = GeneratedColumn<String>(
    'required_value_b',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryA,
    categoryB,
    specKeyA,
    specKeyB,
    operator,
    skipIfPresent,
    onlyWhenValueA,
    requiredValueB,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compatibility_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompatibilityRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_a')) {
      context.handle(
        _categoryAMeta,
        categoryA.isAcceptableOrUnknown(data['category_a']!, _categoryAMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryAMeta);
    }
    if (data.containsKey('category_b')) {
      context.handle(
        _categoryBMeta,
        categoryB.isAcceptableOrUnknown(data['category_b']!, _categoryBMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryBMeta);
    }
    if (data.containsKey('spec_key_a')) {
      context.handle(
        _specKeyAMeta,
        specKeyA.isAcceptableOrUnknown(data['spec_key_a']!, _specKeyAMeta),
      );
    } else if (isInserting) {
      context.missing(_specKeyAMeta);
    }
    if (data.containsKey('spec_key_b')) {
      context.handle(
        _specKeyBMeta,
        specKeyB.isAcceptableOrUnknown(data['spec_key_b']!, _specKeyBMeta),
      );
    } else if (isInserting) {
      context.missing(_specKeyBMeta);
    }
    if (data.containsKey('operator')) {
      context.handle(
        _operatorMeta,
        operator.isAcceptableOrUnknown(data['operator']!, _operatorMeta),
      );
    } else if (isInserting) {
      context.missing(_operatorMeta);
    }
    if (data.containsKey('skip_if_present')) {
      context.handle(
        _skipIfPresentMeta,
        skipIfPresent.isAcceptableOrUnknown(
          data['skip_if_present']!,
          _skipIfPresentMeta,
        ),
      );
    }
    if (data.containsKey('only_when_value_a')) {
      context.handle(
        _onlyWhenValueAMeta,
        onlyWhenValueA.isAcceptableOrUnknown(
          data['only_when_value_a']!,
          _onlyWhenValueAMeta,
        ),
      );
    }
    if (data.containsKey('required_value_b')) {
      context.handle(
        _requiredValueBMeta,
        requiredValueB.isAcceptableOrUnknown(
          data['required_value_b']!,
          _requiredValueBMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompatibilityRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompatibilityRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_a'],
      )!,
      categoryB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_b'],
      )!,
      specKeyA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec_key_a'],
      )!,
      specKeyB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spec_key_b'],
      )!,
      operator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator'],
      )!,
      skipIfPresent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skip_if_present'],
      ),
      onlyWhenValueA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}only_when_value_a'],
      ),
      requiredValueB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}required_value_b'],
      ),
    );
  }

  @override
  $CompatibilityRulesTable createAlias(String alias) {
    return $CompatibilityRulesTable(attachedDatabase, alias);
  }
}

class CompatibilityRule extends DataClass
    implements Insertable<CompatibilityRule> {
  final int id;
  final String categoryA;
  final String categoryB;
  final String specKeyA;
  final String specKeyB;
  final String operator;
  final String? skipIfPresent;
  final String? onlyWhenValueA;
  final String? requiredValueB;
  const CompatibilityRule({
    required this.id,
    required this.categoryA,
    required this.categoryB,
    required this.specKeyA,
    required this.specKeyB,
    required this.operator,
    this.skipIfPresent,
    this.onlyWhenValueA,
    this.requiredValueB,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_a'] = Variable<String>(categoryA);
    map['category_b'] = Variable<String>(categoryB);
    map['spec_key_a'] = Variable<String>(specKeyA);
    map['spec_key_b'] = Variable<String>(specKeyB);
    map['operator'] = Variable<String>(operator);
    if (!nullToAbsent || skipIfPresent != null) {
      map['skip_if_present'] = Variable<String>(skipIfPresent);
    }
    if (!nullToAbsent || onlyWhenValueA != null) {
      map['only_when_value_a'] = Variable<String>(onlyWhenValueA);
    }
    if (!nullToAbsent || requiredValueB != null) {
      map['required_value_b'] = Variable<String>(requiredValueB);
    }
    return map;
  }

  CompatibilityRulesCompanion toCompanion(bool nullToAbsent) {
    return CompatibilityRulesCompanion(
      id: Value(id),
      categoryA: Value(categoryA),
      categoryB: Value(categoryB),
      specKeyA: Value(specKeyA),
      specKeyB: Value(specKeyB),
      operator: Value(operator),
      skipIfPresent: skipIfPresent == null && nullToAbsent
          ? const Value.absent()
          : Value(skipIfPresent),
      onlyWhenValueA: onlyWhenValueA == null && nullToAbsent
          ? const Value.absent()
          : Value(onlyWhenValueA),
      requiredValueB: requiredValueB == null && nullToAbsent
          ? const Value.absent()
          : Value(requiredValueB),
    );
  }

  factory CompatibilityRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompatibilityRule(
      id: serializer.fromJson<int>(json['id']),
      categoryA: serializer.fromJson<String>(json['categoryA']),
      categoryB: serializer.fromJson<String>(json['categoryB']),
      specKeyA: serializer.fromJson<String>(json['specKeyA']),
      specKeyB: serializer.fromJson<String>(json['specKeyB']),
      operator: serializer.fromJson<String>(json['operator']),
      skipIfPresent: serializer.fromJson<String?>(json['skipIfPresent']),
      onlyWhenValueA: serializer.fromJson<String?>(json['onlyWhenValueA']),
      requiredValueB: serializer.fromJson<String?>(json['requiredValueB']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryA': serializer.toJson<String>(categoryA),
      'categoryB': serializer.toJson<String>(categoryB),
      'specKeyA': serializer.toJson<String>(specKeyA),
      'specKeyB': serializer.toJson<String>(specKeyB),
      'operator': serializer.toJson<String>(operator),
      'skipIfPresent': serializer.toJson<String?>(skipIfPresent),
      'onlyWhenValueA': serializer.toJson<String?>(onlyWhenValueA),
      'requiredValueB': serializer.toJson<String?>(requiredValueB),
    };
  }

  CompatibilityRule copyWith({
    int? id,
    String? categoryA,
    String? categoryB,
    String? specKeyA,
    String? specKeyB,
    String? operator,
    Value<String?> skipIfPresent = const Value.absent(),
    Value<String?> onlyWhenValueA = const Value.absent(),
    Value<String?> requiredValueB = const Value.absent(),
  }) => CompatibilityRule(
    id: id ?? this.id,
    categoryA: categoryA ?? this.categoryA,
    categoryB: categoryB ?? this.categoryB,
    specKeyA: specKeyA ?? this.specKeyA,
    specKeyB: specKeyB ?? this.specKeyB,
    operator: operator ?? this.operator,
    skipIfPresent: skipIfPresent.present
        ? skipIfPresent.value
        : this.skipIfPresent,
    onlyWhenValueA: onlyWhenValueA.present
        ? onlyWhenValueA.value
        : this.onlyWhenValueA,
    requiredValueB: requiredValueB.present
        ? requiredValueB.value
        : this.requiredValueB,
  );
  CompatibilityRule copyWithCompanion(CompatibilityRulesCompanion data) {
    return CompatibilityRule(
      id: data.id.present ? data.id.value : this.id,
      categoryA: data.categoryA.present ? data.categoryA.value : this.categoryA,
      categoryB: data.categoryB.present ? data.categoryB.value : this.categoryB,
      specKeyA: data.specKeyA.present ? data.specKeyA.value : this.specKeyA,
      specKeyB: data.specKeyB.present ? data.specKeyB.value : this.specKeyB,
      operator: data.operator.present ? data.operator.value : this.operator,
      skipIfPresent: data.skipIfPresent.present
          ? data.skipIfPresent.value
          : this.skipIfPresent,
      onlyWhenValueA: data.onlyWhenValueA.present
          ? data.onlyWhenValueA.value
          : this.onlyWhenValueA,
      requiredValueB: data.requiredValueB.present
          ? data.requiredValueB.value
          : this.requiredValueB,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompatibilityRule(')
          ..write('id: $id, ')
          ..write('categoryA: $categoryA, ')
          ..write('categoryB: $categoryB, ')
          ..write('specKeyA: $specKeyA, ')
          ..write('specKeyB: $specKeyB, ')
          ..write('operator: $operator, ')
          ..write('skipIfPresent: $skipIfPresent, ')
          ..write('onlyWhenValueA: $onlyWhenValueA, ')
          ..write('requiredValueB: $requiredValueB')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    categoryA,
    categoryB,
    specKeyA,
    specKeyB,
    operator,
    skipIfPresent,
    onlyWhenValueA,
    requiredValueB,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompatibilityRule &&
          other.id == this.id &&
          other.categoryA == this.categoryA &&
          other.categoryB == this.categoryB &&
          other.specKeyA == this.specKeyA &&
          other.specKeyB == this.specKeyB &&
          other.operator == this.operator &&
          other.skipIfPresent == this.skipIfPresent &&
          other.onlyWhenValueA == this.onlyWhenValueA &&
          other.requiredValueB == this.requiredValueB);
}

class CompatibilityRulesCompanion extends UpdateCompanion<CompatibilityRule> {
  final Value<int> id;
  final Value<String> categoryA;
  final Value<String> categoryB;
  final Value<String> specKeyA;
  final Value<String> specKeyB;
  final Value<String> operator;
  final Value<String?> skipIfPresent;
  final Value<String?> onlyWhenValueA;
  final Value<String?> requiredValueB;
  const CompatibilityRulesCompanion({
    this.id = const Value.absent(),
    this.categoryA = const Value.absent(),
    this.categoryB = const Value.absent(),
    this.specKeyA = const Value.absent(),
    this.specKeyB = const Value.absent(),
    this.operator = const Value.absent(),
    this.skipIfPresent = const Value.absent(),
    this.onlyWhenValueA = const Value.absent(),
    this.requiredValueB = const Value.absent(),
  });
  CompatibilityRulesCompanion.insert({
    this.id = const Value.absent(),
    required String categoryA,
    required String categoryB,
    required String specKeyA,
    required String specKeyB,
    required String operator,
    this.skipIfPresent = const Value.absent(),
    this.onlyWhenValueA = const Value.absent(),
    this.requiredValueB = const Value.absent(),
  }) : categoryA = Value(categoryA),
       categoryB = Value(categoryB),
       specKeyA = Value(specKeyA),
       specKeyB = Value(specKeyB),
       operator = Value(operator);
  static Insertable<CompatibilityRule> custom({
    Expression<int>? id,
    Expression<String>? categoryA,
    Expression<String>? categoryB,
    Expression<String>? specKeyA,
    Expression<String>? specKeyB,
    Expression<String>? operator,
    Expression<String>? skipIfPresent,
    Expression<String>? onlyWhenValueA,
    Expression<String>? requiredValueB,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryA != null) 'category_a': categoryA,
      if (categoryB != null) 'category_b': categoryB,
      if (specKeyA != null) 'spec_key_a': specKeyA,
      if (specKeyB != null) 'spec_key_b': specKeyB,
      if (operator != null) 'operator': operator,
      if (skipIfPresent != null) 'skip_if_present': skipIfPresent,
      if (onlyWhenValueA != null) 'only_when_value_a': onlyWhenValueA,
      if (requiredValueB != null) 'required_value_b': requiredValueB,
    });
  }

  CompatibilityRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? categoryA,
    Value<String>? categoryB,
    Value<String>? specKeyA,
    Value<String>? specKeyB,
    Value<String>? operator,
    Value<String?>? skipIfPresent,
    Value<String?>? onlyWhenValueA,
    Value<String?>? requiredValueB,
  }) {
    return CompatibilityRulesCompanion(
      id: id ?? this.id,
      categoryA: categoryA ?? this.categoryA,
      categoryB: categoryB ?? this.categoryB,
      specKeyA: specKeyA ?? this.specKeyA,
      specKeyB: specKeyB ?? this.specKeyB,
      operator: operator ?? this.operator,
      skipIfPresent: skipIfPresent ?? this.skipIfPresent,
      onlyWhenValueA: onlyWhenValueA ?? this.onlyWhenValueA,
      requiredValueB: requiredValueB ?? this.requiredValueB,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryA.present) {
      map['category_a'] = Variable<String>(categoryA.value);
    }
    if (categoryB.present) {
      map['category_b'] = Variable<String>(categoryB.value);
    }
    if (specKeyA.present) {
      map['spec_key_a'] = Variable<String>(specKeyA.value);
    }
    if (specKeyB.present) {
      map['spec_key_b'] = Variable<String>(specKeyB.value);
    }
    if (operator.present) {
      map['operator'] = Variable<String>(operator.value);
    }
    if (skipIfPresent.present) {
      map['skip_if_present'] = Variable<String>(skipIfPresent.value);
    }
    if (onlyWhenValueA.present) {
      map['only_when_value_a'] = Variable<String>(onlyWhenValueA.value);
    }
    if (requiredValueB.present) {
      map['required_value_b'] = Variable<String>(requiredValueB.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompatibilityRulesCompanion(')
          ..write('id: $id, ')
          ..write('categoryA: $categoryA, ')
          ..write('categoryB: $categoryB, ')
          ..write('specKeyA: $specKeyA, ')
          ..write('specKeyB: $specKeyB, ')
          ..write('operator: $operator, ')
          ..write('skipIfPresent: $skipIfPresent, ')
          ..write('onlyWhenValueA: $onlyWhenValueA, ')
          ..write('requiredValueB: $requiredValueB')
          ..write(')'))
        .toString();
  }
}

class $SpecOptionsTable extends SpecOptions
    with TableInfo<$SpecOptionsTable, SpecOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpecOptionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _fieldIdMeta = const VerificationMeta(
    'fieldId',
  );
  @override
  late final GeneratedColumn<String> fieldId = GeneratedColumn<String>(
    'field_id',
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
  List<GeneratedColumn> get $columns => [id, fieldId, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spec_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpecOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('field_id')) {
      context.handle(
        _fieldIdMeta,
        fieldId.isAcceptableOrUnknown(data['field_id']!, _fieldIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fieldId, value},
  ];
  @override
  SpecOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpecOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fieldId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SpecOptionsTable createAlias(String alias) {
    return $SpecOptionsTable(attachedDatabase, alias);
  }
}

class SpecOption extends DataClass implements Insertable<SpecOption> {
  final int id;
  final String fieldId;
  final String value;
  const SpecOption({
    required this.id,
    required this.fieldId,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['field_id'] = Variable<String>(fieldId);
    map['value'] = Variable<String>(value);
    return map;
  }

  SpecOptionsCompanion toCompanion(bool nullToAbsent) {
    return SpecOptionsCompanion(
      id: Value(id),
      fieldId: Value(fieldId),
      value: Value(value),
    );
  }

  factory SpecOption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpecOption(
      id: serializer.fromJson<int>(json['id']),
      fieldId: serializer.fromJson<String>(json['fieldId']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fieldId': serializer.toJson<String>(fieldId),
      'value': serializer.toJson<String>(value),
    };
  }

  SpecOption copyWith({int? id, String? fieldId, String? value}) => SpecOption(
    id: id ?? this.id,
    fieldId: fieldId ?? this.fieldId,
    value: value ?? this.value,
  );
  SpecOption copyWithCompanion(SpecOptionsCompanion data) {
    return SpecOption(
      id: data.id.present ? data.id.value : this.id,
      fieldId: data.fieldId.present ? data.fieldId.value : this.fieldId,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpecOption(')
          ..write('id: $id, ')
          ..write('fieldId: $fieldId, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fieldId, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpecOption &&
          other.id == this.id &&
          other.fieldId == this.fieldId &&
          other.value == this.value);
}

class SpecOptionsCompanion extends UpdateCompanion<SpecOption> {
  final Value<int> id;
  final Value<String> fieldId;
  final Value<String> value;
  const SpecOptionsCompanion({
    this.id = const Value.absent(),
    this.fieldId = const Value.absent(),
    this.value = const Value.absent(),
  });
  SpecOptionsCompanion.insert({
    this.id = const Value.absent(),
    required String fieldId,
    required String value,
  }) : fieldId = Value(fieldId),
       value = Value(value);
  static Insertable<SpecOption> custom({
    Expression<int>? id,
    Expression<String>? fieldId,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fieldId != null) 'field_id': fieldId,
      if (value != null) 'value': value,
    });
  }

  SpecOptionsCompanion copyWith({
    Value<int>? id,
    Value<String>? fieldId,
    Value<String>? value,
  }) {
    return SpecOptionsCompanion(
      id: id ?? this.id,
      fieldId: fieldId ?? this.fieldId,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fieldId.present) {
      map['field_id'] = Variable<String>(fieldId.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpecOptionsCompanion(')
          ..write('id: $id, ')
          ..write('fieldId: $fieldId, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $CustomCategoriesTable extends CustomCategories
    with TableInfo<$CustomCategoriesTable, CustomCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $CustomCategoriesTable createAlias(String alias) {
    return $CustomCategoriesTable(attachedDatabase, alias);
  }
}

class CustomCategory extends DataClass implements Insertable<CustomCategory> {
  final int id;
  final String name;
  const CustomCategory({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  CustomCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CustomCategoriesCompanion(id: Value(id), name: Value(name));
  }

  factory CustomCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  CustomCategory copyWith({int? id, String? name}) =>
      CustomCategory(id: id ?? this.id, name: name ?? this.name);
  CustomCategory copyWithCompanion(CustomCategoriesCompanion data) {
    return CustomCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomCategory(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomCategory &&
          other.id == this.id &&
          other.name == this.name);
}

class CustomCategoriesCompanion extends UpdateCompanion<CustomCategory> {
  final Value<int> id;
  final Value<String> name;
  const CustomCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  CustomCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<CustomCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  CustomCategoriesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return CustomCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $ManualConfirmationsTable extends ManualConfirmations
    with TableInfo<$ManualConfirmationsTable, ManualConfirmation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManualConfirmationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _assignmentAMeta = const VerificationMeta(
    'assignmentA',
  );
  @override
  late final GeneratedColumn<int> assignmentA = GeneratedColumn<int>(
    'assignment_a',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES build_components (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _assignmentBMeta = const VerificationMeta(
    'assignmentB',
  );
  @override
  late final GeneratedColumn<int> assignmentB = GeneratedColumn<int>(
    'assignment_b',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES build_components (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, assignmentA, assignmentB];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manual_confirmations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManualConfirmation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('assignment_a')) {
      context.handle(
        _assignmentAMeta,
        assignmentA.isAcceptableOrUnknown(
          data['assignment_a']!,
          _assignmentAMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assignmentAMeta);
    }
    if (data.containsKey('assignment_b')) {
      context.handle(
        _assignmentBMeta,
        assignmentB.isAcceptableOrUnknown(
          data['assignment_b']!,
          _assignmentBMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assignmentBMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {assignmentA, assignmentB},
  ];
  @override
  ManualConfirmation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManualConfirmation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      assignmentA: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assignment_a'],
      )!,
      assignmentB: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assignment_b'],
      )!,
    );
  }

  @override
  $ManualConfirmationsTable createAlias(String alias) {
    return $ManualConfirmationsTable(attachedDatabase, alias);
  }
}

class ManualConfirmation extends DataClass
    implements Insertable<ManualConfirmation> {
  final int id;
  final int assignmentA;
  final int assignmentB;
  const ManualConfirmation({
    required this.id,
    required this.assignmentA,
    required this.assignmentB,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['assignment_a'] = Variable<int>(assignmentA);
    map['assignment_b'] = Variable<int>(assignmentB);
    return map;
  }

  ManualConfirmationsCompanion toCompanion(bool nullToAbsent) {
    return ManualConfirmationsCompanion(
      id: Value(id),
      assignmentA: Value(assignmentA),
      assignmentB: Value(assignmentB),
    );
  }

  factory ManualConfirmation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManualConfirmation(
      id: serializer.fromJson<int>(json['id']),
      assignmentA: serializer.fromJson<int>(json['assignmentA']),
      assignmentB: serializer.fromJson<int>(json['assignmentB']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'assignmentA': serializer.toJson<int>(assignmentA),
      'assignmentB': serializer.toJson<int>(assignmentB),
    };
  }

  ManualConfirmation copyWith({int? id, int? assignmentA, int? assignmentB}) =>
      ManualConfirmation(
        id: id ?? this.id,
        assignmentA: assignmentA ?? this.assignmentA,
        assignmentB: assignmentB ?? this.assignmentB,
      );
  ManualConfirmation copyWithCompanion(ManualConfirmationsCompanion data) {
    return ManualConfirmation(
      id: data.id.present ? data.id.value : this.id,
      assignmentA: data.assignmentA.present
          ? data.assignmentA.value
          : this.assignmentA,
      assignmentB: data.assignmentB.present
          ? data.assignmentB.value
          : this.assignmentB,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManualConfirmation(')
          ..write('id: $id, ')
          ..write('assignmentA: $assignmentA, ')
          ..write('assignmentB: $assignmentB')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, assignmentA, assignmentB);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManualConfirmation &&
          other.id == this.id &&
          other.assignmentA == this.assignmentA &&
          other.assignmentB == this.assignmentB);
}

class ManualConfirmationsCompanion extends UpdateCompanion<ManualConfirmation> {
  final Value<int> id;
  final Value<int> assignmentA;
  final Value<int> assignmentB;
  const ManualConfirmationsCompanion({
    this.id = const Value.absent(),
    this.assignmentA = const Value.absent(),
    this.assignmentB = const Value.absent(),
  });
  ManualConfirmationsCompanion.insert({
    this.id = const Value.absent(),
    required int assignmentA,
    required int assignmentB,
  }) : assignmentA = Value(assignmentA),
       assignmentB = Value(assignmentB);
  static Insertable<ManualConfirmation> custom({
    Expression<int>? id,
    Expression<int>? assignmentA,
    Expression<int>? assignmentB,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assignmentA != null) 'assignment_a': assignmentA,
      if (assignmentB != null) 'assignment_b': assignmentB,
    });
  }

  ManualConfirmationsCompanion copyWith({
    Value<int>? id,
    Value<int>? assignmentA,
    Value<int>? assignmentB,
  }) {
    return ManualConfirmationsCompanion(
      id: id ?? this.id,
      assignmentA: assignmentA ?? this.assignmentA,
      assignmentB: assignmentB ?? this.assignmentB,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (assignmentA.present) {
      map['assignment_a'] = Variable<int>(assignmentA.value);
    }
    if (assignmentB.present) {
      map['assignment_b'] = Variable<int>(assignmentB.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManualConfirmationsCompanion(')
          ..write('id: $id, ')
          ..write('assignmentA: $assignmentA, ')
          ..write('assignmentB: $assignmentB')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ComponentsTable components = $ComponentsTable(this);
  late final $ComponentSpecsTable componentSpecs = $ComponentSpecsTable(this);
  late final $BuildsTable builds = $BuildsTable(this);
  late final $BuildComponentsTable buildComponents = $BuildComponentsTable(
    this,
  );
  late final $CompatibilityRulesTable compatibilityRules =
      $CompatibilityRulesTable(this);
  late final $SpecOptionsTable specOptions = $SpecOptionsTable(this);
  late final $CustomCategoriesTable customCategories = $CustomCategoriesTable(
    this,
  );
  late final $ManualConfirmationsTable manualConfirmations =
      $ManualConfirmationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    components,
    componentSpecs,
    builds,
    buildComponents,
    compatibilityRules,
    specOptions,
    customCategories,
    manualConfirmations,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'components',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('component_specs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'builds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('build_components', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'components',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('build_components', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'build_components',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('manual_confirmations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'build_components',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('manual_confirmations', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ComponentsTableCreateCompanionBuilder =
    ComponentsCompanion Function({
      Value<int> id,
      required String name,
      required String manufacturer,
      required String category,
      Value<String> ownershipStatus,
      Value<int> quantity,
      Value<DateTime> createdAt,
    });
typedef $$ComponentsTableUpdateCompanionBuilder =
    ComponentsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> manufacturer,
      Value<String> category,
      Value<String> ownershipStatus,
      Value<int> quantity,
      Value<DateTime> createdAt,
    });

final class $$ComponentsTableReferences
    extends BaseReferences<_$AppDatabase, $ComponentsTable, Component> {
  $$ComponentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ComponentSpecsTable, List<ComponentSpec>>
  _componentSpecsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.componentSpecs,
    aliasName: 'components__id__component_specs__component_id',
  );

  $$ComponentSpecsTableProcessedTableManager get componentSpecsRefs {
    final manager = $$ComponentSpecsTableTableManager(
      $_db,
      $_db.componentSpecs,
    ).filter((f) => f.componentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_componentSpecsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BuildComponentsTable, List<BuildComponent>>
  _buildComponentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.buildComponents,
    aliasName: 'components__id__build_components__component_id',
  );

  $$BuildComponentsTableProcessedTableManager get buildComponentsRefs {
    final manager = $$BuildComponentsTableTableManager(
      $_db,
      $_db.buildComponents,
    ).filter((f) => f.componentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _buildComponentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ComponentsTableFilterComposer
    extends Composer<_$AppDatabase, $ComponentsTable> {
  $$ComponentsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownershipStatus => $composableBuilder(
    column: $table.ownershipStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> componentSpecsRefs(
    Expression<bool> Function($$ComponentSpecsTableFilterComposer f) f,
  ) {
    final $$ComponentSpecsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.componentSpecs,
      getReferencedColumn: (t) => t.componentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentSpecsTableFilterComposer(
            $db: $db,
            $table: $db.componentSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> buildComponentsRefs(
    Expression<bool> Function($$BuildComponentsTableFilterComposer f) f,
  ) {
    final $$BuildComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.componentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableFilterComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComponentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ComponentsTable> {
  $$ComponentsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownershipStatus => $composableBuilder(
    column: $table.ownershipStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ComponentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComponentsTable> {
  $$ComponentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get manufacturer => $composableBuilder(
    column: $table.manufacturer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get ownershipStatus => $composableBuilder(
    column: $table.ownershipStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> componentSpecsRefs<T extends Object>(
    Expression<T> Function($$ComponentSpecsTableAnnotationComposer a) f,
  ) {
    final $$ComponentSpecsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.componentSpecs,
      getReferencedColumn: (t) => t.componentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentSpecsTableAnnotationComposer(
            $db: $db,
            $table: $db.componentSpecs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> buildComponentsRefs<T extends Object>(
    Expression<T> Function($$BuildComponentsTableAnnotationComposer a) f,
  ) {
    final $$BuildComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.componentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComponentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComponentsTable,
          Component,
          $$ComponentsTableFilterComposer,
          $$ComponentsTableOrderingComposer,
          $$ComponentsTableAnnotationComposer,
          $$ComponentsTableCreateCompanionBuilder,
          $$ComponentsTableUpdateCompanionBuilder,
          (Component, $$ComponentsTableReferences),
          Component,
          PrefetchHooks Function({
            bool componentSpecsRefs,
            bool buildComponentsRefs,
          })
        > {
  $$ComponentsTableTableManager(_$AppDatabase db, $ComponentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComponentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComponentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComponentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> manufacturer = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> ownershipStatus = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ComponentsCompanion(
                id: id,
                name: name,
                manufacturer: manufacturer,
                category: category,
                ownershipStatus: ownershipStatus,
                quantity: quantity,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String manufacturer,
                required String category,
                Value<String> ownershipStatus = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ComponentsCompanion.insert(
                id: id,
                name: name,
                manufacturer: manufacturer,
                category: category,
                ownershipStatus: ownershipStatus,
                quantity: quantity,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComponentsTable, Component>(table),
                  $$ComponentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({componentSpecsRefs = false, buildComponentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (componentSpecsRefs) db.componentSpecs,
                    if (buildComponentsRefs) db.buildComponents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (componentSpecsRefs)
                        await $_getPrefetchedData<
                          Component,
                          $ComponentsTable,
                          ComponentSpec
                        >(
                          currentTable: table,
                          referencedTable: $$ComponentsTableReferences
                              ._componentSpecsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComponentsTableReferences(
                                db,
                                table,
                                p0,
                              ).componentSpecsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.componentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (buildComponentsRefs)
                        await $_getPrefetchedData<
                          Component,
                          $ComponentsTable,
                          BuildComponent
                        >(
                          currentTable: table,
                          referencedTable: $$ComponentsTableReferences
                              ._buildComponentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComponentsTableReferences(
                                db,
                                table,
                                p0,
                              ).buildComponentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.componentId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComponentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComponentsTable,
      Component,
      $$ComponentsTableFilterComposer,
      $$ComponentsTableOrderingComposer,
      $$ComponentsTableAnnotationComposer,
      $$ComponentsTableCreateCompanionBuilder,
      $$ComponentsTableUpdateCompanionBuilder,
      (Component, $$ComponentsTableReferences),
      Component,
      PrefetchHooks Function({
        bool componentSpecsRefs,
        bool buildComponentsRefs,
      })
    >;
typedef $$ComponentSpecsTableCreateCompanionBuilder =
    ComponentSpecsCompanion Function({
      Value<int> id,
      required int componentId,
      required String specKey,
      required String specValue,
    });
typedef $$ComponentSpecsTableUpdateCompanionBuilder =
    ComponentSpecsCompanion Function({
      Value<int> id,
      Value<int> componentId,
      Value<String> specKey,
      Value<String> specValue,
    });

final class $$ComponentSpecsTableReferences
    extends BaseReferences<_$AppDatabase, $ComponentSpecsTable, ComponentSpec> {
  $$ComponentSpecsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ComponentsTable _componentIdTable(_$AppDatabase db) => db.components
      .createAlias('component_specs__component_id__components__id');

  $$ComponentsTableProcessedTableManager get componentId {
    final $_column = $_itemColumn<int>('component_id')!;

    final manager = $$ComponentsTableTableManager(
      $_db,
      $_db.components,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_componentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ComponentSpecsTableFilterComposer
    extends Composer<_$AppDatabase, $ComponentSpecsTable> {
  $$ComponentSpecsTableFilterComposer({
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

  ColumnFilters<String> get specKey => $composableBuilder(
    column: $table.specKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specValue => $composableBuilder(
    column: $table.specValue,
    builder: (column) => ColumnFilters(column),
  );

  $$ComponentsTableFilterComposer get componentId {
    final $$ComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableFilterComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComponentSpecsTableOrderingComposer
    extends Composer<_$AppDatabase, $ComponentSpecsTable> {
  $$ComponentSpecsTableOrderingComposer({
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

  ColumnOrderings<String> get specKey => $composableBuilder(
    column: $table.specKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specValue => $composableBuilder(
    column: $table.specValue,
    builder: (column) => ColumnOrderings(column),
  );

  $$ComponentsTableOrderingComposer get componentId {
    final $$ComponentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableOrderingComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComponentSpecsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComponentSpecsTable> {
  $$ComponentSpecsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get specKey =>
      $composableBuilder(column: $table.specKey, builder: (column) => column);

  GeneratedColumn<String> get specValue =>
      $composableBuilder(column: $table.specValue, builder: (column) => column);

  $$ComponentsTableAnnotationComposer get componentId {
    final $$ComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComponentSpecsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComponentSpecsTable,
          ComponentSpec,
          $$ComponentSpecsTableFilterComposer,
          $$ComponentSpecsTableOrderingComposer,
          $$ComponentSpecsTableAnnotationComposer,
          $$ComponentSpecsTableCreateCompanionBuilder,
          $$ComponentSpecsTableUpdateCompanionBuilder,
          (ComponentSpec, $$ComponentSpecsTableReferences),
          ComponentSpec,
          PrefetchHooks Function({bool componentId})
        > {
  $$ComponentSpecsTableTableManager(
    _$AppDatabase db,
    $ComponentSpecsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComponentSpecsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComponentSpecsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComponentSpecsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> componentId = const Value.absent(),
                Value<String> specKey = const Value.absent(),
                Value<String> specValue = const Value.absent(),
              }) => ComponentSpecsCompanion(
                id: id,
                componentId: componentId,
                specKey: specKey,
                specValue: specValue,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int componentId,
                required String specKey,
                required String specValue,
              }) => ComponentSpecsCompanion.insert(
                id: id,
                componentId: componentId,
                specKey: specKey,
                specValue: specValue,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComponentSpecsTable, ComponentSpec>(table),
                  $$ComponentSpecsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({componentId = false}) {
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
                    if (componentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.componentId,
                                referencedTable: $$ComponentSpecsTableReferences
                                    ._componentIdTable(db),
                                referencedColumn:
                                    $$ComponentSpecsTableReferences
                                        ._componentIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ComponentSpecsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComponentSpecsTable,
      ComponentSpec,
      $$ComponentSpecsTableFilterComposer,
      $$ComponentSpecsTableOrderingComposer,
      $$ComponentSpecsTableAnnotationComposer,
      $$ComponentSpecsTableCreateCompanionBuilder,
      $$ComponentSpecsTableUpdateCompanionBuilder,
      (ComponentSpec, $$ComponentSpecsTableReferences),
      ComponentSpec,
      PrefetchHooks Function({bool componentId})
    >;
typedef $$BuildsTableCreateCompanionBuilder =
    BuildsCompanion Function({
      Value<int> id,
      required String name,
      Value<String> status,
      Value<DateTime> createdAt,
    });
typedef $$BuildsTableUpdateCompanionBuilder =
    BuildsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> status,
      Value<DateTime> createdAt,
    });

final class $$BuildsTableReferences
    extends BaseReferences<_$AppDatabase, $BuildsTable, Build> {
  $$BuildsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BuildComponentsTable, List<BuildComponent>>
  _buildComponentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.buildComponents,
    aliasName: 'builds__id__build_components__build_id',
  );

  $$BuildComponentsTableProcessedTableManager get buildComponentsRefs {
    final manager = $$BuildComponentsTableTableManager(
      $_db,
      $_db.buildComponents,
    ).filter((f) => f.buildId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _buildComponentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BuildsTableFilterComposer
    extends Composer<_$AppDatabase, $BuildsTable> {
  $$BuildsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> buildComponentsRefs(
    Expression<bool> Function($$BuildComponentsTableFilterComposer f) f,
  ) {
    final $$BuildComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.buildId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableFilterComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BuildsTableOrderingComposer
    extends Composer<_$AppDatabase, $BuildsTable> {
  $$BuildsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BuildsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuildsTable> {
  $$BuildsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> buildComponentsRefs<T extends Object>(
    Expression<T> Function($$BuildComponentsTableAnnotationComposer a) f,
  ) {
    final $$BuildComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.buildId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BuildsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuildsTable,
          Build,
          $$BuildsTableFilterComposer,
          $$BuildsTableOrderingComposer,
          $$BuildsTableAnnotationComposer,
          $$BuildsTableCreateCompanionBuilder,
          $$BuildsTableUpdateCompanionBuilder,
          (Build, $$BuildsTableReferences),
          Build,
          PrefetchHooks Function({bool buildComponentsRefs})
        > {
  $$BuildsTableTableManager(_$AppDatabase db, $BuildsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuildsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuildsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BuildsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BuildsCompanion(
                id: id,
                name: name,
                status: status,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BuildsCompanion.insert(
                id: id,
                name: name,
                status: status,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BuildsTable, Build>(table),
                  $$BuildsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({buildComponentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (buildComponentsRefs) db.buildComponents,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (buildComponentsRefs)
                    await $_getPrefetchedData<
                      Build,
                      $BuildsTable,
                      BuildComponent
                    >(
                      currentTable: table,
                      referencedTable: $$BuildsTableReferences
                          ._buildComponentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$BuildsTableReferences(
                        db,
                        table,
                        p0,
                      ).buildComponentsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.buildId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BuildsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuildsTable,
      Build,
      $$BuildsTableFilterComposer,
      $$BuildsTableOrderingComposer,
      $$BuildsTableAnnotationComposer,
      $$BuildsTableCreateCompanionBuilder,
      $$BuildsTableUpdateCompanionBuilder,
      (Build, $$BuildsTableReferences),
      Build,
      PrefetchHooks Function({bool buildComponentsRefs})
    >;
typedef $$BuildComponentsTableCreateCompanionBuilder =
    BuildComponentsCompanion Function({
      Value<int> id,
      required int buildId,
      required int componentId,
      Value<DateTime> assignedAt,
      Value<int> quantity,
    });
typedef $$BuildComponentsTableUpdateCompanionBuilder =
    BuildComponentsCompanion Function({
      Value<int> id,
      Value<int> buildId,
      Value<int> componentId,
      Value<DateTime> assignedAt,
      Value<int> quantity,
    });

final class $$BuildComponentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BuildComponentsTable, BuildComponent> {
  $$BuildComponentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BuildsTable _buildIdTable(_$AppDatabase db) =>
      db.builds.createAlias('build_components__build_id__builds__id');

  $$BuildsTableProcessedTableManager get buildId {
    final $_column = $_itemColumn<int>('build_id')!;

    final manager = $$BuildsTableTableManager(
      $_db,
      $_db.builds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_buildIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ComponentsTable _componentIdTable(_$AppDatabase db) => db.components
      .createAlias('build_components__component_id__components__id');

  $$ComponentsTableProcessedTableManager get componentId {
    final $_column = $_itemColumn<int>('component_id')!;

    final manager = $$ComponentsTableTableManager(
      $_db,
      $_db.components,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_componentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BuildComponentsTableFilterComposer
    extends Composer<_$AppDatabase, $BuildComponentsTable> {
  $$BuildComponentsTableFilterComposer({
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

  ColumnFilters<DateTime> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  $$BuildsTableFilterComposer get buildId {
    final $$BuildsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buildId,
      referencedTable: $db.builds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildsTableFilterComposer(
            $db: $db,
            $table: $db.builds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComponentsTableFilterComposer get componentId {
    final $$ComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableFilterComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildComponentsTableOrderingComposer
    extends Composer<_$AppDatabase, $BuildComponentsTable> {
  $$BuildComponentsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  $$BuildsTableOrderingComposer get buildId {
    final $$BuildsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buildId,
      referencedTable: $db.builds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildsTableOrderingComposer(
            $db: $db,
            $table: $db.builds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComponentsTableOrderingComposer get componentId {
    final $$ComponentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableOrderingComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildComponentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuildComponentsTable> {
  $$BuildComponentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get assignedAt => $composableBuilder(
    column: $table.assignedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  $$BuildsTableAnnotationComposer get buildId {
    final $$BuildsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.buildId,
      referencedTable: $db.builds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildsTableAnnotationComposer(
            $db: $db,
            $table: $db.builds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComponentsTableAnnotationComposer get componentId {
    final $$ComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.componentId,
      referencedTable: $db.components,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.components,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BuildComponentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuildComponentsTable,
          BuildComponent,
          $$BuildComponentsTableFilterComposer,
          $$BuildComponentsTableOrderingComposer,
          $$BuildComponentsTableAnnotationComposer,
          $$BuildComponentsTableCreateCompanionBuilder,
          $$BuildComponentsTableUpdateCompanionBuilder,
          (BuildComponent, $$BuildComponentsTableReferences),
          BuildComponent,
          PrefetchHooks Function({bool buildId, bool componentId})
        > {
  $$BuildComponentsTableTableManager(
    _$AppDatabase db,
    $BuildComponentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuildComponentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuildComponentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BuildComponentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> buildId = const Value.absent(),
                Value<int> componentId = const Value.absent(),
                Value<DateTime> assignedAt = const Value.absent(),
                Value<int> quantity = const Value.absent(),
              }) => BuildComponentsCompanion(
                id: id,
                buildId: buildId,
                componentId: componentId,
                assignedAt: assignedAt,
                quantity: quantity,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int buildId,
                required int componentId,
                Value<DateTime> assignedAt = const Value.absent(),
                Value<int> quantity = const Value.absent(),
              }) => BuildComponentsCompanion.insert(
                id: id,
                buildId: buildId,
                componentId: componentId,
                assignedAt: assignedAt,
                quantity: quantity,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BuildComponentsTable, BuildComponent>(table),
                  $$BuildComponentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({buildId = false, componentId = false}) {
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
                    if (buildId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.buildId,
                                referencedTable:
                                    $$BuildComponentsTableReferences
                                        ._buildIdTable(db),
                                referencedColumn:
                                    $$BuildComponentsTableReferences
                                        ._buildIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (componentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.componentId,
                                referencedTable:
                                    $$BuildComponentsTableReferences
                                        ._componentIdTable(db),
                                referencedColumn:
                                    $$BuildComponentsTableReferences
                                        ._componentIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$BuildComponentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuildComponentsTable,
      BuildComponent,
      $$BuildComponentsTableFilterComposer,
      $$BuildComponentsTableOrderingComposer,
      $$BuildComponentsTableAnnotationComposer,
      $$BuildComponentsTableCreateCompanionBuilder,
      $$BuildComponentsTableUpdateCompanionBuilder,
      (BuildComponent, $$BuildComponentsTableReferences),
      BuildComponent,
      PrefetchHooks Function({bool buildId, bool componentId})
    >;
typedef $$CompatibilityRulesTableCreateCompanionBuilder =
    CompatibilityRulesCompanion Function({
      Value<int> id,
      required String categoryA,
      required String categoryB,
      required String specKeyA,
      required String specKeyB,
      required String operator,
      Value<String?> skipIfPresent,
      Value<String?> onlyWhenValueA,
      Value<String?> requiredValueB,
    });
typedef $$CompatibilityRulesTableUpdateCompanionBuilder =
    CompatibilityRulesCompanion Function({
      Value<int> id,
      Value<String> categoryA,
      Value<String> categoryB,
      Value<String> specKeyA,
      Value<String> specKeyB,
      Value<String> operator,
      Value<String?> skipIfPresent,
      Value<String?> onlyWhenValueA,
      Value<String?> requiredValueB,
    });

class $$CompatibilityRulesTableFilterComposer
    extends Composer<_$AppDatabase, $CompatibilityRulesTable> {
  $$CompatibilityRulesTableFilterComposer({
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

  ColumnFilters<String> get categoryA => $composableBuilder(
    column: $table.categoryA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryB => $composableBuilder(
    column: $table.categoryB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specKeyA => $composableBuilder(
    column: $table.specKeyA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get specKeyB => $composableBuilder(
    column: $table.specKeyB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operator => $composableBuilder(
    column: $table.operator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skipIfPresent => $composableBuilder(
    column: $table.skipIfPresent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onlyWhenValueA => $composableBuilder(
    column: $table.onlyWhenValueA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requiredValueB => $composableBuilder(
    column: $table.requiredValueB,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompatibilityRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $CompatibilityRulesTable> {
  $$CompatibilityRulesTableOrderingComposer({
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

  ColumnOrderings<String> get categoryA => $composableBuilder(
    column: $table.categoryA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryB => $composableBuilder(
    column: $table.categoryB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specKeyA => $composableBuilder(
    column: $table.specKeyA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get specKeyB => $composableBuilder(
    column: $table.specKeyB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operator => $composableBuilder(
    column: $table.operator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skipIfPresent => $composableBuilder(
    column: $table.skipIfPresent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onlyWhenValueA => $composableBuilder(
    column: $table.onlyWhenValueA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requiredValueB => $composableBuilder(
    column: $table.requiredValueB,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompatibilityRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompatibilityRulesTable> {
  $$CompatibilityRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryA =>
      $composableBuilder(column: $table.categoryA, builder: (column) => column);

  GeneratedColumn<String> get categoryB =>
      $composableBuilder(column: $table.categoryB, builder: (column) => column);

  GeneratedColumn<String> get specKeyA =>
      $composableBuilder(column: $table.specKeyA, builder: (column) => column);

  GeneratedColumn<String> get specKeyB =>
      $composableBuilder(column: $table.specKeyB, builder: (column) => column);

  GeneratedColumn<String> get operator =>
      $composableBuilder(column: $table.operator, builder: (column) => column);

  GeneratedColumn<String> get skipIfPresent => $composableBuilder(
    column: $table.skipIfPresent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get onlyWhenValueA => $composableBuilder(
    column: $table.onlyWhenValueA,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requiredValueB => $composableBuilder(
    column: $table.requiredValueB,
    builder: (column) => column,
  );
}

class $$CompatibilityRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompatibilityRulesTable,
          CompatibilityRule,
          $$CompatibilityRulesTableFilterComposer,
          $$CompatibilityRulesTableOrderingComposer,
          $$CompatibilityRulesTableAnnotationComposer,
          $$CompatibilityRulesTableCreateCompanionBuilder,
          $$CompatibilityRulesTableUpdateCompanionBuilder,
          (
            CompatibilityRule,
            BaseReferences<
              _$AppDatabase,
              $CompatibilityRulesTable,
              CompatibilityRule
            >,
          ),
          CompatibilityRule,
          PrefetchHooks Function()
        > {
  $$CompatibilityRulesTableTableManager(
    _$AppDatabase db,
    $CompatibilityRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompatibilityRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompatibilityRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompatibilityRulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> categoryA = const Value.absent(),
                Value<String> categoryB = const Value.absent(),
                Value<String> specKeyA = const Value.absent(),
                Value<String> specKeyB = const Value.absent(),
                Value<String> operator = const Value.absent(),
                Value<String?> skipIfPresent = const Value.absent(),
                Value<String?> onlyWhenValueA = const Value.absent(),
                Value<String?> requiredValueB = const Value.absent(),
              }) => CompatibilityRulesCompanion(
                id: id,
                categoryA: categoryA,
                categoryB: categoryB,
                specKeyA: specKeyA,
                specKeyB: specKeyB,
                operator: operator,
                skipIfPresent: skipIfPresent,
                onlyWhenValueA: onlyWhenValueA,
                requiredValueB: requiredValueB,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String categoryA,
                required String categoryB,
                required String specKeyA,
                required String specKeyB,
                required String operator,
                Value<String?> skipIfPresent = const Value.absent(),
                Value<String?> onlyWhenValueA = const Value.absent(),
                Value<String?> requiredValueB = const Value.absent(),
              }) => CompatibilityRulesCompanion.insert(
                id: id,
                categoryA: categoryA,
                categoryB: categoryB,
                specKeyA: specKeyA,
                specKeyB: specKeyB,
                operator: operator,
                skipIfPresent: skipIfPresent,
                onlyWhenValueA: onlyWhenValueA,
                requiredValueB: requiredValueB,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompatibilityRulesTable, CompatibilityRule>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CompatibilityRulesTable,
                    CompatibilityRule
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompatibilityRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompatibilityRulesTable,
      CompatibilityRule,
      $$CompatibilityRulesTableFilterComposer,
      $$CompatibilityRulesTableOrderingComposer,
      $$CompatibilityRulesTableAnnotationComposer,
      $$CompatibilityRulesTableCreateCompanionBuilder,
      $$CompatibilityRulesTableUpdateCompanionBuilder,
      (
        CompatibilityRule,
        BaseReferences<
          _$AppDatabase,
          $CompatibilityRulesTable,
          CompatibilityRule
        >,
      ),
      CompatibilityRule,
      PrefetchHooks Function()
    >;
typedef $$SpecOptionsTableCreateCompanionBuilder =
    SpecOptionsCompanion Function({
      Value<int> id,
      required String fieldId,
      required String value,
    });
typedef $$SpecOptionsTableUpdateCompanionBuilder =
    SpecOptionsCompanion Function({
      Value<int> id,
      Value<String> fieldId,
      Value<String> value,
    });

class $$SpecOptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SpecOptionsTable> {
  $$SpecOptionsTableFilterComposer({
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

  ColumnFilters<String> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpecOptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SpecOptionsTable> {
  $$SpecOptionsTableOrderingComposer({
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

  ColumnOrderings<String> get fieldId => $composableBuilder(
    column: $table.fieldId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpecOptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpecOptionsTable> {
  $$SpecOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fieldId =>
      $composableBuilder(column: $table.fieldId, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SpecOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpecOptionsTable,
          SpecOption,
          $$SpecOptionsTableFilterComposer,
          $$SpecOptionsTableOrderingComposer,
          $$SpecOptionsTableAnnotationComposer,
          $$SpecOptionsTableCreateCompanionBuilder,
          $$SpecOptionsTableUpdateCompanionBuilder,
          (
            SpecOption,
            BaseReferences<_$AppDatabase, $SpecOptionsTable, SpecOption>,
          ),
          SpecOption,
          PrefetchHooks Function()
        > {
  $$SpecOptionsTableTableManager(_$AppDatabase db, $SpecOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpecOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpecOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpecOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> fieldId = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) =>
                  SpecOptionsCompanion(id: id, fieldId: fieldId, value: value),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String fieldId,
                required String value,
              }) => SpecOptionsCompanion.insert(
                id: id,
                fieldId: fieldId,
                value: value,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpecOptionsTable, SpecOption>(table),
                  BaseReferences<_$AppDatabase, $SpecOptionsTable, SpecOption>(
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

typedef $$SpecOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpecOptionsTable,
      SpecOption,
      $$SpecOptionsTableFilterComposer,
      $$SpecOptionsTableOrderingComposer,
      $$SpecOptionsTableAnnotationComposer,
      $$SpecOptionsTableCreateCompanionBuilder,
      $$SpecOptionsTableUpdateCompanionBuilder,
      (
        SpecOption,
        BaseReferences<_$AppDatabase, $SpecOptionsTable, SpecOption>,
      ),
      SpecOption,
      PrefetchHooks Function()
    >;
typedef $$CustomCategoriesTableCreateCompanionBuilder =
    CustomCategoriesCompanion Function({Value<int> id, required String name});
typedef $$CustomCategoriesTableUpdateCompanionBuilder =
    CustomCategoriesCompanion Function({Value<int> id, Value<String> name});

class $$CustomCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$CustomCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomCategoriesTable,
          CustomCategory,
          $$CustomCategoriesTableFilterComposer,
          $$CustomCategoriesTableOrderingComposer,
          $$CustomCategoriesTableAnnotationComposer,
          $$CustomCategoriesTableCreateCompanionBuilder,
          $$CustomCategoriesTableUpdateCompanionBuilder,
          (
            CustomCategory,
            BaseReferences<
              _$AppDatabase,
              $CustomCategoriesTable,
              CustomCategory
            >,
          ),
          CustomCategory,
          PrefetchHooks Function()
        > {
  $$CustomCategoriesTableTableManager(
    _$AppDatabase db,
    $CustomCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => CustomCategoriesCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  CustomCategoriesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomCategoriesTable, CustomCategory>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomCategoriesTable,
                    CustomCategory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomCategoriesTable,
      CustomCategory,
      $$CustomCategoriesTableFilterComposer,
      $$CustomCategoriesTableOrderingComposer,
      $$CustomCategoriesTableAnnotationComposer,
      $$CustomCategoriesTableCreateCompanionBuilder,
      $$CustomCategoriesTableUpdateCompanionBuilder,
      (
        CustomCategory,
        BaseReferences<_$AppDatabase, $CustomCategoriesTable, CustomCategory>,
      ),
      CustomCategory,
      PrefetchHooks Function()
    >;
typedef $$ManualConfirmationsTableCreateCompanionBuilder =
    ManualConfirmationsCompanion Function({
      Value<int> id,
      required int assignmentA,
      required int assignmentB,
    });
typedef $$ManualConfirmationsTableUpdateCompanionBuilder =
    ManualConfirmationsCompanion Function({
      Value<int> id,
      Value<int> assignmentA,
      Value<int> assignmentB,
    });

final class $$ManualConfirmationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ManualConfirmationsTable,
          ManualConfirmation
        > {
  $$ManualConfirmationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BuildComponentsTable _assignmentATable(_$AppDatabase db) => db
      .buildComponents
      .createAlias('manual_confirmations__assignment_a__build_components__id');

  $$BuildComponentsTableProcessedTableManager get assignmentA {
    final $_column = $_itemColumn<int>('assignment_a')!;

    final manager = $$BuildComponentsTableTableManager(
      $_db,
      $_db.buildComponents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assignmentATable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BuildComponentsTable _assignmentBTable(_$AppDatabase db) => db
      .buildComponents
      .createAlias('manual_confirmations__assignment_b__build_components__id');

  $$BuildComponentsTableProcessedTableManager get assignmentB {
    final $_column = $_itemColumn<int>('assignment_b')!;

    final manager = $$BuildComponentsTableTableManager(
      $_db,
      $_db.buildComponents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assignmentBTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ManualConfirmationsTableFilterComposer
    extends Composer<_$AppDatabase, $ManualConfirmationsTable> {
  $$ManualConfirmationsTableFilterComposer({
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

  $$BuildComponentsTableFilterComposer get assignmentA {
    final $$BuildComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentA,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableFilterComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BuildComponentsTableFilterComposer get assignmentB {
    final $$BuildComponentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentB,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableFilterComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualConfirmationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManualConfirmationsTable> {
  $$ManualConfirmationsTableOrderingComposer({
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

  $$BuildComponentsTableOrderingComposer get assignmentA {
    final $$BuildComponentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentA,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableOrderingComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BuildComponentsTableOrderingComposer get assignmentB {
    final $$BuildComponentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentB,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableOrderingComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualConfirmationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManualConfirmationsTable> {
  $$ManualConfirmationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  $$BuildComponentsTableAnnotationComposer get assignmentA {
    final $$BuildComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentA,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BuildComponentsTableAnnotationComposer get assignmentB {
    final $$BuildComponentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assignmentB,
      referencedTable: $db.buildComponents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BuildComponentsTableAnnotationComposer(
            $db: $db,
            $table: $db.buildComponents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ManualConfirmationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManualConfirmationsTable,
          ManualConfirmation,
          $$ManualConfirmationsTableFilterComposer,
          $$ManualConfirmationsTableOrderingComposer,
          $$ManualConfirmationsTableAnnotationComposer,
          $$ManualConfirmationsTableCreateCompanionBuilder,
          $$ManualConfirmationsTableUpdateCompanionBuilder,
          (ManualConfirmation, $$ManualConfirmationsTableReferences),
          ManualConfirmation,
          PrefetchHooks Function({bool assignmentA, bool assignmentB})
        > {
  $$ManualConfirmationsTableTableManager(
    _$AppDatabase db,
    $ManualConfirmationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManualConfirmationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManualConfirmationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ManualConfirmationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> assignmentA = const Value.absent(),
                Value<int> assignmentB = const Value.absent(),
              }) => ManualConfirmationsCompanion(
                id: id,
                assignmentA: assignmentA,
                assignmentB: assignmentB,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int assignmentA,
                required int assignmentB,
              }) => ManualConfirmationsCompanion.insert(
                id: id,
                assignmentA: assignmentA,
                assignmentB: assignmentB,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ManualConfirmationsTable, ManualConfirmation>(
                    table,
                  ),
                  $$ManualConfirmationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assignmentA = false, assignmentB = false}) {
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
                    if (assignmentA) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assignmentA,
                                referencedTable:
                                    $$ManualConfirmationsTableReferences
                                        ._assignmentATable(db),
                                referencedColumn:
                                    $$ManualConfirmationsTableReferences
                                        ._assignmentATable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (assignmentB) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.assignmentB,
                                referencedTable:
                                    $$ManualConfirmationsTableReferences
                                        ._assignmentBTable(db),
                                referencedColumn:
                                    $$ManualConfirmationsTableReferences
                                        ._assignmentBTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ManualConfirmationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManualConfirmationsTable,
      ManualConfirmation,
      $$ManualConfirmationsTableFilterComposer,
      $$ManualConfirmationsTableOrderingComposer,
      $$ManualConfirmationsTableAnnotationComposer,
      $$ManualConfirmationsTableCreateCompanionBuilder,
      $$ManualConfirmationsTableUpdateCompanionBuilder,
      (ManualConfirmation, $$ManualConfirmationsTableReferences),
      ManualConfirmation,
      PrefetchHooks Function({bool assignmentA, bool assignmentB})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ComponentsTableTableManager get components =>
      $$ComponentsTableTableManager(_db, _db.components);
  $$ComponentSpecsTableTableManager get componentSpecs =>
      $$ComponentSpecsTableTableManager(_db, _db.componentSpecs);
  $$BuildsTableTableManager get builds =>
      $$BuildsTableTableManager(_db, _db.builds);
  $$BuildComponentsTableTableManager get buildComponents =>
      $$BuildComponentsTableTableManager(_db, _db.buildComponents);
  $$CompatibilityRulesTableTableManager get compatibilityRules =>
      $$CompatibilityRulesTableTableManager(_db, _db.compatibilityRules);
  $$SpecOptionsTableTableManager get specOptions =>
      $$SpecOptionsTableTableManager(_db, _db.specOptions);
  $$CustomCategoriesTableTableManager get customCategories =>
      $$CustomCategoriesTableTableManager(_db, _db.customCategories);
  $$ManualConfirmationsTableTableManager get manualConfirmations =>
      $$ManualConfirmationsTableTableManager(_db, _db.manualConfirmations);
}
