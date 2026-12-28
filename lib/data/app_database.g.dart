// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TemplatesTable extends Templates
    with TableInfo<$TemplatesTable, Template> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, isDefault];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Template> instance, {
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
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Template map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Template(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $TemplatesTable createAlias(String alias) {
    return $TemplatesTable(attachedDatabase, alias);
  }
}

class Template extends DataClass implements Insertable<Template> {
  final int id;
  final String name;

  /// Whether it is suggested first. At most one is.
  final bool isDefault;
  const Template({
    required this.id,
    required this.name,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  TemplatesCompanion toCompanion(bool nullToAbsent) {
    return TemplatesCompanion(
      id: Value(id),
      name: Value(name),
      isDefault: Value(isDefault),
    );
  }

  factory Template.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Template(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  Template copyWith({int? id, String? name, bool? isDefault}) => Template(
    id: id ?? this.id,
    name: name ?? this.name,
    isDefault: isDefault ?? this.isDefault,
  );
  Template copyWithCompanion(TemplatesCompanion data) {
    return Template(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Template(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Template &&
          other.id == this.id &&
          other.name == this.name &&
          other.isDefault == this.isDefault);
}

class TemplatesCompanion extends UpdateCompanion<Template> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isDefault;
  const TemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  TemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required bool isDefault,
  }) : name = Value(name),
       isDefault = Value(isDefault);
  static Insertable<Template> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  TemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isDefault,
  }) {
    return TemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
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
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $TemplateDividesTable extends TemplateDivides
    with TableInfo<$TemplateDividesTable, TemplateDivide> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateDividesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _templateMeta = const VerificationMeta(
    'template',
  );
  @override
  late final GeneratedColumn<int> template = GeneratedColumn<int>(
    'template',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  late final GeneratedColumnWithTypeConverter<DivideIcon, String> icon =
      GeneratedColumn<String>(
        'icon',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideIcon>($TemplateDividesTable.$convertericon);
  @override
  late final GeneratedColumnWithTypeConverter<DivideColour, String> colour =
      GeneratedColumn<String>(
        'colour',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideColour>($TemplateDividesTable.$convertercolour);
  @override
  late final GeneratedColumnWithTypeConverter<DivideKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideKind>($TemplateDividesTable.$converterkind);
  static const VerificationMeta _fixedCentsMeta = const VerificationMeta(
    'fixedCents',
  );
  @override
  late final GeneratedColumn<int> fixedCents = GeneratedColumn<int>(
    'fixed_cents',
    aliasedName,
    true,
    check: () => ComparableExpr(fixedCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentPointsMeta = const VerificationMeta(
    'percentPoints',
  );
  @override
  late final GeneratedColumn<int> percentPoints = GeneratedColumn<int>(
    'percent_points',
    aliasedName,
    true,
    check: () => ComparableExpr(percentPoints).isBetweenValues(1, 10000),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    template,
    position,
    name,
    icon,
    colour,
    kind,
    fixedCents,
    percentPoints,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_divides';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateDivide> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    } else if (isInserting) {
      context.missing(_templateMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('fixed_cents')) {
      context.handle(
        _fixedCentsMeta,
        fixedCents.isAcceptableOrUnknown(data['fixed_cents']!, _fixedCentsMeta),
      );
    }
    if (data.containsKey('percent_points')) {
      context.handle(
        _percentPointsMeta,
        percentPoints.isAcceptableOrUnknown(
          data['percent_points']!,
          _percentPointsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateDivide map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateDivide(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: $TemplateDividesTable.$convertericon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}icon'],
        )!,
      ),
      colour: $TemplateDividesTable.$convertercolour.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colour'],
        )!,
      ),
      kind: $TemplateDividesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      fixedCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_cents'],
      ),
      percentPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_points'],
      ),
    );
  }

  @override
  $TemplateDividesTable createAlias(String alias) {
    return $TemplateDividesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DivideIcon, String, String> $convertericon =
      const EnumNameConverter<DivideIcon>(DivideIcon.values);
  static JsonTypeConverter2<DivideColour, String, String> $convertercolour =
      const EnumNameConverter<DivideColour>(DivideColour.values);
  static JsonTypeConverter2<DivideKind, String, String> $converterkind =
      const EnumNameConverter<DivideKind>(DivideKind.values);
}

class TemplateDivide extends DataClass implements Insertable<TemplateDivide> {
  final int id;
  final int template;
  final int position;
  final String name;
  final DivideIcon icon;
  final DivideColour colour;
  final DivideKind kind;
  final int? fixedCents;
  final int? percentPoints;
  const TemplateDivide({
    required this.id,
    required this.template,
    required this.position,
    required this.name,
    required this.icon,
    required this.colour,
    required this.kind,
    this.fixedCents,
    this.percentPoints,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template'] = Variable<int>(template);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    {
      map['icon'] = Variable<String>(
        $TemplateDividesTable.$convertericon.toSql(icon),
      );
    }
    {
      map['colour'] = Variable<String>(
        $TemplateDividesTable.$convertercolour.toSql(colour),
      );
    }
    {
      map['kind'] = Variable<String>(
        $TemplateDividesTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || fixedCents != null) {
      map['fixed_cents'] = Variable<int>(fixedCents);
    }
    if (!nullToAbsent || percentPoints != null) {
      map['percent_points'] = Variable<int>(percentPoints);
    }
    return map;
  }

  TemplateDividesCompanion toCompanion(bool nullToAbsent) {
    return TemplateDividesCompanion(
      id: Value(id),
      template: Value(template),
      position: Value(position),
      name: Value(name),
      icon: Value(icon),
      colour: Value(colour),
      kind: Value(kind),
      fixedCents: fixedCents == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedCents),
      percentPoints: percentPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(percentPoints),
    );
  }

  factory TemplateDivide.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateDivide(
      id: serializer.fromJson<int>(json['id']),
      template: serializer.fromJson<int>(json['template']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      icon: $TemplateDividesTable.$convertericon.fromJson(
        serializer.fromJson<String>(json['icon']),
      ),
      colour: $TemplateDividesTable.$convertercolour.fromJson(
        serializer.fromJson<String>(json['colour']),
      ),
      kind: $TemplateDividesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      fixedCents: serializer.fromJson<int?>(json['fixedCents']),
      percentPoints: serializer.fromJson<int?>(json['percentPoints']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'template': serializer.toJson<int>(template),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(
        $TemplateDividesTable.$convertericon.toJson(icon),
      ),
      'colour': serializer.toJson<String>(
        $TemplateDividesTable.$convertercolour.toJson(colour),
      ),
      'kind': serializer.toJson<String>(
        $TemplateDividesTable.$converterkind.toJson(kind),
      ),
      'fixedCents': serializer.toJson<int?>(fixedCents),
      'percentPoints': serializer.toJson<int?>(percentPoints),
    };
  }

  TemplateDivide copyWith({
    int? id,
    int? template,
    int? position,
    String? name,
    DivideIcon? icon,
    DivideColour? colour,
    DivideKind? kind,
    Value<int?> fixedCents = const Value.absent(),
    Value<int?> percentPoints = const Value.absent(),
  }) => TemplateDivide(
    id: id ?? this.id,
    template: template ?? this.template,
    position: position ?? this.position,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    colour: colour ?? this.colour,
    kind: kind ?? this.kind,
    fixedCents: fixedCents.present ? fixedCents.value : this.fixedCents,
    percentPoints: percentPoints.present
        ? percentPoints.value
        : this.percentPoints,
  );
  TemplateDivide copyWithCompanion(TemplateDividesCompanion data) {
    return TemplateDivide(
      id: data.id.present ? data.id.value : this.id,
      template: data.template.present ? data.template.value : this.template,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      colour: data.colour.present ? data.colour.value : this.colour,
      kind: data.kind.present ? data.kind.value : this.kind,
      fixedCents: data.fixedCents.present
          ? data.fixedCents.value
          : this.fixedCents,
      percentPoints: data.percentPoints.present
          ? data.percentPoints.value
          : this.percentPoints,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateDivide(')
          ..write('id: $id, ')
          ..write('template: $template, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fixedCents: $fixedCents, ')
          ..write('percentPoints: $percentPoints')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    template,
    position,
    name,
    icon,
    colour,
    kind,
    fixedCents,
    percentPoints,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateDivide &&
          other.id == this.id &&
          other.template == this.template &&
          other.position == this.position &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.colour == this.colour &&
          other.kind == this.kind &&
          other.fixedCents == this.fixedCents &&
          other.percentPoints == this.percentPoints);
}

class TemplateDividesCompanion extends UpdateCompanion<TemplateDivide> {
  final Value<int> id;
  final Value<int> template;
  final Value<int> position;
  final Value<String> name;
  final Value<DivideIcon> icon;
  final Value<DivideColour> colour;
  final Value<DivideKind> kind;
  final Value<int?> fixedCents;
  final Value<int?> percentPoints;
  const TemplateDividesCompanion({
    this.id = const Value.absent(),
    this.template = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.colour = const Value.absent(),
    this.kind = const Value.absent(),
    this.fixedCents = const Value.absent(),
    this.percentPoints = const Value.absent(),
  });
  TemplateDividesCompanion.insert({
    this.id = const Value.absent(),
    required int template,
    required int position,
    required String name,
    required DivideIcon icon,
    required DivideColour colour,
    required DivideKind kind,
    this.fixedCents = const Value.absent(),
    this.percentPoints = const Value.absent(),
  }) : template = Value(template),
       position = Value(position),
       name = Value(name),
       icon = Value(icon),
       colour = Value(colour),
       kind = Value(kind);
  static Insertable<TemplateDivide> custom({
    Expression<int>? id,
    Expression<int>? template,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? colour,
    Expression<String>? kind,
    Expression<int>? fixedCents,
    Expression<int>? percentPoints,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (template != null) 'template': template,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (colour != null) 'colour': colour,
      if (kind != null) 'kind': kind,
      if (fixedCents != null) 'fixed_cents': fixedCents,
      if (percentPoints != null) 'percent_points': percentPoints,
    });
  }

  TemplateDividesCompanion copyWith({
    Value<int>? id,
    Value<int>? template,
    Value<int>? position,
    Value<String>? name,
    Value<DivideIcon>? icon,
    Value<DivideColour>? colour,
    Value<DivideKind>? kind,
    Value<int?>? fixedCents,
    Value<int?>? percentPoints,
  }) {
    return TemplateDividesCompanion(
      id: id ?? this.id,
      template: template ?? this.template,
      position: position ?? this.position,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colour: colour ?? this.colour,
      kind: kind ?? this.kind,
      fixedCents: fixedCents ?? this.fixedCents,
      percentPoints: percentPoints ?? this.percentPoints,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (template.present) {
      map['template'] = Variable<int>(template.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(
        $TemplateDividesTable.$convertericon.toSql(icon.value),
      );
    }
    if (colour.present) {
      map['colour'] = Variable<String>(
        $TemplateDividesTable.$convertercolour.toSql(colour.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $TemplateDividesTable.$converterkind.toSql(kind.value),
      );
    }
    if (fixedCents.present) {
      map['fixed_cents'] = Variable<int>(fixedCents.value);
    }
    if (percentPoints.present) {
      map['percent_points'] = Variable<int>(percentPoints.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateDividesCompanion(')
          ..write('id: $id, ')
          ..write('template: $template, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fixedCents: $fixedCents, ')
          ..write('percentPoints: $percentPoints')
          ..write(')'))
        .toString();
  }
}

class $TemplateItemsTable extends TemplateItems
    with TableInfo<$TemplateItemsTable, TemplateItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _divideMeta = const VerificationMeta('divide');
  @override
  late final GeneratedColumn<int> divide = GeneratedColumn<int>(
    'divide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES template_divides (id) ON DELETE CASCADE',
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
  static const VerificationMeta _centsMeta = const VerificationMeta('cents');
  @override
  late final GeneratedColumn<int> cents = GeneratedColumn<int>(
    'cents',
    aliasedName,
    true,
    check: () => ComparableExpr(cents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, divide, name, cents];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('divide')) {
      context.handle(
        _divideMeta,
        divide.isAcceptableOrUnknown(data['divide']!, _divideMeta),
      );
    } else if (isInserting) {
      context.missing(_divideMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cents')) {
      context.handle(
        _centsMeta,
        cents.isAcceptableOrUnknown(data['cents']!, _centsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      divide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}divide'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cents'],
      ),
    );
  }

  @override
  $TemplateItemsTable createAlias(String alias) {
    return $TemplateItemsTable(attachedDatabase, alias);
  }
}

class TemplateItem extends DataClass implements Insertable<TemplateItem> {
  final int id;
  final int divide;
  final String name;

  /// Whole cents, or empty while the cost is not known.
  final int? cents;
  const TemplateItem({
    required this.id,
    required this.divide,
    required this.name,
    this.cents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['divide'] = Variable<int>(divide);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cents != null) {
      map['cents'] = Variable<int>(cents);
    }
    return map;
  }

  TemplateItemsCompanion toCompanion(bool nullToAbsent) {
    return TemplateItemsCompanion(
      id: Value(id),
      divide: Value(divide),
      name: Value(name),
      cents: cents == null && nullToAbsent
          ? const Value.absent()
          : Value(cents),
    );
  }

  factory TemplateItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateItem(
      id: serializer.fromJson<int>(json['id']),
      divide: serializer.fromJson<int>(json['divide']),
      name: serializer.fromJson<String>(json['name']),
      cents: serializer.fromJson<int?>(json['cents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'divide': serializer.toJson<int>(divide),
      'name': serializer.toJson<String>(name),
      'cents': serializer.toJson<int?>(cents),
    };
  }

  TemplateItem copyWith({
    int? id,
    int? divide,
    String? name,
    Value<int?> cents = const Value.absent(),
  }) => TemplateItem(
    id: id ?? this.id,
    divide: divide ?? this.divide,
    name: name ?? this.name,
    cents: cents.present ? cents.value : this.cents,
  );
  TemplateItem copyWithCompanion(TemplateItemsCompanion data) {
    return TemplateItem(
      id: data.id.present ? data.id.value : this.id,
      divide: data.divide.present ? data.divide.value : this.divide,
      name: data.name.present ? data.name.value : this.name,
      cents: data.cents.present ? data.cents.value : this.cents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateItem(')
          ..write('id: $id, ')
          ..write('divide: $divide, ')
          ..write('name: $name, ')
          ..write('cents: $cents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, divide, name, cents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateItem &&
          other.id == this.id &&
          other.divide == this.divide &&
          other.name == this.name &&
          other.cents == this.cents);
}

class TemplateItemsCompanion extends UpdateCompanion<TemplateItem> {
  final Value<int> id;
  final Value<int> divide;
  final Value<String> name;
  final Value<int?> cents;
  const TemplateItemsCompanion({
    this.id = const Value.absent(),
    this.divide = const Value.absent(),
    this.name = const Value.absent(),
    this.cents = const Value.absent(),
  });
  TemplateItemsCompanion.insert({
    this.id = const Value.absent(),
    required int divide,
    required String name,
    this.cents = const Value.absent(),
  }) : divide = Value(divide),
       name = Value(name);
  static Insertable<TemplateItem> custom({
    Expression<int>? id,
    Expression<int>? divide,
    Expression<String>? name,
    Expression<int>? cents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (divide != null) 'divide': divide,
      if (name != null) 'name': name,
      if (cents != null) 'cents': cents,
    });
  }

  TemplateItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? divide,
    Value<String>? name,
    Value<int?>? cents,
  }) {
    return TemplateItemsCompanion(
      id: id ?? this.id,
      divide: divide ?? this.divide,
      name: name ?? this.name,
      cents: cents ?? this.cents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (divide.present) {
      map['divide'] = Variable<int>(divide.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cents.present) {
      map['cents'] = Variable<int>(cents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateItemsCompanion(')
          ..write('id: $id, ')
          ..write('divide: $divide, ')
          ..write('name: $name, ')
          ..write('cents: $cents')
          ..write(')'))
        .toString();
  }
}

class $MonthsTable extends Months with TableInfo<$MonthsTable, MonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salaryCentsMeta = const VerificationMeta(
    'salaryCents',
  );
  @override
  late final GeneratedColumn<int> salaryCents = GeneratedColumn<int>(
    'salary_cents',
    aliasedName,
    true,
    check: () => ComparableExpr(salaryCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salaryAddedAtMeta = const VerificationMeta(
    'salaryAddedAt',
  );
  @override
  late final GeneratedColumn<DateTime> salaryAddedAt =
      GeneratedColumn<DateTime>(
        'salary_added_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _templateMeta = const VerificationMeta(
    'template',
  );
  @override
  late final GeneratedColumn<int> template = GeneratedColumn<int>(
    'template',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES templates (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    salaryCents,
    salaryAddedAt,
    template,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'months';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('salary_cents')) {
      context.handle(
        _salaryCentsMeta,
        salaryCents.isAcceptableOrUnknown(
          data['salary_cents']!,
          _salaryCentsMeta,
        ),
      );
    }
    if (data.containsKey('salary_added_at')) {
      context.handle(
        _salaryAddedAtMeta,
        salaryAddedAt.isAcceptableOrUnknown(
          data['salary_added_at']!,
          _salaryAddedAtMeta,
        ),
      );
    }
    if (data.containsKey('template')) {
      context.handle(
        _templateMeta,
        template.isAcceptableOrUnknown(data['template']!, _templateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      salaryCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_cents'],
      ),
      salaryAddedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}salary_added_at'],
      ),
      template: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template'],
      ),
    );
  }

  @override
  $MonthsTable createAlias(String alias) {
    return $MonthsTable(attachedDatabase, alias);
  }
}

class MonthRow extends DataClass implements Insertable<MonthRow> {
  /// Year and month as one number, for example 202612.
  final int id;

  /// Whole cents. Empty until the salary is added.
  final int? salaryCents;
  final DateTime? salaryAddedAt;

  /// The template its divides came from, only to know which one "Update
  /// template" means. The divides themselves are the month's own.
  final int? template;
  const MonthRow({
    required this.id,
    this.salaryCents,
    this.salaryAddedAt,
    this.template,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || salaryCents != null) {
      map['salary_cents'] = Variable<int>(salaryCents);
    }
    if (!nullToAbsent || salaryAddedAt != null) {
      map['salary_added_at'] = Variable<DateTime>(salaryAddedAt);
    }
    if (!nullToAbsent || template != null) {
      map['template'] = Variable<int>(template);
    }
    return map;
  }

  MonthsCompanion toCompanion(bool nullToAbsent) {
    return MonthsCompanion(
      id: Value(id),
      salaryCents: salaryCents == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryCents),
      salaryAddedAt: salaryAddedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryAddedAt),
      template: template == null && nullToAbsent
          ? const Value.absent()
          : Value(template),
    );
  }

  factory MonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthRow(
      id: serializer.fromJson<int>(json['id']),
      salaryCents: serializer.fromJson<int?>(json['salaryCents']),
      salaryAddedAt: serializer.fromJson<DateTime?>(json['salaryAddedAt']),
      template: serializer.fromJson<int?>(json['template']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'salaryCents': serializer.toJson<int?>(salaryCents),
      'salaryAddedAt': serializer.toJson<DateTime?>(salaryAddedAt),
      'template': serializer.toJson<int?>(template),
    };
  }

  MonthRow copyWith({
    int? id,
    Value<int?> salaryCents = const Value.absent(),
    Value<DateTime?> salaryAddedAt = const Value.absent(),
    Value<int?> template = const Value.absent(),
  }) => MonthRow(
    id: id ?? this.id,
    salaryCents: salaryCents.present ? salaryCents.value : this.salaryCents,
    salaryAddedAt: salaryAddedAt.present
        ? salaryAddedAt.value
        : this.salaryAddedAt,
    template: template.present ? template.value : this.template,
  );
  MonthRow copyWithCompanion(MonthsCompanion data) {
    return MonthRow(
      id: data.id.present ? data.id.value : this.id,
      salaryCents: data.salaryCents.present
          ? data.salaryCents.value
          : this.salaryCents,
      salaryAddedAt: data.salaryAddedAt.present
          ? data.salaryAddedAt.value
          : this.salaryAddedAt,
      template: data.template.present ? data.template.value : this.template,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthRow(')
          ..write('id: $id, ')
          ..write('salaryCents: $salaryCents, ')
          ..write('salaryAddedAt: $salaryAddedAt, ')
          ..write('template: $template')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, salaryCents, salaryAddedAt, template);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthRow &&
          other.id == this.id &&
          other.salaryCents == this.salaryCents &&
          other.salaryAddedAt == this.salaryAddedAt &&
          other.template == this.template);
}

class MonthsCompanion extends UpdateCompanion<MonthRow> {
  final Value<int> id;
  final Value<int?> salaryCents;
  final Value<DateTime?> salaryAddedAt;
  final Value<int?> template;
  const MonthsCompanion({
    this.id = const Value.absent(),
    this.salaryCents = const Value.absent(),
    this.salaryAddedAt = const Value.absent(),
    this.template = const Value.absent(),
  });
  MonthsCompanion.insert({
    this.id = const Value.absent(),
    this.salaryCents = const Value.absent(),
    this.salaryAddedAt = const Value.absent(),
    this.template = const Value.absent(),
  });
  static Insertable<MonthRow> custom({
    Expression<int>? id,
    Expression<int>? salaryCents,
    Expression<DateTime>? salaryAddedAt,
    Expression<int>? template,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (salaryCents != null) 'salary_cents': salaryCents,
      if (salaryAddedAt != null) 'salary_added_at': salaryAddedAt,
      if (template != null) 'template': template,
    });
  }

  MonthsCompanion copyWith({
    Value<int>? id,
    Value<int?>? salaryCents,
    Value<DateTime?>? salaryAddedAt,
    Value<int?>? template,
  }) {
    return MonthsCompanion(
      id: id ?? this.id,
      salaryCents: salaryCents ?? this.salaryCents,
      salaryAddedAt: salaryAddedAt ?? this.salaryAddedAt,
      template: template ?? this.template,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (salaryCents.present) {
      map['salary_cents'] = Variable<int>(salaryCents.value);
    }
    if (salaryAddedAt.present) {
      map['salary_added_at'] = Variable<DateTime>(salaryAddedAt.value);
    }
    if (template.present) {
      map['template'] = Variable<int>(template.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthsCompanion(')
          ..write('id: $id, ')
          ..write('salaryCents: $salaryCents, ')
          ..write('salaryAddedAt: $salaryAddedAt, ')
          ..write('template: $template')
          ..write(')'))
        .toString();
  }
}

class $IncomesTable extends Incomes with TableInfo<$IncomesTable, Income> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES months (id)',
    ),
  );
  static const VerificationMeta _centsMeta = const VerificationMeta('cents');
  @override
  late final GeneratedColumn<int> cents = GeneratedColumn<int>(
    'cents',
    aliasedName,
    false,
    check: () => ComparableExpr(cents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, month, cents, note, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incomes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Income> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('cents')) {
      context.handle(
        _centsMeta,
        cents.isAcceptableOrUnknown(data['cents']!, _centsMeta),
      );
    } else if (isInserting) {
      context.missing(_centsMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Income map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Income(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      cents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cents'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $IncomesTable createAlias(String alias) {
    return $IncomesTable(attachedDatabase, alias);
  }
}

class Income extends DataClass implements Insertable<Income> {
  final int id;
  final int month;

  /// Whole cents.
  final int cents;
  final String note;
  final DateTime addedAt;
  const Income({
    required this.id,
    required this.month,
    required this.cents,
    required this.note,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month'] = Variable<int>(month);
    map['cents'] = Variable<int>(cents);
    map['note'] = Variable<String>(note);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  IncomesCompanion toCompanion(bool nullToAbsent) {
    return IncomesCompanion(
      id: Value(id),
      month: Value(month),
      cents: Value(cents),
      note: Value(note),
      addedAt: Value(addedAt),
    );
  }

  factory Income.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Income(
      id: serializer.fromJson<int>(json['id']),
      month: serializer.fromJson<int>(json['month']),
      cents: serializer.fromJson<int>(json['cents']),
      note: serializer.fromJson<String>(json['note']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'month': serializer.toJson<int>(month),
      'cents': serializer.toJson<int>(cents),
      'note': serializer.toJson<String>(note),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  Income copyWith({
    int? id,
    int? month,
    int? cents,
    String? note,
    DateTime? addedAt,
  }) => Income(
    id: id ?? this.id,
    month: month ?? this.month,
    cents: cents ?? this.cents,
    note: note ?? this.note,
    addedAt: addedAt ?? this.addedAt,
  );
  Income copyWithCompanion(IncomesCompanion data) {
    return Income(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      cents: data.cents.present ? data.cents.value : this.cents,
      note: data.note.present ? data.note.value : this.note,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Income(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('cents: $cents, ')
          ..write('note: $note, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, month, cents, note, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Income &&
          other.id == this.id &&
          other.month == this.month &&
          other.cents == this.cents &&
          other.note == this.note &&
          other.addedAt == this.addedAt);
}

class IncomesCompanion extends UpdateCompanion<Income> {
  final Value<int> id;
  final Value<int> month;
  final Value<int> cents;
  final Value<String> note;
  final Value<DateTime> addedAt;
  const IncomesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.cents = const Value.absent(),
    this.note = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  IncomesCompanion.insert({
    this.id = const Value.absent(),
    required int month,
    required int cents,
    required String note,
    required DateTime addedAt,
  }) : month = Value(month),
       cents = Value(cents),
       note = Value(note),
       addedAt = Value(addedAt);
  static Insertable<Income> custom({
    Expression<int>? id,
    Expression<int>? month,
    Expression<int>? cents,
    Expression<String>? note,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (cents != null) 'cents': cents,
      if (note != null) 'note': note,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  IncomesCompanion copyWith({
    Value<int>? id,
    Value<int>? month,
    Value<int>? cents,
    Value<String>? note,
    Value<DateTime>? addedAt,
  }) {
    return IncomesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      cents: cents ?? this.cents,
      note: note ?? this.note,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (cents.present) {
      map['cents'] = Variable<int>(cents.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('cents: $cents, ')
          ..write('note: $note, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $DividesTable extends Divides with TableInfo<$DividesTable, Divide> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DividesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES months (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  late final GeneratedColumnWithTypeConverter<DivideIcon, String> icon =
      GeneratedColumn<String>(
        'icon',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideIcon>($DividesTable.$convertericon);
  @override
  late final GeneratedColumnWithTypeConverter<DivideColour, String> colour =
      GeneratedColumn<String>(
        'colour',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideColour>($DividesTable.$convertercolour);
  @override
  late final GeneratedColumnWithTypeConverter<DivideKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DivideKind>($DividesTable.$converterkind);
  static const VerificationMeta _fixedCentsMeta = const VerificationMeta(
    'fixedCents',
  );
  @override
  late final GeneratedColumn<int> fixedCents = GeneratedColumn<int>(
    'fixed_cents',
    aliasedName,
    true,
    check: () => ComparableExpr(fixedCents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentPointsMeta = const VerificationMeta(
    'percentPoints',
  );
  @override
  late final GeneratedColumn<int> percentPoints = GeneratedColumn<int>(
    'percent_points',
    aliasedName,
    true,
    check: () => ComparableExpr(percentPoints).isBetweenValues(1, 10000),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    position,
    name,
    icon,
    colour,
    kind,
    fixedCents,
    percentPoints,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'divides';
  @override
  VerificationContext validateIntegrity(
    Insertable<Divide> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('fixed_cents')) {
      context.handle(
        _fixedCentsMeta,
        fixedCents.isAcceptableOrUnknown(data['fixed_cents']!, _fixedCentsMeta),
      );
    }
    if (data.containsKey('percent_points')) {
      context.handle(
        _percentPointsMeta,
        percentPoints.isAcceptableOrUnknown(
          data['percent_points']!,
          _percentPointsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Divide map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Divide(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: $DividesTable.$convertericon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}icon'],
        )!,
      ),
      colour: $DividesTable.$convertercolour.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}colour'],
        )!,
      ),
      kind: $DividesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      fixedCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed_cents'],
      ),
      percentPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_points'],
      ),
    );
  }

  @override
  $DividesTable createAlias(String alias) {
    return $DividesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DivideIcon, String, String> $convertericon =
      const EnumNameConverter<DivideIcon>(DivideIcon.values);
  static JsonTypeConverter2<DivideColour, String, String> $convertercolour =
      const EnumNameConverter<DivideColour>(DivideColour.values);
  static JsonTypeConverter2<DivideKind, String, String> $converterkind =
      const EnumNameConverter<DivideKind>(DivideKind.values);
}

class Divide extends DataClass implements Insertable<Divide> {
  final int id;
  final int month;

  /// Place in the list, lowest first.
  final int position;
  final String name;
  final DivideIcon icon;
  final DivideColour colour;
  final DivideKind kind;

  /// Whole cents. Empty when the divide is a percentage, or Auto.
  final int? fixedCents;

  /// Hundredths of a percent of the month's income, so 12.5% is 1250. Empty
  /// when the divide is a fixed amount, or Auto.
  final int? percentPoints;
  const Divide({
    required this.id,
    required this.month,
    required this.position,
    required this.name,
    required this.icon,
    required this.colour,
    required this.kind,
    this.fixedCents,
    this.percentPoints,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month'] = Variable<int>(month);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    {
      map['icon'] = Variable<String>($DividesTable.$convertericon.toSql(icon));
    }
    {
      map['colour'] = Variable<String>(
        $DividesTable.$convertercolour.toSql(colour),
      );
    }
    {
      map['kind'] = Variable<String>($DividesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || fixedCents != null) {
      map['fixed_cents'] = Variable<int>(fixedCents);
    }
    if (!nullToAbsent || percentPoints != null) {
      map['percent_points'] = Variable<int>(percentPoints);
    }
    return map;
  }

  DividesCompanion toCompanion(bool nullToAbsent) {
    return DividesCompanion(
      id: Value(id),
      month: Value(month),
      position: Value(position),
      name: Value(name),
      icon: Value(icon),
      colour: Value(colour),
      kind: Value(kind),
      fixedCents: fixedCents == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedCents),
      percentPoints: percentPoints == null && nullToAbsent
          ? const Value.absent()
          : Value(percentPoints),
    );
  }

  factory Divide.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Divide(
      id: serializer.fromJson<int>(json['id']),
      month: serializer.fromJson<int>(json['month']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      icon: $DividesTable.$convertericon.fromJson(
        serializer.fromJson<String>(json['icon']),
      ),
      colour: $DividesTable.$convertercolour.fromJson(
        serializer.fromJson<String>(json['colour']),
      ),
      kind: $DividesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      fixedCents: serializer.fromJson<int?>(json['fixedCents']),
      percentPoints: serializer.fromJson<int?>(json['percentPoints']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'month': serializer.toJson<int>(month),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(
        $DividesTable.$convertericon.toJson(icon),
      ),
      'colour': serializer.toJson<String>(
        $DividesTable.$convertercolour.toJson(colour),
      ),
      'kind': serializer.toJson<String>(
        $DividesTable.$converterkind.toJson(kind),
      ),
      'fixedCents': serializer.toJson<int?>(fixedCents),
      'percentPoints': serializer.toJson<int?>(percentPoints),
    };
  }

  Divide copyWith({
    int? id,
    int? month,
    int? position,
    String? name,
    DivideIcon? icon,
    DivideColour? colour,
    DivideKind? kind,
    Value<int?> fixedCents = const Value.absent(),
    Value<int?> percentPoints = const Value.absent(),
  }) => Divide(
    id: id ?? this.id,
    month: month ?? this.month,
    position: position ?? this.position,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    colour: colour ?? this.colour,
    kind: kind ?? this.kind,
    fixedCents: fixedCents.present ? fixedCents.value : this.fixedCents,
    percentPoints: percentPoints.present
        ? percentPoints.value
        : this.percentPoints,
  );
  Divide copyWithCompanion(DividesCompanion data) {
    return Divide(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      colour: data.colour.present ? data.colour.value : this.colour,
      kind: data.kind.present ? data.kind.value : this.kind,
      fixedCents: data.fixedCents.present
          ? data.fixedCents.value
          : this.fixedCents,
      percentPoints: data.percentPoints.present
          ? data.percentPoints.value
          : this.percentPoints,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Divide(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fixedCents: $fixedCents, ')
          ..write('percentPoints: $percentPoints')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    month,
    position,
    name,
    icon,
    colour,
    kind,
    fixedCents,
    percentPoints,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Divide &&
          other.id == this.id &&
          other.month == this.month &&
          other.position == this.position &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.colour == this.colour &&
          other.kind == this.kind &&
          other.fixedCents == this.fixedCents &&
          other.percentPoints == this.percentPoints);
}

class DividesCompanion extends UpdateCompanion<Divide> {
  final Value<int> id;
  final Value<int> month;
  final Value<int> position;
  final Value<String> name;
  final Value<DivideIcon> icon;
  final Value<DivideColour> colour;
  final Value<DivideKind> kind;
  final Value<int?> fixedCents;
  final Value<int?> percentPoints;
  const DividesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.colour = const Value.absent(),
    this.kind = const Value.absent(),
    this.fixedCents = const Value.absent(),
    this.percentPoints = const Value.absent(),
  });
  DividesCompanion.insert({
    this.id = const Value.absent(),
    required int month,
    required int position,
    required String name,
    required DivideIcon icon,
    required DivideColour colour,
    required DivideKind kind,
    this.fixedCents = const Value.absent(),
    this.percentPoints = const Value.absent(),
  }) : month = Value(month),
       position = Value(position),
       name = Value(name),
       icon = Value(icon),
       colour = Value(colour),
       kind = Value(kind);
  static Insertable<Divide> custom({
    Expression<int>? id,
    Expression<int>? month,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? colour,
    Expression<String>? kind,
    Expression<int>? fixedCents,
    Expression<int>? percentPoints,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (colour != null) 'colour': colour,
      if (kind != null) 'kind': kind,
      if (fixedCents != null) 'fixed_cents': fixedCents,
      if (percentPoints != null) 'percent_points': percentPoints,
    });
  }

  DividesCompanion copyWith({
    Value<int>? id,
    Value<int>? month,
    Value<int>? position,
    Value<String>? name,
    Value<DivideIcon>? icon,
    Value<DivideColour>? colour,
    Value<DivideKind>? kind,
    Value<int?>? fixedCents,
    Value<int?>? percentPoints,
  }) {
    return DividesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      position: position ?? this.position,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colour: colour ?? this.colour,
      kind: kind ?? this.kind,
      fixedCents: fixedCents ?? this.fixedCents,
      percentPoints: percentPoints ?? this.percentPoints,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(
        $DividesTable.$convertericon.toSql(icon.value),
      );
    }
    if (colour.present) {
      map['colour'] = Variable<String>(
        $DividesTable.$convertercolour.toSql(colour.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $DividesTable.$converterkind.toSql(kind.value),
      );
    }
    if (fixedCents.present) {
      map['fixed_cents'] = Variable<int>(fixedCents.value);
    }
    if (percentPoints.present) {
      map['percent_points'] = Variable<int>(percentPoints.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DividesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('colour: $colour, ')
          ..write('kind: $kind, ')
          ..write('fixedCents: $fixedCents, ')
          ..write('percentPoints: $percentPoints')
          ..write(')'))
        .toString();
  }
}

class $SubItemsTable extends SubItems with TableInfo<$SubItemsTable, SubItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _divideMeta = const VerificationMeta('divide');
  @override
  late final GeneratedColumn<int> divide = GeneratedColumn<int>(
    'divide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES divides (id) ON DELETE CASCADE',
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
  static const VerificationMeta _centsMeta = const VerificationMeta('cents');
  @override
  late final GeneratedColumn<int> cents = GeneratedColumn<int>(
    'cents',
    aliasedName,
    true,
    check: () => ComparableExpr(cents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, divide, name, cents];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sub_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('divide')) {
      context.handle(
        _divideMeta,
        divide.isAcceptableOrUnknown(data['divide']!, _divideMeta),
      );
    } else if (isInserting) {
      context.missing(_divideMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cents')) {
      context.handle(
        _centsMeta,
        cents.isAcceptableOrUnknown(data['cents']!, _centsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      divide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}divide'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cents'],
      ),
    );
  }

  @override
  $SubItemsTable createAlias(String alias) {
    return $SubItemsTable(attachedDatabase, alias);
  }
}

class SubItem extends DataClass implements Insertable<SubItem> {
  final int id;
  final int divide;
  final String name;

  /// Whole cents, or empty while the owner does not know the cost yet.
  final int? cents;
  const SubItem({
    required this.id,
    required this.divide,
    required this.name,
    this.cents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['divide'] = Variable<int>(divide);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cents != null) {
      map['cents'] = Variable<int>(cents);
    }
    return map;
  }

  SubItemsCompanion toCompanion(bool nullToAbsent) {
    return SubItemsCompanion(
      id: Value(id),
      divide: Value(divide),
      name: Value(name),
      cents: cents == null && nullToAbsent
          ? const Value.absent()
          : Value(cents),
    );
  }

  factory SubItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubItem(
      id: serializer.fromJson<int>(json['id']),
      divide: serializer.fromJson<int>(json['divide']),
      name: serializer.fromJson<String>(json['name']),
      cents: serializer.fromJson<int?>(json['cents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'divide': serializer.toJson<int>(divide),
      'name': serializer.toJson<String>(name),
      'cents': serializer.toJson<int?>(cents),
    };
  }

  SubItem copyWith({
    int? id,
    int? divide,
    String? name,
    Value<int?> cents = const Value.absent(),
  }) => SubItem(
    id: id ?? this.id,
    divide: divide ?? this.divide,
    name: name ?? this.name,
    cents: cents.present ? cents.value : this.cents,
  );
  SubItem copyWithCompanion(SubItemsCompanion data) {
    return SubItem(
      id: data.id.present ? data.id.value : this.id,
      divide: data.divide.present ? data.divide.value : this.divide,
      name: data.name.present ? data.name.value : this.name,
      cents: data.cents.present ? data.cents.value : this.cents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubItem(')
          ..write('id: $id, ')
          ..write('divide: $divide, ')
          ..write('name: $name, ')
          ..write('cents: $cents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, divide, name, cents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubItem &&
          other.id == this.id &&
          other.divide == this.divide &&
          other.name == this.name &&
          other.cents == this.cents);
}

class SubItemsCompanion extends UpdateCompanion<SubItem> {
  final Value<int> id;
  final Value<int> divide;
  final Value<String> name;
  final Value<int?> cents;
  const SubItemsCompanion({
    this.id = const Value.absent(),
    this.divide = const Value.absent(),
    this.name = const Value.absent(),
    this.cents = const Value.absent(),
  });
  SubItemsCompanion.insert({
    this.id = const Value.absent(),
    required int divide,
    required String name,
    this.cents = const Value.absent(),
  }) : divide = Value(divide),
       name = Value(name);
  static Insertable<SubItem> custom({
    Expression<int>? id,
    Expression<int>? divide,
    Expression<String>? name,
    Expression<int>? cents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (divide != null) 'divide': divide,
      if (name != null) 'name': name,
      if (cents != null) 'cents': cents,
    });
  }

  SubItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? divide,
    Value<String>? name,
    Value<int?>? cents,
  }) {
    return SubItemsCompanion(
      id: id ?? this.id,
      divide: divide ?? this.divide,
      name: name ?? this.name,
      cents: cents ?? this.cents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (divide.present) {
      map['divide'] = Variable<int>(divide.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cents.present) {
      map['cents'] = Variable<int>(cents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubItemsCompanion(')
          ..write('id: $id, ')
          ..write('divide: $divide, ')
          ..write('name: $name, ')
          ..write('cents: $cents')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES months (id)',
    ),
  );
  static const VerificationMeta _divideMeta = const VerificationMeta('divide');
  @override
  late final GeneratedColumn<int> divide = GeneratedColumn<int>(
    'divide',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES divides (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<int> item = GeneratedColumn<int>(
    'item',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sub_items (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _centsMeta = const VerificationMeta('cents');
  @override
  late final GeneratedColumn<int> cents = GeneratedColumn<int>(
    'cents',
    aliasedName,
    false,
    check: () => ComparableExpr(cents).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isReturnMeta = const VerificationMeta(
    'isReturn',
  );
  @override
  late final GeneratedColumn<bool> isReturn = GeneratedColumn<bool>(
    'is_return',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_return" IN (0, 1))',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    divide,
    item,
    cents,
    isReturn,
    day,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('divide')) {
      context.handle(
        _divideMeta,
        divide.isAcceptableOrUnknown(data['divide']!, _divideMeta),
      );
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    }
    if (data.containsKey('cents')) {
      context.handle(
        _centsMeta,
        cents.isAcceptableOrUnknown(data['cents']!, _centsMeta),
      );
    } else if (isInserting) {
      context.missing(_centsMeta);
    }
    if (data.containsKey('is_return')) {
      context.handle(
        _isReturnMeta,
        isReturn.isAcceptableOrUnknown(data['is_return']!, _isReturnMeta),
      );
    } else if (isInserting) {
      context.missing(_isReturnMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      divide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}divide'],
      ),
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item'],
      ),
      cents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cents'],
      )!,
      isReturn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_return'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class Entry extends DataClass implements Insertable<Entry> {
  final int id;

  /// The month whose money it was, which can differ from the month of [day].
  final int month;

  /// Empty when it belongs to no divide. Removing a divide or a sub-item must
  /// never remove the money that was spent.
  final int? divide;
  final int? item;

  /// Whole cents, always above zero.
  final int cents;

  /// True when the money came back, such as money taken out of savings.
  final bool isReturn;

  /// The calendar day as one number, for example 20261225, so it stays the
  /// same day in every time zone.
  final int day;
  final String note;
  const Entry({
    required this.id,
    required this.month,
    this.divide,
    this.item,
    required this.cents,
    required this.isReturn,
    required this.day,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month'] = Variable<int>(month);
    if (!nullToAbsent || divide != null) {
      map['divide'] = Variable<int>(divide);
    }
    if (!nullToAbsent || item != null) {
      map['item'] = Variable<int>(item);
    }
    map['cents'] = Variable<int>(cents);
    map['is_return'] = Variable<bool>(isReturn);
    map['day'] = Variable<int>(day);
    map['note'] = Variable<String>(note);
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      month: Value(month),
      divide: divide == null && nullToAbsent
          ? const Value.absent()
          : Value(divide),
      item: item == null && nullToAbsent ? const Value.absent() : Value(item),
      cents: Value(cents),
      isReturn: Value(isReturn),
      day: Value(day),
      note: Value(note),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<int>(json['id']),
      month: serializer.fromJson<int>(json['month']),
      divide: serializer.fromJson<int?>(json['divide']),
      item: serializer.fromJson<int?>(json['item']),
      cents: serializer.fromJson<int>(json['cents']),
      isReturn: serializer.fromJson<bool>(json['isReturn']),
      day: serializer.fromJson<int>(json['day']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'month': serializer.toJson<int>(month),
      'divide': serializer.toJson<int?>(divide),
      'item': serializer.toJson<int?>(item),
      'cents': serializer.toJson<int>(cents),
      'isReturn': serializer.toJson<bool>(isReturn),
      'day': serializer.toJson<int>(day),
      'note': serializer.toJson<String>(note),
    };
  }

  Entry copyWith({
    int? id,
    int? month,
    Value<int?> divide = const Value.absent(),
    Value<int?> item = const Value.absent(),
    int? cents,
    bool? isReturn,
    int? day,
    String? note,
  }) => Entry(
    id: id ?? this.id,
    month: month ?? this.month,
    divide: divide.present ? divide.value : this.divide,
    item: item.present ? item.value : this.item,
    cents: cents ?? this.cents,
    isReturn: isReturn ?? this.isReturn,
    day: day ?? this.day,
    note: note ?? this.note,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      divide: data.divide.present ? data.divide.value : this.divide,
      item: data.item.present ? data.item.value : this.item,
      cents: data.cents.present ? data.cents.value : this.cents,
      isReturn: data.isReturn.present ? data.isReturn.value : this.isReturn,
      day: data.day.present ? data.day.value : this.day,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('divide: $divide, ')
          ..write('item: $item, ')
          ..write('cents: $cents, ')
          ..write('isReturn: $isReturn, ')
          ..write('day: $day, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, month, divide, item, cents, isReturn, day, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.month == this.month &&
          other.divide == this.divide &&
          other.item == this.item &&
          other.cents == this.cents &&
          other.isReturn == this.isReturn &&
          other.day == this.day &&
          other.note == this.note);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<int> id;
  final Value<int> month;
  final Value<int?> divide;
  final Value<int?> item;
  final Value<int> cents;
  final Value<bool> isReturn;
  final Value<int> day;
  final Value<String> note;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.divide = const Value.absent(),
    this.item = const Value.absent(),
    this.cents = const Value.absent(),
    this.isReturn = const Value.absent(),
    this.day = const Value.absent(),
    this.note = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.id = const Value.absent(),
    required int month,
    this.divide = const Value.absent(),
    this.item = const Value.absent(),
    required int cents,
    required bool isReturn,
    required int day,
    required String note,
  }) : month = Value(month),
       cents = Value(cents),
       isReturn = Value(isReturn),
       day = Value(day),
       note = Value(note);
  static Insertable<Entry> custom({
    Expression<int>? id,
    Expression<int>? month,
    Expression<int>? divide,
    Expression<int>? item,
    Expression<int>? cents,
    Expression<bool>? isReturn,
    Expression<int>? day,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (divide != null) 'divide': divide,
      if (item != null) 'item': item,
      if (cents != null) 'cents': cents,
      if (isReturn != null) 'is_return': isReturn,
      if (day != null) 'day': day,
      if (note != null) 'note': note,
    });
  }

  EntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? month,
    Value<int?>? divide,
    Value<int?>? item,
    Value<int>? cents,
    Value<bool>? isReturn,
    Value<int>? day,
    Value<String>? note,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      divide: divide ?? this.divide,
      item: item ?? this.item,
      cents: cents ?? this.cents,
      isReturn: isReturn ?? this.isReturn,
      day: day ?? this.day,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (divide.present) {
      map['divide'] = Variable<int>(divide.value);
    }
    if (item.present) {
      map['item'] = Variable<int>(item.value);
    }
    if (cents.present) {
      map['cents'] = Variable<int>(cents.value);
    }
    if (isReturn.present) {
      map['is_return'] = Variable<bool>(isReturn.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('divide: $divide, ')
          ..write('item: $item, ')
          ..write('cents: $cents, ')
          ..write('isReturn: $isReturn, ')
          ..write('day: $day, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String value;
  const Setting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? name, String? value}) =>
      Setting(name: name ?? this.name, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.name == this.name &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TemplatesTable templates = $TemplatesTable(this);
  late final $TemplateDividesTable templateDivides = $TemplateDividesTable(
    this,
  );
  late final $TemplateItemsTable templateItems = $TemplateItemsTable(this);
  late final $MonthsTable months = $MonthsTable(this);
  late final $IncomesTable incomes = $IncomesTable(this);
  late final $DividesTable divides = $DividesTable(this);
  late final $SubItemsTable subItems = $SubItemsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    templates,
    templateDivides,
    templateItems,
    months,
    incomes,
    divides,
    subItems,
    entries,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('template_divides', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'template_divides',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('template_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('months', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'divides',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sub_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'divides',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sub_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$TemplatesTableCreateCompanionBuilder = TemplatesCompanion Function({
  Value<int> id,
  required String name,
  required bool isDefault,
});
typedef $$TemplatesTableUpdateCompanionBuilder = TemplatesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> isDefault,
});

final class $$TemplatesTableReferences
    extends BaseReferences<_$AppDatabase, $TemplatesTable, Template> {
  $$TemplatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TemplateDividesTable, List<TemplateDivide>>
  _templateDividesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.templateDivides,
    aliasName: 'templates__id__template_divides__template',
  );

  $$TemplateDividesTableProcessedTableManager get templateDividesRefs {
    final manager = $$TemplateDividesTableTableManager(
      $_db,
      $_db.templateDivides,
    ).filter((f) => f.template.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _templateDividesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MonthsTable, List<MonthRow>> _monthsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.months,
    aliasName: 'templates__id__months__template',
  );

  $$MonthsTableProcessedTableManager get monthsRefs {
    final manager = $$MonthsTableTableManager(
      $_db,
      $_db.months,
    ).filter((f) => f.template.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_monthsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableFilterComposer({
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

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> templateDividesRefs(
    Expression<bool> Function($$TemplateDividesTableFilterComposer f) f,
  ) {
    final $$TemplateDividesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateDivides,
      getReferencedColumn: (t) => t.template,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateDividesTableFilterComposer(
            $db: $db,
            $table: $db.templateDivides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> monthsRefs(
    Expression<bool> Function($$MonthsTableFilterComposer f) f,
  ) {
    final $$MonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.template,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableFilterComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableOrderingComposer({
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

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplatesTable> {
  $$TemplatesTableAnnotationComposer({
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

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  Expression<T> templateDividesRefs<T extends Object>(
    Expression<T> Function($$TemplateDividesTableAnnotationComposer a) f,
  ) {
    final $$TemplateDividesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateDivides,
      getReferencedColumn: (t) => t.template,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateDividesTableAnnotationComposer(
            $db: $db,
            $table: $db.templateDivides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> monthsRefs<T extends Object>(
    Expression<T> Function($$MonthsTableAnnotationComposer a) f,
  ) {
    final $$MonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.template,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplatesTable,
          Template,
          $$TemplatesTableFilterComposer,
          $$TemplatesTableOrderingComposer,
          $$TemplatesTableAnnotationComposer,
          $$TemplatesTableCreateCompanionBuilder,
          $$TemplatesTableUpdateCompanionBuilder,
          (Template, $$TemplatesTableReferences),
          Template,
          PrefetchHooks Function({bool templateDividesRefs, bool monthsRefs})
        > {
  $$TemplatesTableTableManager(_$AppDatabase db, $TemplatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
          }) => TemplatesCompanion(id: id, name: name, isDefault: isDefault),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required bool isDefault,
              }) => TemplatesCompanion.insert(
                id: id,
                name: name,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplatesTable, Template>(table),
                  $$TemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({templateDividesRefs = false, monthsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (templateDividesRefs) db.templateDivides,
                    if (monthsRefs) db.months,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (templateDividesRefs)
                        await $_getPrefetchedDataByColumns<
                          Template,
                          $TemplatesTable,
                          TemplateDivide,
                          $TemplateDividesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TemplatesTableReferences
                              ._templateDividesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).templateDividesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template',
                          typedResults: items,
                        ),
                      if (monthsRefs)
                        await $_getPrefetchedDataByColumns<
                          Template,
                          $TemplatesTable,
                          MonthRow,
                          $MonthsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TemplatesTableReferences
                              ._monthsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).monthsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplatesTable,
      Template,
      $$TemplatesTableFilterComposer,
      $$TemplatesTableOrderingComposer,
      $$TemplatesTableAnnotationComposer,
      $$TemplatesTableCreateCompanionBuilder,
      $$TemplatesTableUpdateCompanionBuilder,
      (Template, $$TemplatesTableReferences),
      Template,
      PrefetchHooks Function({bool templateDividesRefs, bool monthsRefs})
    >;
typedef $$TemplateDividesTableCreateCompanionBuilder =
    TemplateDividesCompanion Function({
      Value<int> id,
      required int template,
      required int position,
      required String name,
      required DivideIcon icon,
      required DivideColour colour,
      required DivideKind kind,
      Value<int?> fixedCents,
      Value<int?> percentPoints,
    });
typedef $$TemplateDividesTableUpdateCompanionBuilder =
    TemplateDividesCompanion Function({
      Value<int> id,
      Value<int> template,
      Value<int> position,
      Value<String> name,
      Value<DivideIcon> icon,
      Value<DivideColour> colour,
      Value<DivideKind> kind,
      Value<int?> fixedCents,
      Value<int?> percentPoints,
    });

final class $$TemplateDividesTableReferences
    extends
        BaseReferences<_$AppDatabase, $TemplateDividesTable, TemplateDivide> {
  $$TemplateDividesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TemplatesTable _templateTable(_$AppDatabase db) =>
      db.templates.createAlias('template_divides__template__templates__id');

  $$TemplatesTableProcessedTableManager get template {
    final $_column = $_itemColumn<int>('template')!;

    final manager = $$TemplatesTableTableManager(
      $_db,
      $_db.templates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TemplateItemsTable, List<TemplateItem>>
  _templateItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.templateItems,
    aliasName: 'template_divides__id__template_items__divide',
  );

  $$TemplateItemsTableProcessedTableManager get templateItemsRefs {
    final manager = $$TemplateItemsTableTableManager(
      $_db,
      $_db.templateItems,
    ).filter((f) => f.divide.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_templateItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemplateDividesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateDividesTable> {
  $$TemplateDividesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DivideIcon, DivideIcon, String> get icon =>
      $composableBuilder(
        column: $table.icon,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DivideColour, DivideColour, String>
  get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DivideKind, DivideKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => ColumnFilters(column),
  );

  $$TemplatesTableFilterComposer get template {
    final $$TemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableFilterComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> templateItemsRefs(
    Expression<bool> Function($$TemplateItemsTableFilterComposer f) f,
  ) {
    final $$TemplateItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateItems,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateItemsTableFilterComposer(
            $db: $db,
            $table: $db.templateItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateDividesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateDividesTable> {
  $$TemplateDividesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => ColumnOrderings(column),
  );

  $$TemplatesTableOrderingComposer get template {
    final $$TemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateDividesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateDividesTable> {
  $$TemplateDividesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideIcon, String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideColour, String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => column,
  );

  $$TemplatesTableAnnotationComposer get template {
    final $$TemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> templateItemsRefs<T extends Object>(
    Expression<T> Function($$TemplateItemsTableAnnotationComposer a) f,
  ) {
    final $$TemplateItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.templateItems,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.templateItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateDividesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateDividesTable,
          TemplateDivide,
          $$TemplateDividesTableFilterComposer,
          $$TemplateDividesTableOrderingComposer,
          $$TemplateDividesTableAnnotationComposer,
          $$TemplateDividesTableCreateCompanionBuilder,
          $$TemplateDividesTableUpdateCompanionBuilder,
          (TemplateDivide, $$TemplateDividesTableReferences),
          TemplateDivide,
          PrefetchHooks Function({bool template, bool templateItemsRefs})
        > {
  $$TemplateDividesTableTableManager(
    _$AppDatabase db,
    $TemplateDividesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateDividesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateDividesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateDividesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> template = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DivideIcon> icon = const Value.absent(),
                Value<DivideColour> colour = const Value.absent(),
                Value<DivideKind> kind = const Value.absent(),
                Value<int?> fixedCents = const Value.absent(),
                Value<int?> percentPoints = const Value.absent(),
              }) => TemplateDividesCompanion(
                id: id,
                template: template,
                position: position,
                name: name,
                icon: icon,
                colour: colour,
                kind: kind,
                fixedCents: fixedCents,
                percentPoints: percentPoints,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int template,
                required int position,
                required String name,
                required DivideIcon icon,
                required DivideColour colour,
                required DivideKind kind,
                Value<int?> fixedCents = const Value.absent(),
                Value<int?> percentPoints = const Value.absent(),
              }) => TemplateDividesCompanion.insert(
                id: id,
                template: template,
                position: position,
                name: name,
                icon: icon,
                colour: colour,
                kind: kind,
                fixedCents: fixedCents,
                percentPoints: percentPoints,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateDividesTable, TemplateDivide>(table),
                  $$TemplateDividesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({template = false, templateItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (templateItemsRefs) db.templateItems,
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
                        if (template) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.template,
                            referencedTable: $$TemplateDividesTableReferences
                                ._templateTable(db),
                            referencedColumn: $$TemplateDividesTableReferences
                                ._templateTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (templateItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          TemplateDivide,
                          $TemplateDividesTable,
                          TemplateItem,
                          $TemplateItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TemplateDividesTableReferences
                              ._templateItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TemplateDividesTableReferences(
                                db,
                                table,
                                p0,
                              ).templateItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'divide',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TemplateDividesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateDividesTable,
      TemplateDivide,
      $$TemplateDividesTableFilterComposer,
      $$TemplateDividesTableOrderingComposer,
      $$TemplateDividesTableAnnotationComposer,
      $$TemplateDividesTableCreateCompanionBuilder,
      $$TemplateDividesTableUpdateCompanionBuilder,
      (TemplateDivide, $$TemplateDividesTableReferences),
      TemplateDivide,
      PrefetchHooks Function({bool template, bool templateItemsRefs})
    >;
typedef $$TemplateItemsTableCreateCompanionBuilder =
    TemplateItemsCompanion Function({
      Value<int> id,
      required int divide,
      required String name,
      Value<int?> cents,
    });
typedef $$TemplateItemsTableUpdateCompanionBuilder =
    TemplateItemsCompanion Function({
      Value<int> id,
      Value<int> divide,
      Value<String> name,
      Value<int?> cents,
    });

final class $$TemplateItemsTableReferences
    extends BaseReferences<_$AppDatabase, $TemplateItemsTable, TemplateItem> {
  $$TemplateItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TemplateDividesTable _divideTable(_$AppDatabase db) => db
      .templateDivides
      .createAlias('template_items__divide__template_divides__id');

  $$TemplateDividesTableProcessedTableManager get divide {
    final $_column = $_itemColumn<int>('divide')!;

    final manager = $$TemplateDividesTableTableManager(
      $_db,
      $_db.templateDivides,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_divideTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TemplateItemsTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateItemsTable> {
  $$TemplateItemsTableFilterComposer({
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

  ColumnFilters<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnFilters(column),
  );

  $$TemplateDividesTableFilterComposer get divide {
    final $$TemplateDividesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.templateDivides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateDividesTableFilterComposer(
            $db: $db,
            $table: $db.templateDivides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateItemsTable> {
  $$TemplateItemsTableOrderingComposer({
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

  ColumnOrderings<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnOrderings(column),
  );

  $$TemplateDividesTableOrderingComposer get divide {
    final $$TemplateDividesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.templateDivides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateDividesTableOrderingComposer(
            $db: $db,
            $table: $db.templateDivides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateItemsTable> {
  $$TemplateItemsTableAnnotationComposer({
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

  GeneratedColumn<int> get cents =>
      $composableBuilder(column: $table.cents, builder: (column) => column);

  $$TemplateDividesTableAnnotationComposer get divide {
    final $$TemplateDividesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.templateDivides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateDividesTableAnnotationComposer(
            $db: $db,
            $table: $db.templateDivides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TemplateItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateItemsTable,
          TemplateItem,
          $$TemplateItemsTableFilterComposer,
          $$TemplateItemsTableOrderingComposer,
          $$TemplateItemsTableAnnotationComposer,
          $$TemplateItemsTableCreateCompanionBuilder,
          $$TemplateItemsTableUpdateCompanionBuilder,
          (TemplateItem, $$TemplateItemsTableReferences),
          TemplateItem,
          PrefetchHooks Function({bool divide})
        > {
  $$TemplateItemsTableTableManager(_$AppDatabase db, $TemplateItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> divide = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> cents = const Value.absent(),
              }) => TemplateItemsCompanion(
                id: id,
                divide: divide,
                name: name,
                cents: cents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int divide,
                required String name,
                Value<int?> cents = const Value.absent(),
              }) => TemplateItemsCompanion.insert(
                id: id,
                divide: divide,
                name: name,
                cents: cents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateItemsTable, TemplateItem>(table),
                  $$TemplateItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({divide = false}) {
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
                    if (divide) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.divide,
                        referencedTable: $$TemplateItemsTableReferences
                            ._divideTable(db),
                        referencedColumn: $$TemplateItemsTableReferences
                            ._divideTable(db)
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

typedef $$TemplateItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateItemsTable,
      TemplateItem,
      $$TemplateItemsTableFilterComposer,
      $$TemplateItemsTableOrderingComposer,
      $$TemplateItemsTableAnnotationComposer,
      $$TemplateItemsTableCreateCompanionBuilder,
      $$TemplateItemsTableUpdateCompanionBuilder,
      (TemplateItem, $$TemplateItemsTableReferences),
      TemplateItem,
      PrefetchHooks Function({bool divide})
    >;
typedef $$MonthsTableCreateCompanionBuilder = MonthsCompanion Function({
  Value<int> id,
  Value<int?> salaryCents,
  Value<DateTime?> salaryAddedAt,
  Value<int?> template,
});
typedef $$MonthsTableUpdateCompanionBuilder = MonthsCompanion Function({
  Value<int> id,
  Value<int?> salaryCents,
  Value<DateTime?> salaryAddedAt,
  Value<int?> template,
});

final class $$MonthsTableReferences
    extends BaseReferences<_$AppDatabase, $MonthsTable, MonthRow> {
  $$MonthsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TemplatesTable _templateTable(_$AppDatabase db) =>
      db.templates.createAlias('months__template__templates__id');

  $$TemplatesTableProcessedTableManager? get template {
    final $_column = $_itemColumn<int>('template');
    if ($_column == null) return null;
    final manager = $$TemplatesTableTableManager(
      $_db,
      $_db.templates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$IncomesTable, List<Income>> _incomesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.incomes,
    aliasName: 'months__id__incomes__month',
  );

  $$IncomesTableProcessedTableManager get incomesRefs {
    final manager = $$IncomesTableTableManager(
      $_db,
      $_db.incomes,
    ).filter((f) => f.month.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_incomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DividesTable, List<Divide>> _dividesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.divides,
    aliasName: 'months__id__divides__month',
  );

  $$DividesTableProcessedTableManager get dividesRefs {
    final manager = $$DividesTableTableManager(
      $_db,
      $_db.divides,
    ).filter((f) => f.month.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dividesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'months__id__entries__month',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.month.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MonthsTableFilterComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableFilterComposer({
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

  ColumnFilters<int> get salaryCents => $composableBuilder(
    column: $table.salaryCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get salaryAddedAt => $composableBuilder(
    column: $table.salaryAddedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TemplatesTableFilterComposer get template {
    final $$TemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableFilterComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> incomesRefs(
    Expression<bool> Function($$IncomesTableFilterComposer f) f,
  ) {
    final $$IncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomes,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomesTableFilterComposer(
            $db: $db,
            $table: $db.incomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dividesRefs(
    Expression<bool> Function($$DividesTableFilterComposer f) f,
  ) {
    final $$DividesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableFilterComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableOrderingComposer({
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

  ColumnOrderings<int> get salaryCents => $composableBuilder(
    column: $table.salaryCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get salaryAddedAt => $composableBuilder(
    column: $table.salaryAddedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TemplatesTableOrderingComposer get template {
    final $$TemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthsTable> {
  $$MonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get salaryCents => $composableBuilder(
    column: $table.salaryCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get salaryAddedAt => $composableBuilder(
    column: $table.salaryAddedAt,
    builder: (column) => column,
  );

  $$TemplatesTableAnnotationComposer get template {
    final $$TemplatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.template,
      referencedTable: $db.templates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplatesTableAnnotationComposer(
            $db: $db,
            $table: $db.templates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> incomesRefs<T extends Object>(
    Expression<T> Function($$IncomesTableAnnotationComposer a) f,
  ) {
    final $$IncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.incomes,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.incomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dividesRefs<T extends Object>(
    Expression<T> Function($$DividesTableAnnotationComposer a) f,
  ) {
    final $$DividesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableAnnotationComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.month,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthsTable,
          MonthRow,
          $$MonthsTableFilterComposer,
          $$MonthsTableOrderingComposer,
          $$MonthsTableAnnotationComposer,
          $$MonthsTableCreateCompanionBuilder,
          $$MonthsTableUpdateCompanionBuilder,
          (MonthRow, $$MonthsTableReferences),
          MonthRow,
          PrefetchHooks Function({
            bool template,
            bool incomesRefs,
            bool dividesRefs,
            bool entriesRefs,
          })
        > {
  $$MonthsTableTableManager(_$AppDatabase db, $MonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> salaryCents = const Value.absent(),
                Value<DateTime?> salaryAddedAt = const Value.absent(),
                Value<int?> template = const Value.absent(),
              }) => MonthsCompanion(
                id: id,
                salaryCents: salaryCents,
                salaryAddedAt: salaryAddedAt,
                template: template,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> salaryCents = const Value.absent(),
                Value<DateTime?> salaryAddedAt = const Value.absent(),
                Value<int?> template = const Value.absent(),
              }) => MonthsCompanion.insert(
                id: id,
                salaryCents: salaryCents,
                salaryAddedAt: salaryAddedAt,
                template: template,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthsTable, MonthRow>(table),
                  $$MonthsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                template = false,
                incomesRefs = false,
                dividesRefs = false,
                entriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (incomesRefs) db.incomes,
                    if (dividesRefs) db.divides,
                    if (entriesRefs) db.entries,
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
                        if (template) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.template,
                            referencedTable: $$MonthsTableReferences
                                ._templateTable(db),
                            referencedColumn: $$MonthsTableReferences
                                ._templateTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (incomesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $MonthsTable,
                          Income,
                          $IncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthsTableReferences
                              ._incomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).incomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month',
                          typedResults: items,
                        ),
                      if (dividesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $MonthsTable,
                          Divide,
                          $DividesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthsTableReferences
                              ._dividesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).dividesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $MonthsTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthsTable,
      MonthRow,
      $$MonthsTableFilterComposer,
      $$MonthsTableOrderingComposer,
      $$MonthsTableAnnotationComposer,
      $$MonthsTableCreateCompanionBuilder,
      $$MonthsTableUpdateCompanionBuilder,
      (MonthRow, $$MonthsTableReferences),
      MonthRow,
      PrefetchHooks Function({
        bool template,
        bool incomesRefs,
        bool dividesRefs,
        bool entriesRefs,
      })
    >;
typedef $$IncomesTableCreateCompanionBuilder = IncomesCompanion Function({
  Value<int> id,
  required int month,
  required int cents,
  required String note,
  required DateTime addedAt,
});
typedef $$IncomesTableUpdateCompanionBuilder = IncomesCompanion Function({
  Value<int> id,
  Value<int> month,
  Value<int> cents,
  Value<String> note,
  Value<DateTime> addedAt,
});

final class $$IncomesTableReferences
    extends BaseReferences<_$AppDatabase, $IncomesTable, Income> {
  $$IncomesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthsTable _monthTable(_$AppDatabase db) =>
      db.months.createAlias('incomes__month__months__id');

  $$MonthsTableProcessedTableManager get month {
    final $_column = $_itemColumn<int>('month')!;

    final manager = $$MonthsTableTableManager(
      $_db,
      $_db.months,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IncomesTableFilterComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableFilterComposer({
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

  ColumnFilters<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthsTableFilterComposer get month {
    final $$MonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableFilterComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableOrderingComposer({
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

  ColumnOrderings<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthsTableOrderingComposer get month {
    final $$MonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableOrderingComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cents =>
      $composableBuilder(column: $table.cents, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  $$MonthsTableAnnotationComposer get month {
    final $$MonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomesTable,
          Income,
          $$IncomesTableFilterComposer,
          $$IncomesTableOrderingComposer,
          $$IncomesTableAnnotationComposer,
          $$IncomesTableCreateCompanionBuilder,
          $$IncomesTableUpdateCompanionBuilder,
          (Income, $$IncomesTableReferences),
          Income,
          PrefetchHooks Function({bool month})
        > {
  $$IncomesTableTableManager(_$AppDatabase db, $IncomesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int> cents = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => IncomesCompanion(
                id: id,
                month: month,
                cents: cents,
                note: note,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int month,
                required int cents,
                required String note,
                required DateTime addedAt,
              }) => IncomesCompanion.insert(
                id: id,
                month: month,
                cents: cents,
                note: note,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomesTable, Income>(table),
                  $$IncomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({month = false}) {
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
                    if (month) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.month,
                        referencedTable: $$IncomesTableReferences._monthTable(
                          db,
                        ),
                        referencedColumn: $$IncomesTableReferences
                            ._monthTable(db)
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

typedef $$IncomesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomesTable,
      Income,
      $$IncomesTableFilterComposer,
      $$IncomesTableOrderingComposer,
      $$IncomesTableAnnotationComposer,
      $$IncomesTableCreateCompanionBuilder,
      $$IncomesTableUpdateCompanionBuilder,
      (Income, $$IncomesTableReferences),
      Income,
      PrefetchHooks Function({bool month})
    >;
typedef $$DividesTableCreateCompanionBuilder = DividesCompanion Function({
  Value<int> id,
  required int month,
  required int position,
  required String name,
  required DivideIcon icon,
  required DivideColour colour,
  required DivideKind kind,
  Value<int?> fixedCents,
  Value<int?> percentPoints,
});
typedef $$DividesTableUpdateCompanionBuilder = DividesCompanion Function({
  Value<int> id,
  Value<int> month,
  Value<int> position,
  Value<String> name,
  Value<DivideIcon> icon,
  Value<DivideColour> colour,
  Value<DivideKind> kind,
  Value<int?> fixedCents,
  Value<int?> percentPoints,
});

final class $$DividesTableReferences
    extends BaseReferences<_$AppDatabase, $DividesTable, Divide> {
  $$DividesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthsTable _monthTable(_$AppDatabase db) =>
      db.months.createAlias('divides__month__months__id');

  $$MonthsTableProcessedTableManager get month {
    final $_column = $_itemColumn<int>('month')!;

    final manager = $$MonthsTableTableManager(
      $_db,
      $_db.months,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubItemsTable, List<SubItem>> _subItemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.subItems,
    aliasName: 'divides__id__sub_items__divide',
  );

  $$SubItemsTableProcessedTableManager get subItemsRefs {
    final manager = $$SubItemsTableTableManager(
      $_db,
      $_db.subItems,
    ).filter((f) => f.divide.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_subItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'divides__id__entries__divide',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.divide.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DividesTableFilterComposer
    extends Composer<_$AppDatabase, $DividesTable> {
  $$DividesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DivideIcon, DivideIcon, String> get icon =>
      $composableBuilder(
        column: $table.icon,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DivideColour, DivideColour, String>
  get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DivideKind, DivideKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthsTableFilterComposer get month {
    final $$MonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableFilterComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subItemsRefs(
    Expression<bool> Function($$SubItemsTableFilterComposer f) f,
  ) {
    final $$SubItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subItems,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubItemsTableFilterComposer(
            $db: $db,
            $table: $db.subItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DividesTableOrderingComposer
    extends Composer<_$AppDatabase, $DividesTable> {
  $$DividesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthsTableOrderingComposer get month {
    final $$MonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableOrderingComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DividesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DividesTable> {
  $$DividesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideIcon, String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideColour, String> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DivideKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get fixedCents => $composableBuilder(
    column: $table.fixedCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get percentPoints => $composableBuilder(
    column: $table.percentPoints,
    builder: (column) => column,
  );

  $$MonthsTableAnnotationComposer get month {
    final $$MonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subItemsRefs<T extends Object>(
    Expression<T> Function($$SubItemsTableAnnotationComposer a) f,
  ) {
    final $$SubItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subItems,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.divide,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DividesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DividesTable,
          Divide,
          $$DividesTableFilterComposer,
          $$DividesTableOrderingComposer,
          $$DividesTableAnnotationComposer,
          $$DividesTableCreateCompanionBuilder,
          $$DividesTableUpdateCompanionBuilder,
          (Divide, $$DividesTableReferences),
          Divide,
          PrefetchHooks Function({
            bool month,
            bool subItemsRefs,
            bool entriesRefs,
          })
        > {
  $$DividesTableTableManager(_$AppDatabase db, $DividesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DividesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DividesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DividesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DivideIcon> icon = const Value.absent(),
                Value<DivideColour> colour = const Value.absent(),
                Value<DivideKind> kind = const Value.absent(),
                Value<int?> fixedCents = const Value.absent(),
                Value<int?> percentPoints = const Value.absent(),
              }) => DividesCompanion(
                id: id,
                month: month,
                position: position,
                name: name,
                icon: icon,
                colour: colour,
                kind: kind,
                fixedCents: fixedCents,
                percentPoints: percentPoints,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int month,
                required int position,
                required String name,
                required DivideIcon icon,
                required DivideColour colour,
                required DivideKind kind,
                Value<int?> fixedCents = const Value.absent(),
                Value<int?> percentPoints = const Value.absent(),
              }) => DividesCompanion.insert(
                id: id,
                month: month,
                position: position,
                name: name,
                icon: icon,
                colour: colour,
                kind: kind,
                fixedCents: fixedCents,
                percentPoints: percentPoints,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DividesTable, Divide>(table),
                  $$DividesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({month = false, subItemsRefs = false, entriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subItemsRefs) db.subItems,
                    if (entriesRefs) db.entries,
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
                        if (month) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.month,
                            referencedTable: $$DividesTableReferences
                                ._monthTable(db),
                            referencedColumn: $$DividesTableReferences
                                ._monthTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Divide,
                          $DividesTable,
                          SubItem,
                          $SubItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DividesTableReferences
                              ._subItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DividesTableReferences(
                                db,
                                table,
                                p0,
                              ).subItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'divide',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Divide,
                          $DividesTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DividesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DividesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'divide',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DividesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DividesTable,
      Divide,
      $$DividesTableFilterComposer,
      $$DividesTableOrderingComposer,
      $$DividesTableAnnotationComposer,
      $$DividesTableCreateCompanionBuilder,
      $$DividesTableUpdateCompanionBuilder,
      (Divide, $$DividesTableReferences),
      Divide,
      PrefetchHooks Function({bool month, bool subItemsRefs, bool entriesRefs})
    >;
typedef $$SubItemsTableCreateCompanionBuilder = SubItemsCompanion Function({
  Value<int> id,
  required int divide,
  required String name,
  Value<int?> cents,
});
typedef $$SubItemsTableUpdateCompanionBuilder = SubItemsCompanion Function({
  Value<int> id,
  Value<int> divide,
  Value<String> name,
  Value<int?> cents,
});

final class $$SubItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SubItemsTable, SubItem> {
  $$SubItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DividesTable _divideTable(_$AppDatabase db) =>
      db.divides.createAlias('sub_items__divide__divides__id');

  $$DividesTableProcessedTableManager get divide {
    final $_column = $_itemColumn<int>('divide')!;

    final manager = $$DividesTableTableManager(
      $_db,
      $_db.divides,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_divideTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'sub_items__id__entries__item',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.item.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SubItemsTable> {
  $$SubItemsTableFilterComposer({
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

  ColumnFilters<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnFilters(column),
  );

  $$DividesTableFilterComposer get divide {
    final $$DividesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableFilterComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.item,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubItemsTable> {
  $$SubItemsTableOrderingComposer({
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

  ColumnOrderings<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnOrderings(column),
  );

  $$DividesTableOrderingComposer get divide {
    final $$DividesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableOrderingComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubItemsTable> {
  $$SubItemsTableAnnotationComposer({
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

  GeneratedColumn<int> get cents =>
      $composableBuilder(column: $table.cents, builder: (column) => column);

  $$DividesTableAnnotationComposer get divide {
    final $$DividesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableAnnotationComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.item,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubItemsTable,
          SubItem,
          $$SubItemsTableFilterComposer,
          $$SubItemsTableOrderingComposer,
          $$SubItemsTableAnnotationComposer,
          $$SubItemsTableCreateCompanionBuilder,
          $$SubItemsTableUpdateCompanionBuilder,
          (SubItem, $$SubItemsTableReferences),
          SubItem,
          PrefetchHooks Function({bool divide, bool entriesRefs})
        > {
  $$SubItemsTableTableManager(_$AppDatabase db, $SubItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> divide = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> cents = const Value.absent(),
              }) => SubItemsCompanion(
                id: id,
                divide: divide,
                name: name,
                cents: cents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int divide,
                required String name,
                Value<int?> cents = const Value.absent(),
              }) => SubItemsCompanion.insert(
                id: id,
                divide: divide,
                name: name,
                cents: cents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubItemsTable, SubItem>(table),
                  $$SubItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({divide = false, entriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesRefs) db.entries],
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
                    if (divide) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.divide,
                        referencedTable: $$SubItemsTableReferences._divideTable(
                          db,
                        ),
                        referencedColumn: $$SubItemsTableReferences
                            ._divideTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedDataByColumns<
                      SubItem,
                      $SubItemsTable,
                      Entry,
                      $EntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$SubItemsTableReferences
                          ._entriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SubItemsTableReferences(db, table, p0).entriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'item',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SubItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubItemsTable,
      SubItem,
      $$SubItemsTableFilterComposer,
      $$SubItemsTableOrderingComposer,
      $$SubItemsTableAnnotationComposer,
      $$SubItemsTableCreateCompanionBuilder,
      $$SubItemsTableUpdateCompanionBuilder,
      (SubItem, $$SubItemsTableReferences),
      SubItem,
      PrefetchHooks Function({bool divide, bool entriesRefs})
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  Value<int> id,
  required int month,
  Value<int?> divide,
  Value<int?> item,
  required int cents,
  required bool isReturn,
  required int day,
  required String note,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<int> id,
  Value<int> month,
  Value<int?> divide,
  Value<int?> item,
  Value<int> cents,
  Value<bool> isReturn,
  Value<int> day,
  Value<String> note,
});

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, Entry> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthsTable _monthTable(_$AppDatabase db) =>
      db.months.createAlias('entries__month__months__id');

  $$MonthsTableProcessedTableManager get month {
    final $_column = $_itemColumn<int>('month')!;

    final manager = $$MonthsTableTableManager(
      $_db,
      $_db.months,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DividesTable _divideTable(_$AppDatabase db) =>
      db.divides.createAlias('entries__divide__divides__id');

  $$DividesTableProcessedTableManager? get divide {
    final $_column = $_itemColumn<int>('divide');
    if ($_column == null) return null;
    final manager = $$DividesTableTableManager(
      $_db,
      $_db.divides,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_divideTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SubItemsTable _itemTable(_$AppDatabase db) =>
      db.subItems.createAlias('entries__item__sub_items__id');

  $$SubItemsTableProcessedTableManager? get item {
    final $_column = $_itemColumn<int>('item');
    if ($_column == null) return null;
    final manager = $$SubItemsTableTableManager(
      $_db,
      $_db.subItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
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

  ColumnFilters<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReturn => $composableBuilder(
    column: $table.isReturn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$MonthsTableFilterComposer get month {
    final $$MonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableFilterComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DividesTableFilterComposer get divide {
    final $$DividesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableFilterComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubItemsTableFilterComposer get item {
    final $$SubItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.item,
      referencedTable: $db.subItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubItemsTableFilterComposer(
            $db: $db,
            $table: $db.subItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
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

  ColumnOrderings<int> get cents => $composableBuilder(
    column: $table.cents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReturn => $composableBuilder(
    column: $table.isReturn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthsTableOrderingComposer get month {
    final $$MonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableOrderingComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DividesTableOrderingComposer get divide {
    final $$DividesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableOrderingComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubItemsTableOrderingComposer get item {
    final $$SubItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.item,
      referencedTable: $db.subItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubItemsTableOrderingComposer(
            $db: $db,
            $table: $db.subItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cents =>
      $composableBuilder(column: $table.cents, builder: (column) => column);

  GeneratedColumn<bool> get isReturn =>
      $composableBuilder(column: $table.isReturn, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$MonthsTableAnnotationComposer get month {
    final $$MonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.months,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.months,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DividesTableAnnotationComposer get divide {
    final $$DividesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.divide,
      referencedTable: $db.divides,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DividesTableAnnotationComposer(
            $db: $db,
            $table: $db.divides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SubItemsTableAnnotationComposer get item {
    final $$SubItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.item,
      referencedTable: $db.subItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.subItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, $$EntriesTableReferences),
          Entry,
          PrefetchHooks Function({bool month, bool divide, bool item})
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> month = const Value.absent(),
                Value<int?> divide = const Value.absent(),
                Value<int?> item = const Value.absent(),
                Value<int> cents = const Value.absent(),
                Value<bool> isReturn = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                month: month,
                divide: divide,
                item: item,
                cents: cents,
                isReturn: isReturn,
                day: day,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int month,
                Value<int?> divide = const Value.absent(),
                Value<int?> item = const Value.absent(),
                required int cents,
                required bool isReturn,
                required int day,
                required String note,
              }) => EntriesCompanion.insert(
                id: id,
                month: month,
                divide: divide,
                item: item,
                cents: cents,
                isReturn: isReturn,
                day: day,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, Entry>(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({month = false, divide = false, item = false}) {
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
                        if (month) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.month,
                            referencedTable: $$EntriesTableReferences
                                ._monthTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._monthTable(db)
                                .id,
                          ) as T;
                        }
                        if (divide) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.divide,
                            referencedTable: $$EntriesTableReferences
                                ._divideTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._divideTable(db)
                                .id,
                          ) as T;
                        }
                        if (item) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.item,
                            referencedTable: $$EntriesTableReferences
                                ._itemTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._itemTable(db)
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

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, $$EntriesTableReferences),
      Entry,
      PrefetchHooks Function({bool month, bool divide, bool item})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TemplatesTableTableManager get templates =>
      $$TemplatesTableTableManager(_db, _db.templates);
  $$TemplateDividesTableTableManager get templateDivides =>
      $$TemplateDividesTableTableManager(_db, _db.templateDivides);
  $$TemplateItemsTableTableManager get templateItems =>
      $$TemplateItemsTableTableManager(_db, _db.templateItems);
  $$MonthsTableTableManager get months =>
      $$MonthsTableTableManager(_db, _db.months);
  $$IncomesTableTableManager get incomes =>
      $$IncomesTableTableManager(_db, _db.incomes);
  $$DividesTableTableManager get divides =>
      $$DividesTableTableManager(_db, _db.divides);
  $$SubItemsTableTableManager get subItems =>
      $$SubItemsTableTableManager(_db, _db.subItems);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
