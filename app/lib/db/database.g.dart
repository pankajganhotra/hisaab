// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _relationMeta = const VerificationMeta(
    'relation',
  );
  @override
  late final GeneratedColumn<String> relation = GeneratedColumn<String>(
    'relation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('self'),
  );
  static const VerificationMeta _panMaskedMeta = const VerificationMeta(
    'panMasked',
  );
  @override
  late final GeneratedColumn<String> panMasked = GeneratedColumn<String>(
    'pan_masked',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, relation, panMasked];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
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
    if (data.containsKey('relation')) {
      context.handle(
        _relationMeta,
        relation.isAcceptableOrUnknown(data['relation']!, _relationMeta),
      );
    }
    if (data.containsKey('pan_masked')) {
      context.handle(
        _panMaskedMeta,
        panMasked.isAcceptableOrUnknown(data['pan_masked']!, _panMaskedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      relation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relation'],
      )!,
      panMasked: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pan_masked'],
      ),
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class Member extends DataClass implements Insertable<Member> {
  final int id;
  final String name;
  final String relation;
  final String? panMasked;
  const Member({
    required this.id,
    required this.name,
    required this.relation,
    this.panMasked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['relation'] = Variable<String>(relation);
    if (!nullToAbsent || panMasked != null) {
      map['pan_masked'] = Variable<String>(panMasked);
    }
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      name: Value(name),
      relation: Value(relation),
      panMasked: panMasked == null && nullToAbsent
          ? const Value.absent()
          : Value(panMasked),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      relation: serializer.fromJson<String>(json['relation']),
      panMasked: serializer.fromJson<String?>(json['panMasked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'relation': serializer.toJson<String>(relation),
      'panMasked': serializer.toJson<String?>(panMasked),
    };
  }

  Member copyWith({
    int? id,
    String? name,
    String? relation,
    Value<String?> panMasked = const Value.absent(),
  }) => Member(
    id: id ?? this.id,
    name: name ?? this.name,
    relation: relation ?? this.relation,
    panMasked: panMasked.present ? panMasked.value : this.panMasked,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      relation: data.relation.present ? data.relation.value : this.relation,
      panMasked: data.panMasked.present ? data.panMasked.value : this.panMasked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relation: $relation, ')
          ..write('panMasked: $panMasked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, relation, panMasked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.name == this.name &&
          other.relation == this.relation &&
          other.panMasked == this.panMasked);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> relation;
  final Value<String?> panMasked;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.relation = const Value.absent(),
    this.panMasked = const Value.absent(),
  });
  MembersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.relation = const Value.absent(),
    this.panMasked = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Member> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? relation,
    Expression<String>? panMasked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (relation != null) 'relation': relation,
      if (panMasked != null) 'pan_masked': panMasked,
    });
  }

  MembersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? relation,
    Value<String?>? panMasked,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      relation: relation ?? this.relation,
      panMasked: panMasked ?? this.panMasked,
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
    if (relation.present) {
      map['relation'] = Variable<String>(relation.value);
    }
    if (panMasked.present) {
      map['pan_masked'] = Variable<String>(panMasked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('relation: $relation, ')
          ..write('panMasked: $panMasked')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES members (id)',
    ),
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
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _refMaskedMeta = const VerificationMeta(
    'refMasked',
  );
  @override
  late final GeneratedColumn<String> refMasked = GeneratedColumn<String>(
    'ref_masked',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberId,
    kind,
    provider,
    refMasked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    }
    if (data.containsKey('ref_masked')) {
      context.handle(
        _refMaskedMeta,
        refMasked.isAcceptableOrUnknown(data['ref_masked']!, _refMaskedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      refMasked: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_masked'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final int memberId;
  final String kind;
  final String provider;
  final String? refMasked;
  const Account({
    required this.id,
    required this.memberId,
    required this.kind,
    required this.provider,
    this.refMasked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['kind'] = Variable<String>(kind);
    map['provider'] = Variable<String>(provider);
    if (!nullToAbsent || refMasked != null) {
      map['ref_masked'] = Variable<String>(refMasked);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      kind: Value(kind),
      provider: Value(provider),
      refMasked: refMasked == null && nullToAbsent
          ? const Value.absent()
          : Value(refMasked),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      kind: serializer.fromJson<String>(json['kind']),
      provider: serializer.fromJson<String>(json['provider']),
      refMasked: serializer.fromJson<String?>(json['refMasked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'kind': serializer.toJson<String>(kind),
      'provider': serializer.toJson<String>(provider),
      'refMasked': serializer.toJson<String?>(refMasked),
    };
  }

  Account copyWith({
    int? id,
    int? memberId,
    String? kind,
    String? provider,
    Value<String?> refMasked = const Value.absent(),
  }) => Account(
    id: id ?? this.id,
    memberId: memberId ?? this.memberId,
    kind: kind ?? this.kind,
    provider: provider ?? this.provider,
    refMasked: refMasked.present ? refMasked.value : this.refMasked,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      kind: data.kind.present ? data.kind.value : this.kind,
      provider: data.provider.present ? data.provider.value : this.provider,
      refMasked: data.refMasked.present ? data.refMasked.value : this.refMasked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('provider: $provider, ')
          ..write('refMasked: $refMasked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memberId, kind, provider, refMasked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.kind == this.kind &&
          other.provider == this.provider &&
          other.refMasked == this.refMasked);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<String> kind;
  final Value<String> provider;
  final Value<String?> refMasked;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.kind = const Value.absent(),
    this.provider = const Value.absent(),
    this.refMasked = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required String kind,
    this.provider = const Value.absent(),
    this.refMasked = const Value.absent(),
  }) : memberId = Value(memberId),
       kind = Value(kind);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<String>? kind,
    Expression<String>? provider,
    Expression<String>? refMasked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (kind != null) 'kind': kind,
      if (provider != null) 'provider': provider,
      if (refMasked != null) 'ref_masked': refMasked,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<int>? memberId,
    Value<String>? kind,
    Value<String>? provider,
    Value<String?>? refMasked,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      kind: kind ?? this.kind,
      provider: provider ?? this.provider,
      refMasked: refMasked ?? this.refMasked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (refMasked.present) {
      map['ref_masked'] = Variable<String>(refMasked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('provider: $provider, ')
          ..write('refMasked: $refMasked')
          ..write(')'))
        .toString();
  }
}

class $InstrumentsTable extends Instruments
    with TableInfo<$InstrumentsTable, Instrument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstrumentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isinMeta = const VerificationMeta('isin');
  @override
  late final GeneratedColumn<String> isin = GeneratedColumn<String>(
    'isin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amfiCodeMeta = const VerificationMeta(
    'amfiCode',
  );
  @override
  late final GeneratedColumn<String> amfiCode = GeneratedColumn<String>(
    'amfi_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDirectMeta = const VerificationMeta(
    'isDirect',
  );
  @override
  late final GeneratedColumn<bool> isDirect = GeneratedColumn<bool>(
    'is_direct',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_direct" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    isin,
    amfiCode,
    name,
    category,
    isDirect,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'instruments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Instrument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('isin')) {
      context.handle(
        _isinMeta,
        isin.isAcceptableOrUnknown(data['isin']!, _isinMeta),
      );
    }
    if (data.containsKey('amfi_code')) {
      context.handle(
        _amfiCodeMeta,
        amfiCode.isAcceptableOrUnknown(data['amfi_code']!, _amfiCodeMeta),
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
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_direct')) {
      context.handle(
        _isDirectMeta,
        isDirect.isAcceptableOrUnknown(data['is_direct']!, _isDirectMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Instrument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Instrument(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      isin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isin'],
      ),
      amfiCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amfi_code'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      isDirect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_direct'],
      ),
    );
  }

  @override
  $InstrumentsTable createAlias(String alias) {
    return $InstrumentsTable(attachedDatabase, alias);
  }
}

class Instrument extends DataClass implements Insertable<Instrument> {
  final int id;
  final String kind;
  final String? isin;
  final String? amfiCode;
  final String name;
  final String? category;
  final bool? isDirect;
  const Instrument({
    required this.id,
    required this.kind,
    this.isin,
    this.amfiCode,
    required this.name,
    this.category,
    this.isDirect,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || isin != null) {
      map['isin'] = Variable<String>(isin);
    }
    if (!nullToAbsent || amfiCode != null) {
      map['amfi_code'] = Variable<String>(amfiCode);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || isDirect != null) {
      map['is_direct'] = Variable<bool>(isDirect);
    }
    return map;
  }

  InstrumentsCompanion toCompanion(bool nullToAbsent) {
    return InstrumentsCompanion(
      id: Value(id),
      kind: Value(kind),
      isin: isin == null && nullToAbsent ? const Value.absent() : Value(isin),
      amfiCode: amfiCode == null && nullToAbsent
          ? const Value.absent()
          : Value(amfiCode),
      name: Value(name),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      isDirect: isDirect == null && nullToAbsent
          ? const Value.absent()
          : Value(isDirect),
    );
  }

  factory Instrument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Instrument(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      isin: serializer.fromJson<String?>(json['isin']),
      amfiCode: serializer.fromJson<String?>(json['amfiCode']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String?>(json['category']),
      isDirect: serializer.fromJson<bool?>(json['isDirect']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'isin': serializer.toJson<String?>(isin),
      'amfiCode': serializer.toJson<String?>(amfiCode),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String?>(category),
      'isDirect': serializer.toJson<bool?>(isDirect),
    };
  }

  Instrument copyWith({
    int? id,
    String? kind,
    Value<String?> isin = const Value.absent(),
    Value<String?> amfiCode = const Value.absent(),
    String? name,
    Value<String?> category = const Value.absent(),
    Value<bool?> isDirect = const Value.absent(),
  }) => Instrument(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    isin: isin.present ? isin.value : this.isin,
    amfiCode: amfiCode.present ? amfiCode.value : this.amfiCode,
    name: name ?? this.name,
    category: category.present ? category.value : this.category,
    isDirect: isDirect.present ? isDirect.value : this.isDirect,
  );
  Instrument copyWithCompanion(InstrumentsCompanion data) {
    return Instrument(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      isin: data.isin.present ? data.isin.value : this.isin,
      amfiCode: data.amfiCode.present ? data.amfiCode.value : this.amfiCode,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      isDirect: data.isDirect.present ? data.isDirect.value : this.isDirect,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Instrument(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('isin: $isin, ')
          ..write('amfiCode: $amfiCode, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('isDirect: $isDirect')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, isin, amfiCode, name, category, isDirect);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Instrument &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.isin == this.isin &&
          other.amfiCode == this.amfiCode &&
          other.name == this.name &&
          other.category == this.category &&
          other.isDirect == this.isDirect);
}

class InstrumentsCompanion extends UpdateCompanion<Instrument> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String?> isin;
  final Value<String?> amfiCode;
  final Value<String> name;
  final Value<String?> category;
  final Value<bool?> isDirect;
  const InstrumentsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.isin = const Value.absent(),
    this.amfiCode = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.isDirect = const Value.absent(),
  });
  InstrumentsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    this.isin = const Value.absent(),
    this.amfiCode = const Value.absent(),
    required String name,
    this.category = const Value.absent(),
    this.isDirect = const Value.absent(),
  }) : kind = Value(kind),
       name = Value(name);
  static Insertable<Instrument> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? isin,
    Expression<String>? amfiCode,
    Expression<String>? name,
    Expression<String>? category,
    Expression<bool>? isDirect,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (isin != null) 'isin': isin,
      if (amfiCode != null) 'amfi_code': amfiCode,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (isDirect != null) 'is_direct': isDirect,
    });
  }

  InstrumentsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String?>? isin,
    Value<String?>? amfiCode,
    Value<String>? name,
    Value<String?>? category,
    Value<bool?>? isDirect,
  }) {
    return InstrumentsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      isin: isin ?? this.isin,
      amfiCode: amfiCode ?? this.amfiCode,
      name: name ?? this.name,
      category: category ?? this.category,
      isDirect: isDirect ?? this.isDirect,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (isin.present) {
      map['isin'] = Variable<String>(isin.value);
    }
    if (amfiCode.present) {
      map['amfi_code'] = Variable<String>(amfiCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isDirect.present) {
      map['is_direct'] = Variable<bool>(isDirect.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstrumentsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('isin: $isin, ')
          ..write('amfiCode: $amfiCode, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('isDirect: $isDirect')
          ..write(')'))
        .toString();
  }
}

class $HoldingsTable extends Holdings with TableInfo<$HoldingsTable, Holding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HoldingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _instrumentIdMeta = const VerificationMeta(
    'instrumentId',
  );
  @override
  late final GeneratedColumn<int> instrumentId = GeneratedColumn<int>(
    'instrument_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES instruments (id)',
    ),
  );
  static const VerificationMeta _unitsMilliMeta = const VerificationMeta(
    'unitsMilli',
  );
  @override
  late final GeneratedColumn<int> unitsMilli = GeneratedColumn<int>(
    'units_milli',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manualValuePaiseMeta = const VerificationMeta(
    'manualValuePaise',
  );
  @override
  late final GeneratedColumn<int> manualValuePaise = GeneratedColumn<int>(
    'manual_value_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedOnMeta = const VerificationMeta(
    'openedOn',
  );
  @override
  late final GeneratedColumn<DateTime> openedOn = GeneratedColumn<DateTime>(
    'opened_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    instrumentId,
    unitsMilli,
    manualValuePaise,
    openedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'holdings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Holding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
        _instrumentIdMeta,
        instrumentId.isAcceptableOrUnknown(
          data['instrument_id']!,
          _instrumentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('units_milli')) {
      context.handle(
        _unitsMilliMeta,
        unitsMilli.isAcceptableOrUnknown(data['units_milli']!, _unitsMilliMeta),
      );
    }
    if (data.containsKey('manual_value_paise')) {
      context.handle(
        _manualValuePaiseMeta,
        manualValuePaise.isAcceptableOrUnknown(
          data['manual_value_paise']!,
          _manualValuePaiseMeta,
        ),
      );
    }
    if (data.containsKey('opened_on')) {
      context.handle(
        _openedOnMeta,
        openedOn.isAcceptableOrUnknown(data['opened_on']!, _openedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_openedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Holding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Holding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      instrumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instrument_id'],
      )!,
      unitsMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}units_milli'],
      ),
      manualValuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_value_paise'],
      ),
      openedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_on'],
      )!,
    );
  }

  @override
  $HoldingsTable createAlias(String alias) {
    return $HoldingsTable(attachedDatabase, alias);
  }
}

class Holding extends DataClass implements Insertable<Holding> {
  final int id;
  final int accountId;
  final int instrumentId;
  final int? unitsMilli;
  final int? manualValuePaise;
  final DateTime openedOn;
  const Holding({
    required this.id,
    required this.accountId,
    required this.instrumentId,
    this.unitsMilli,
    this.manualValuePaise,
    required this.openedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['account_id'] = Variable<int>(accountId);
    map['instrument_id'] = Variable<int>(instrumentId);
    if (!nullToAbsent || unitsMilli != null) {
      map['units_milli'] = Variable<int>(unitsMilli);
    }
    if (!nullToAbsent || manualValuePaise != null) {
      map['manual_value_paise'] = Variable<int>(manualValuePaise);
    }
    map['opened_on'] = Variable<DateTime>(openedOn);
    return map;
  }

  HoldingsCompanion toCompanion(bool nullToAbsent) {
    return HoldingsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      instrumentId: Value(instrumentId),
      unitsMilli: unitsMilli == null && nullToAbsent
          ? const Value.absent()
          : Value(unitsMilli),
      manualValuePaise: manualValuePaise == null && nullToAbsent
          ? const Value.absent()
          : Value(manualValuePaise),
      openedOn: Value(openedOn),
    );
  }

  factory Holding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Holding(
      id: serializer.fromJson<int>(json['id']),
      accountId: serializer.fromJson<int>(json['accountId']),
      instrumentId: serializer.fromJson<int>(json['instrumentId']),
      unitsMilli: serializer.fromJson<int?>(json['unitsMilli']),
      manualValuePaise: serializer.fromJson<int?>(json['manualValuePaise']),
      openedOn: serializer.fromJson<DateTime>(json['openedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'accountId': serializer.toJson<int>(accountId),
      'instrumentId': serializer.toJson<int>(instrumentId),
      'unitsMilli': serializer.toJson<int?>(unitsMilli),
      'manualValuePaise': serializer.toJson<int?>(manualValuePaise),
      'openedOn': serializer.toJson<DateTime>(openedOn),
    };
  }

  Holding copyWith({
    int? id,
    int? accountId,
    int? instrumentId,
    Value<int?> unitsMilli = const Value.absent(),
    Value<int?> manualValuePaise = const Value.absent(),
    DateTime? openedOn,
  }) => Holding(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    instrumentId: instrumentId ?? this.instrumentId,
    unitsMilli: unitsMilli.present ? unitsMilli.value : this.unitsMilli,
    manualValuePaise: manualValuePaise.present
        ? manualValuePaise.value
        : this.manualValuePaise,
    openedOn: openedOn ?? this.openedOn,
  );
  Holding copyWithCompanion(HoldingsCompanion data) {
    return Holding(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      unitsMilli: data.unitsMilli.present
          ? data.unitsMilli.value
          : this.unitsMilli,
      manualValuePaise: data.manualValuePaise.present
          ? data.manualValuePaise.value
          : this.manualValuePaise,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Holding(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('unitsMilli: $unitsMilli, ')
          ..write('manualValuePaise: $manualValuePaise, ')
          ..write('openedOn: $openedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    instrumentId,
    unitsMilli,
    manualValuePaise,
    openedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Holding &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.instrumentId == this.instrumentId &&
          other.unitsMilli == this.unitsMilli &&
          other.manualValuePaise == this.manualValuePaise &&
          other.openedOn == this.openedOn);
}

class HoldingsCompanion extends UpdateCompanion<Holding> {
  final Value<int> id;
  final Value<int> accountId;
  final Value<int> instrumentId;
  final Value<int?> unitsMilli;
  final Value<int?> manualValuePaise;
  final Value<DateTime> openedOn;
  const HoldingsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.unitsMilli = const Value.absent(),
    this.manualValuePaise = const Value.absent(),
    this.openedOn = const Value.absent(),
  });
  HoldingsCompanion.insert({
    this.id = const Value.absent(),
    required int accountId,
    required int instrumentId,
    this.unitsMilli = const Value.absent(),
    this.manualValuePaise = const Value.absent(),
    required DateTime openedOn,
  }) : accountId = Value(accountId),
       instrumentId = Value(instrumentId),
       openedOn = Value(openedOn);
  static Insertable<Holding> custom({
    Expression<int>? id,
    Expression<int>? accountId,
    Expression<int>? instrumentId,
    Expression<int>? unitsMilli,
    Expression<int>? manualValuePaise,
    Expression<DateTime>? openedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (unitsMilli != null) 'units_milli': unitsMilli,
      if (manualValuePaise != null) 'manual_value_paise': manualValuePaise,
      if (openedOn != null) 'opened_on': openedOn,
    });
  }

  HoldingsCompanion copyWith({
    Value<int>? id,
    Value<int>? accountId,
    Value<int>? instrumentId,
    Value<int?>? unitsMilli,
    Value<int?>? manualValuePaise,
    Value<DateTime>? openedOn,
  }) {
    return HoldingsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      instrumentId: instrumentId ?? this.instrumentId,
      unitsMilli: unitsMilli ?? this.unitsMilli,
      manualValuePaise: manualValuePaise ?? this.manualValuePaise,
      openedOn: openedOn ?? this.openedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<int>(instrumentId.value);
    }
    if (unitsMilli.present) {
      map['units_milli'] = Variable<int>(unitsMilli.value);
    }
    if (manualValuePaise.present) {
      map['manual_value_paise'] = Variable<int>(manualValuePaise.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<DateTime>(openedOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HoldingsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('unitsMilli: $unitsMilli, ')
          ..write('manualValuePaise: $manualValuePaise, ')
          ..write('openedOn: $openedOn')
          ..write(')'))
        .toString();
  }
}

class $PricesTable extends Prices with TableInfo<$PricesTable, Price> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _instrumentIdMeta = const VerificationMeta(
    'instrumentId',
  );
  @override
  late final GeneratedColumn<int> instrumentId = GeneratedColumn<int>(
    'instrument_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES instruments (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valuePaiseMeta = const VerificationMeta(
    'valuePaise',
  );
  @override
  late final GeneratedColumn<int> valuePaise = GeneratedColumn<int>(
    'value_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    instrumentId,
    date,
    valuePaise,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Price> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('instrument_id')) {
      context.handle(
        _instrumentIdMeta,
        instrumentId.isAcceptableOrUnknown(
          data['instrument_id']!,
          _instrumentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_instrumentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('value_paise')) {
      context.handle(
        _valuePaiseMeta,
        valuePaise.isAcceptableOrUnknown(data['value_paise']!, _valuePaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_valuePaiseMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {instrumentId, date};
  @override
  Price map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Price(
      instrumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instrument_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      valuePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_paise'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $PricesTable createAlias(String alias) {
    return $PricesTable(attachedDatabase, alias);
  }
}

class Price extends DataClass implements Insertable<Price> {
  final int instrumentId;
  final DateTime date;
  final int valuePaise;
  final String source;
  const Price({
    required this.instrumentId,
    required this.date,
    required this.valuePaise,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['instrument_id'] = Variable<int>(instrumentId);
    map['date'] = Variable<DateTime>(date);
    map['value_paise'] = Variable<int>(valuePaise);
    map['source'] = Variable<String>(source);
    return map;
  }

  PricesCompanion toCompanion(bool nullToAbsent) {
    return PricesCompanion(
      instrumentId: Value(instrumentId),
      date: Value(date),
      valuePaise: Value(valuePaise),
      source: Value(source),
    );
  }

  factory Price.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Price(
      instrumentId: serializer.fromJson<int>(json['instrumentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      valuePaise: serializer.fromJson<int>(json['valuePaise']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'instrumentId': serializer.toJson<int>(instrumentId),
      'date': serializer.toJson<DateTime>(date),
      'valuePaise': serializer.toJson<int>(valuePaise),
      'source': serializer.toJson<String>(source),
    };
  }

  Price copyWith({
    int? instrumentId,
    DateTime? date,
    int? valuePaise,
    String? source,
  }) => Price(
    instrumentId: instrumentId ?? this.instrumentId,
    date: date ?? this.date,
    valuePaise: valuePaise ?? this.valuePaise,
    source: source ?? this.source,
  );
  Price copyWithCompanion(PricesCompanion data) {
    return Price(
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      date: data.date.present ? data.date.value : this.date,
      valuePaise: data.valuePaise.present
          ? data.valuePaise.value
          : this.valuePaise,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Price(')
          ..write('instrumentId: $instrumentId, ')
          ..write('date: $date, ')
          ..write('valuePaise: $valuePaise, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(instrumentId, date, valuePaise, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Price &&
          other.instrumentId == this.instrumentId &&
          other.date == this.date &&
          other.valuePaise == this.valuePaise &&
          other.source == this.source);
}

class PricesCompanion extends UpdateCompanion<Price> {
  final Value<int> instrumentId;
  final Value<DateTime> date;
  final Value<int> valuePaise;
  final Value<String> source;
  final Value<int> rowid;
  const PricesCompanion({
    this.instrumentId = const Value.absent(),
    this.date = const Value.absent(),
    this.valuePaise = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PricesCompanion.insert({
    required int instrumentId,
    required DateTime date,
    required int valuePaise,
    required String source,
    this.rowid = const Value.absent(),
  }) : instrumentId = Value(instrumentId),
       date = Value(date),
       valuePaise = Value(valuePaise),
       source = Value(source);
  static Insertable<Price> custom({
    Expression<int>? instrumentId,
    Expression<DateTime>? date,
    Expression<int>? valuePaise,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (date != null) 'date': date,
      if (valuePaise != null) 'value_paise': valuePaise,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PricesCompanion copyWith({
    Value<int>? instrumentId,
    Value<DateTime>? date,
    Value<int>? valuePaise,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return PricesCompanion(
      instrumentId: instrumentId ?? this.instrumentId,
      date: date ?? this.date,
      valuePaise: valuePaise ?? this.valuePaise,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (instrumentId.present) {
      map['instrument_id'] = Variable<int>(instrumentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (valuePaise.present) {
      map['value_paise'] = Variable<int>(valuePaise.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PricesCompanion(')
          ..write('instrumentId: $instrumentId, ')
          ..write('date: $date, ')
          ..write('valuePaise: $valuePaise, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LiabilitiesTable extends Liabilities
    with TableInfo<$LiabilitiesTable, Liability> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LiabilitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES members (id)',
    ),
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _principalPaiseMeta = const VerificationMeta(
    'principalPaise',
  );
  @override
  late final GeneratedColumn<int> principalPaise = GeneratedColumn<int>(
    'principal_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateBpMeta = const VerificationMeta('rateBp');
  @override
  late final GeneratedColumn<int> rateBp = GeneratedColumn<int>(
    'rate_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emiPaiseMeta = const VerificationMeta(
    'emiPaise',
  );
  @override
  late final GeneratedColumn<int> emiPaise = GeneratedColumn<int>(
    'emi_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startOnMeta = const VerificationMeta(
    'startOn',
  );
  @override
  late final GeneratedColumn<DateTime> startOn = GeneratedColumn<DateTime>(
    'start_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenureMonthsMeta = const VerificationMeta(
    'tenureMonths',
  );
  @override
  late final GeneratedColumn<int> tenureMonths = GeneratedColumn<int>(
    'tenure_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manualOutstandingPaiseMeta =
      const VerificationMeta('manualOutstandingPaise');
  @override
  late final GeneratedColumn<int> manualOutstandingPaise = GeneratedColumn<int>(
    'manual_outstanding_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberId,
    kind,
    name,
    principalPaise,
    rateBp,
    emiPaise,
    startOn,
    tenureMonths,
    manualOutstandingPaise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'liabilities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Liability> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('principal_paise')) {
      context.handle(
        _principalPaiseMeta,
        principalPaise.isAcceptableOrUnknown(
          data['principal_paise']!,
          _principalPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalPaiseMeta);
    }
    if (data.containsKey('rate_bp')) {
      context.handle(
        _rateBpMeta,
        rateBp.isAcceptableOrUnknown(data['rate_bp']!, _rateBpMeta),
      );
    } else if (isInserting) {
      context.missing(_rateBpMeta);
    }
    if (data.containsKey('emi_paise')) {
      context.handle(
        _emiPaiseMeta,
        emiPaise.isAcceptableOrUnknown(data['emi_paise']!, _emiPaiseMeta),
      );
    } else if (isInserting) {
      context.missing(_emiPaiseMeta);
    }
    if (data.containsKey('start_on')) {
      context.handle(
        _startOnMeta,
        startOn.isAcceptableOrUnknown(data['start_on']!, _startOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startOnMeta);
    }
    if (data.containsKey('tenure_months')) {
      context.handle(
        _tenureMonthsMeta,
        tenureMonths.isAcceptableOrUnknown(
          data['tenure_months']!,
          _tenureMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tenureMonthsMeta);
    }
    if (data.containsKey('manual_outstanding_paise')) {
      context.handle(
        _manualOutstandingPaiseMeta,
        manualOutstandingPaise.isAcceptableOrUnknown(
          data['manual_outstanding_paise']!,
          _manualOutstandingPaiseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Liability map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Liability(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      principalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_paise'],
      )!,
      rateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_bp'],
      )!,
      emiPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emi_paise'],
      )!,
      startOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_on'],
      )!,
      tenureMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tenure_months'],
      )!,
      manualOutstandingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manual_outstanding_paise'],
      ),
    );
  }

  @override
  $LiabilitiesTable createAlias(String alias) {
    return $LiabilitiesTable(attachedDatabase, alias);
  }
}

class Liability extends DataClass implements Insertable<Liability> {
  final int id;
  final int memberId;
  final String kind;
  final String name;
  final int principalPaise;
  final int rateBp;
  final int emiPaise;
  final DateTime startOn;
  final int tenureMonths;
  final int? manualOutstandingPaise;
  const Liability({
    required this.id,
    required this.memberId,
    required this.kind,
    required this.name,
    required this.principalPaise,
    required this.rateBp,
    required this.emiPaise,
    required this.startOn,
    required this.tenureMonths,
    this.manualOutstandingPaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['principal_paise'] = Variable<int>(principalPaise);
    map['rate_bp'] = Variable<int>(rateBp);
    map['emi_paise'] = Variable<int>(emiPaise);
    map['start_on'] = Variable<DateTime>(startOn);
    map['tenure_months'] = Variable<int>(tenureMonths);
    if (!nullToAbsent || manualOutstandingPaise != null) {
      map['manual_outstanding_paise'] = Variable<int>(manualOutstandingPaise);
    }
    return map;
  }

  LiabilitiesCompanion toCompanion(bool nullToAbsent) {
    return LiabilitiesCompanion(
      id: Value(id),
      memberId: Value(memberId),
      kind: Value(kind),
      name: Value(name),
      principalPaise: Value(principalPaise),
      rateBp: Value(rateBp),
      emiPaise: Value(emiPaise),
      startOn: Value(startOn),
      tenureMonths: Value(tenureMonths),
      manualOutstandingPaise: manualOutstandingPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(manualOutstandingPaise),
    );
  }

  factory Liability.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Liability(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      principalPaise: serializer.fromJson<int>(json['principalPaise']),
      rateBp: serializer.fromJson<int>(json['rateBp']),
      emiPaise: serializer.fromJson<int>(json['emiPaise']),
      startOn: serializer.fromJson<DateTime>(json['startOn']),
      tenureMonths: serializer.fromJson<int>(json['tenureMonths']),
      manualOutstandingPaise: serializer.fromJson<int?>(
        json['manualOutstandingPaise'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'principalPaise': serializer.toJson<int>(principalPaise),
      'rateBp': serializer.toJson<int>(rateBp),
      'emiPaise': serializer.toJson<int>(emiPaise),
      'startOn': serializer.toJson<DateTime>(startOn),
      'tenureMonths': serializer.toJson<int>(tenureMonths),
      'manualOutstandingPaise': serializer.toJson<int?>(manualOutstandingPaise),
    };
  }

  Liability copyWith({
    int? id,
    int? memberId,
    String? kind,
    String? name,
    int? principalPaise,
    int? rateBp,
    int? emiPaise,
    DateTime? startOn,
    int? tenureMonths,
    Value<int?> manualOutstandingPaise = const Value.absent(),
  }) => Liability(
    id: id ?? this.id,
    memberId: memberId ?? this.memberId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    principalPaise: principalPaise ?? this.principalPaise,
    rateBp: rateBp ?? this.rateBp,
    emiPaise: emiPaise ?? this.emiPaise,
    startOn: startOn ?? this.startOn,
    tenureMonths: tenureMonths ?? this.tenureMonths,
    manualOutstandingPaise: manualOutstandingPaise.present
        ? manualOutstandingPaise.value
        : this.manualOutstandingPaise,
  );
  Liability copyWithCompanion(LiabilitiesCompanion data) {
    return Liability(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      principalPaise: data.principalPaise.present
          ? data.principalPaise.value
          : this.principalPaise,
      rateBp: data.rateBp.present ? data.rateBp.value : this.rateBp,
      emiPaise: data.emiPaise.present ? data.emiPaise.value : this.emiPaise,
      startOn: data.startOn.present ? data.startOn.value : this.startOn,
      tenureMonths: data.tenureMonths.present
          ? data.tenureMonths.value
          : this.tenureMonths,
      manualOutstandingPaise: data.manualOutstandingPaise.present
          ? data.manualOutstandingPaise.value
          : this.manualOutstandingPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Liability(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('rateBp: $rateBp, ')
          ..write('emiPaise: $emiPaise, ')
          ..write('startOn: $startOn, ')
          ..write('tenureMonths: $tenureMonths, ')
          ..write('manualOutstandingPaise: $manualOutstandingPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    memberId,
    kind,
    name,
    principalPaise,
    rateBp,
    emiPaise,
    startOn,
    tenureMonths,
    manualOutstandingPaise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Liability &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.principalPaise == this.principalPaise &&
          other.rateBp == this.rateBp &&
          other.emiPaise == this.emiPaise &&
          other.startOn == this.startOn &&
          other.tenureMonths == this.tenureMonths &&
          other.manualOutstandingPaise == this.manualOutstandingPaise);
}

class LiabilitiesCompanion extends UpdateCompanion<Liability> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> principalPaise;
  final Value<int> rateBp;
  final Value<int> emiPaise;
  final Value<DateTime> startOn;
  final Value<int> tenureMonths;
  final Value<int?> manualOutstandingPaise;
  const LiabilitiesCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.principalPaise = const Value.absent(),
    this.rateBp = const Value.absent(),
    this.emiPaise = const Value.absent(),
    this.startOn = const Value.absent(),
    this.tenureMonths = const Value.absent(),
    this.manualOutstandingPaise = const Value.absent(),
  });
  LiabilitiesCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required String kind,
    this.name = const Value.absent(),
    required int principalPaise,
    required int rateBp,
    required int emiPaise,
    required DateTime startOn,
    required int tenureMonths,
    this.manualOutstandingPaise = const Value.absent(),
  }) : memberId = Value(memberId),
       kind = Value(kind),
       principalPaise = Value(principalPaise),
       rateBp = Value(rateBp),
       emiPaise = Value(emiPaise),
       startOn = Value(startOn),
       tenureMonths = Value(tenureMonths);
  static Insertable<Liability> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? principalPaise,
    Expression<int>? rateBp,
    Expression<int>? emiPaise,
    Expression<DateTime>? startOn,
    Expression<int>? tenureMonths,
    Expression<int>? manualOutstandingPaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (principalPaise != null) 'principal_paise': principalPaise,
      if (rateBp != null) 'rate_bp': rateBp,
      if (emiPaise != null) 'emi_paise': emiPaise,
      if (startOn != null) 'start_on': startOn,
      if (tenureMonths != null) 'tenure_months': tenureMonths,
      if (manualOutstandingPaise != null)
        'manual_outstanding_paise': manualOutstandingPaise,
    });
  }

  LiabilitiesCompanion copyWith({
    Value<int>? id,
    Value<int>? memberId,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? principalPaise,
    Value<int>? rateBp,
    Value<int>? emiPaise,
    Value<DateTime>? startOn,
    Value<int>? tenureMonths,
    Value<int?>? manualOutstandingPaise,
  }) {
    return LiabilitiesCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      principalPaise: principalPaise ?? this.principalPaise,
      rateBp: rateBp ?? this.rateBp,
      emiPaise: emiPaise ?? this.emiPaise,
      startOn: startOn ?? this.startOn,
      tenureMonths: tenureMonths ?? this.tenureMonths,
      manualOutstandingPaise:
          manualOutstandingPaise ?? this.manualOutstandingPaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (principalPaise.present) {
      map['principal_paise'] = Variable<int>(principalPaise.value);
    }
    if (rateBp.present) {
      map['rate_bp'] = Variable<int>(rateBp.value);
    }
    if (emiPaise.present) {
      map['emi_paise'] = Variable<int>(emiPaise.value);
    }
    if (startOn.present) {
      map['start_on'] = Variable<DateTime>(startOn.value);
    }
    if (tenureMonths.present) {
      map['tenure_months'] = Variable<int>(tenureMonths.value);
    }
    if (manualOutstandingPaise.present) {
      map['manual_outstanding_paise'] = Variable<int>(
        manualOutstandingPaise.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LiabilitiesCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('rateBp: $rateBp, ')
          ..write('emiPaise: $emiPaise, ')
          ..write('startOn: $startOn, ')
          ..write('tenureMonths: $tenureMonths, ')
          ..write('manualOutstandingPaise: $manualOutstandingPaise')
          ..write(')'))
        .toString();
  }
}

class $RecurringsTable extends Recurrings
    with TableInfo<$RecurringsTable, Recurring> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES members (id)',
    ),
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
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _everyMeta = const VerificationMeta('every');
  @override
  late final GeneratedColumn<String> every = GeneratedColumn<String>(
    'every',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _instrumentIdMeta = const VerificationMeta(
    'instrumentId',
  );
  @override
  late final GeneratedColumn<int> instrumentId = GeneratedColumn<int>(
    'instrument_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES instruments (id)',
    ),
  );
  static const VerificationMeta _liabilityIdMeta = const VerificationMeta(
    'liabilityId',
  );
  @override
  late final GeneratedColumn<int> liabilityId = GeneratedColumn<int>(
    'liability_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES liabilities (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberId,
    kind,
    amountPaise,
    every,
    day,
    instrumentId,
    liabilityId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurrings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recurring> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('every')) {
      context.handle(
        _everyMeta,
        every.isAcceptableOrUnknown(data['every']!, _everyMeta),
      );
    } else if (isInserting) {
      context.missing(_everyMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('instrument_id')) {
      context.handle(
        _instrumentIdMeta,
        instrumentId.isAcceptableOrUnknown(
          data['instrument_id']!,
          _instrumentIdMeta,
        ),
      );
    }
    if (data.containsKey('liability_id')) {
      context.handle(
        _liabilityIdMeta,
        liabilityId.isAcceptableOrUnknown(
          data['liability_id']!,
          _liabilityIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recurring map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recurring(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      every: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}every'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      instrumentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}instrument_id'],
      ),
      liabilityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}liability_id'],
      ),
    );
  }

  @override
  $RecurringsTable createAlias(String alias) {
    return $RecurringsTable(attachedDatabase, alias);
  }
}

class Recurring extends DataClass implements Insertable<Recurring> {
  final int id;
  final int memberId;
  final String kind;
  final int amountPaise;
  final String every;
  final int day;
  final int? instrumentId;
  final int? liabilityId;
  const Recurring({
    required this.id,
    required this.memberId,
    required this.kind,
    required this.amountPaise,
    required this.every,
    required this.day,
    this.instrumentId,
    this.liabilityId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['kind'] = Variable<String>(kind);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['every'] = Variable<String>(every);
    map['day'] = Variable<int>(day);
    if (!nullToAbsent || instrumentId != null) {
      map['instrument_id'] = Variable<int>(instrumentId);
    }
    if (!nullToAbsent || liabilityId != null) {
      map['liability_id'] = Variable<int>(liabilityId);
    }
    return map;
  }

  RecurringsCompanion toCompanion(bool nullToAbsent) {
    return RecurringsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      kind: Value(kind),
      amountPaise: Value(amountPaise),
      every: Value(every),
      day: Value(day),
      instrumentId: instrumentId == null && nullToAbsent
          ? const Value.absent()
          : Value(instrumentId),
      liabilityId: liabilityId == null && nullToAbsent
          ? const Value.absent()
          : Value(liabilityId),
    );
  }

  factory Recurring.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recurring(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      kind: serializer.fromJson<String>(json['kind']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      every: serializer.fromJson<String>(json['every']),
      day: serializer.fromJson<int>(json['day']),
      instrumentId: serializer.fromJson<int?>(json['instrumentId']),
      liabilityId: serializer.fromJson<int?>(json['liabilityId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'kind': serializer.toJson<String>(kind),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'every': serializer.toJson<String>(every),
      'day': serializer.toJson<int>(day),
      'instrumentId': serializer.toJson<int?>(instrumentId),
      'liabilityId': serializer.toJson<int?>(liabilityId),
    };
  }

  Recurring copyWith({
    int? id,
    int? memberId,
    String? kind,
    int? amountPaise,
    String? every,
    int? day,
    Value<int?> instrumentId = const Value.absent(),
    Value<int?> liabilityId = const Value.absent(),
  }) => Recurring(
    id: id ?? this.id,
    memberId: memberId ?? this.memberId,
    kind: kind ?? this.kind,
    amountPaise: amountPaise ?? this.amountPaise,
    every: every ?? this.every,
    day: day ?? this.day,
    instrumentId: instrumentId.present ? instrumentId.value : this.instrumentId,
    liabilityId: liabilityId.present ? liabilityId.value : this.liabilityId,
  );
  Recurring copyWithCompanion(RecurringsCompanion data) {
    return Recurring(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      every: data.every.present ? data.every.value : this.every,
      day: data.day.present ? data.day.value : this.day,
      instrumentId: data.instrumentId.present
          ? data.instrumentId.value
          : this.instrumentId,
      liabilityId: data.liabilityId.present
          ? data.liabilityId.value
          : this.liabilityId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recurring(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('every: $every, ')
          ..write('day: $day, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('liabilityId: $liabilityId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    memberId,
    kind,
    amountPaise,
    every,
    day,
    instrumentId,
    liabilityId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recurring &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.kind == this.kind &&
          other.amountPaise == this.amountPaise &&
          other.every == this.every &&
          other.day == this.day &&
          other.instrumentId == this.instrumentId &&
          other.liabilityId == this.liabilityId);
}

class RecurringsCompanion extends UpdateCompanion<Recurring> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<String> kind;
  final Value<int> amountPaise;
  final Value<String> every;
  final Value<int> day;
  final Value<int?> instrumentId;
  final Value<int?> liabilityId;
  const RecurringsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.every = const Value.absent(),
    this.day = const Value.absent(),
    this.instrumentId = const Value.absent(),
    this.liabilityId = const Value.absent(),
  });
  RecurringsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required String kind,
    required int amountPaise,
    required String every,
    required int day,
    this.instrumentId = const Value.absent(),
    this.liabilityId = const Value.absent(),
  }) : memberId = Value(memberId),
       kind = Value(kind),
       amountPaise = Value(amountPaise),
       every = Value(every),
       day = Value(day);
  static Insertable<Recurring> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<String>? kind,
    Expression<int>? amountPaise,
    Expression<String>? every,
    Expression<int>? day,
    Expression<int>? instrumentId,
    Expression<int>? liabilityId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (kind != null) 'kind': kind,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (every != null) 'every': every,
      if (day != null) 'day': day,
      if (instrumentId != null) 'instrument_id': instrumentId,
      if (liabilityId != null) 'liability_id': liabilityId,
    });
  }

  RecurringsCompanion copyWith({
    Value<int>? id,
    Value<int>? memberId,
    Value<String>? kind,
    Value<int>? amountPaise,
    Value<String>? every,
    Value<int>? day,
    Value<int?>? instrumentId,
    Value<int?>? liabilityId,
  }) {
    return RecurringsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      kind: kind ?? this.kind,
      amountPaise: amountPaise ?? this.amountPaise,
      every: every ?? this.every,
      day: day ?? this.day,
      instrumentId: instrumentId ?? this.instrumentId,
      liabilityId: liabilityId ?? this.liabilityId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (every.present) {
      map['every'] = Variable<String>(every.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (instrumentId.present) {
      map['instrument_id'] = Variable<int>(instrumentId.value);
    }
    if (liabilityId.present) {
      map['liability_id'] = Variable<int>(liabilityId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('kind: $kind, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('every: $every, ')
          ..write('day: $day, ')
          ..write('instrumentId: $instrumentId, ')
          ..write('liabilityId: $liabilityId')
          ..write(')'))
        .toString();
  }
}

class $SnapshotsTable extends Snapshots
    with TableInfo<$SnapshotsTable, Snapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES members (id)',
    ),
  );
  static const VerificationMeta _assetsPaiseMeta = const VerificationMeta(
    'assetsPaise',
  );
  @override
  late final GeneratedColumn<int> assetsPaise = GeneratedColumn<int>(
    'assets_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liabilitiesPaiseMeta = const VerificationMeta(
    'liabilitiesPaise',
  );
  @override
  late final GeneratedColumn<int> liabilitiesPaise = GeneratedColumn<int>(
    'liabilities_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byClassJsonMeta = const VerificationMeta(
    'byClassJson',
  );
  @override
  late final GeneratedColumn<String> byClassJson = GeneratedColumn<String>(
    'by_class_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    month,
    memberId,
    assetsPaise,
    liabilitiesPaise,
    byClassJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<Snapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('assets_paise')) {
      context.handle(
        _assetsPaiseMeta,
        assetsPaise.isAcceptableOrUnknown(
          data['assets_paise']!,
          _assetsPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assetsPaiseMeta);
    }
    if (data.containsKey('liabilities_paise')) {
      context.handle(
        _liabilitiesPaiseMeta,
        liabilitiesPaise.isAcceptableOrUnknown(
          data['liabilities_paise']!,
          _liabilitiesPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liabilitiesPaiseMeta);
    }
    if (data.containsKey('by_class_json')) {
      context.handle(
        _byClassJsonMeta,
        byClassJson.isAcceptableOrUnknown(
          data['by_class_json']!,
          _byClassJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_byClassJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {month, memberId};
  @override
  Snapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Snapshot(
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      assetsPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assets_paise'],
      )!,
      liabilitiesPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}liabilities_paise'],
      )!,
      byClassJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}by_class_json'],
      )!,
    );
  }

  @override
  $SnapshotsTable createAlias(String alias) {
    return $SnapshotsTable(attachedDatabase, alias);
  }
}

class Snapshot extends DataClass implements Insertable<Snapshot> {
  final String month;
  final int memberId;
  final int assetsPaise;
  final int liabilitiesPaise;
  final String byClassJson;
  const Snapshot({
    required this.month,
    required this.memberId,
    required this.assetsPaise,
    required this.liabilitiesPaise,
    required this.byClassJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month'] = Variable<String>(month);
    map['member_id'] = Variable<int>(memberId);
    map['assets_paise'] = Variable<int>(assetsPaise);
    map['liabilities_paise'] = Variable<int>(liabilitiesPaise);
    map['by_class_json'] = Variable<String>(byClassJson);
    return map;
  }

  SnapshotsCompanion toCompanion(bool nullToAbsent) {
    return SnapshotsCompanion(
      month: Value(month),
      memberId: Value(memberId),
      assetsPaise: Value(assetsPaise),
      liabilitiesPaise: Value(liabilitiesPaise),
      byClassJson: Value(byClassJson),
    );
  }

  factory Snapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Snapshot(
      month: serializer.fromJson<String>(json['month']),
      memberId: serializer.fromJson<int>(json['memberId']),
      assetsPaise: serializer.fromJson<int>(json['assetsPaise']),
      liabilitiesPaise: serializer.fromJson<int>(json['liabilitiesPaise']),
      byClassJson: serializer.fromJson<String>(json['byClassJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<String>(month),
      'memberId': serializer.toJson<int>(memberId),
      'assetsPaise': serializer.toJson<int>(assetsPaise),
      'liabilitiesPaise': serializer.toJson<int>(liabilitiesPaise),
      'byClassJson': serializer.toJson<String>(byClassJson),
    };
  }

  Snapshot copyWith({
    String? month,
    int? memberId,
    int? assetsPaise,
    int? liabilitiesPaise,
    String? byClassJson,
  }) => Snapshot(
    month: month ?? this.month,
    memberId: memberId ?? this.memberId,
    assetsPaise: assetsPaise ?? this.assetsPaise,
    liabilitiesPaise: liabilitiesPaise ?? this.liabilitiesPaise,
    byClassJson: byClassJson ?? this.byClassJson,
  );
  Snapshot copyWithCompanion(SnapshotsCompanion data) {
    return Snapshot(
      month: data.month.present ? data.month.value : this.month,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      assetsPaise: data.assetsPaise.present
          ? data.assetsPaise.value
          : this.assetsPaise,
      liabilitiesPaise: data.liabilitiesPaise.present
          ? data.liabilitiesPaise.value
          : this.liabilitiesPaise,
      byClassJson: data.byClassJson.present
          ? data.byClassJson.value
          : this.byClassJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Snapshot(')
          ..write('month: $month, ')
          ..write('memberId: $memberId, ')
          ..write('assetsPaise: $assetsPaise, ')
          ..write('liabilitiesPaise: $liabilitiesPaise, ')
          ..write('byClassJson: $byClassJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(month, memberId, assetsPaise, liabilitiesPaise, byClassJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Snapshot &&
          other.month == this.month &&
          other.memberId == this.memberId &&
          other.assetsPaise == this.assetsPaise &&
          other.liabilitiesPaise == this.liabilitiesPaise &&
          other.byClassJson == this.byClassJson);
}

class SnapshotsCompanion extends UpdateCompanion<Snapshot> {
  final Value<String> month;
  final Value<int> memberId;
  final Value<int> assetsPaise;
  final Value<int> liabilitiesPaise;
  final Value<String> byClassJson;
  final Value<int> rowid;
  const SnapshotsCompanion({
    this.month = const Value.absent(),
    this.memberId = const Value.absent(),
    this.assetsPaise = const Value.absent(),
    this.liabilitiesPaise = const Value.absent(),
    this.byClassJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SnapshotsCompanion.insert({
    required String month,
    required int memberId,
    required int assetsPaise,
    required int liabilitiesPaise,
    required String byClassJson,
    this.rowid = const Value.absent(),
  }) : month = Value(month),
       memberId = Value(memberId),
       assetsPaise = Value(assetsPaise),
       liabilitiesPaise = Value(liabilitiesPaise),
       byClassJson = Value(byClassJson);
  static Insertable<Snapshot> custom({
    Expression<String>? month,
    Expression<int>? memberId,
    Expression<int>? assetsPaise,
    Expression<int>? liabilitiesPaise,
    Expression<String>? byClassJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (memberId != null) 'member_id': memberId,
      if (assetsPaise != null) 'assets_paise': assetsPaise,
      if (liabilitiesPaise != null) 'liabilities_paise': liabilitiesPaise,
      if (byClassJson != null) 'by_class_json': byClassJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SnapshotsCompanion copyWith({
    Value<String>? month,
    Value<int>? memberId,
    Value<int>? assetsPaise,
    Value<int>? liabilitiesPaise,
    Value<String>? byClassJson,
    Value<int>? rowid,
  }) {
    return SnapshotsCompanion(
      month: month ?? this.month,
      memberId: memberId ?? this.memberId,
      assetsPaise: assetsPaise ?? this.assetsPaise,
      liabilitiesPaise: liabilitiesPaise ?? this.liabilitiesPaise,
      byClassJson: byClassJson ?? this.byClassJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (assetsPaise.present) {
      map['assets_paise'] = Variable<int>(assetsPaise.value);
    }
    if (liabilitiesPaise.present) {
      map['liabilities_paise'] = Variable<int>(liabilitiesPaise.value);
    }
    if (byClassJson.present) {
      map['by_class_json'] = Variable<String>(byClassJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotsCompanion(')
          ..write('month: $month, ')
          ..write('memberId: $memberId, ')
          ..write('assetsPaise: $assetsPaise, ')
          ..write('liabilitiesPaise: $liabilitiesPaise, ')
          ..write('byClassJson: $byClassJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CasStatementsTable extends CasStatements
    with TableInfo<$CasStatementsTable, CasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CasStatementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _importedOnMeta = const VerificationMeta(
    'importedOn',
  );
  @override
  late final GeneratedColumn<DateTime> importedOn = GeneratedColumn<DateTime>(
    'imported_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, importedOn, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cas_statements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('imported_on')) {
      context.handle(
        _importedOnMeta,
        importedOn.isAcceptableOrUnknown(data['imported_on']!, _importedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_importedOnMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CasRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      importedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_on'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $CasStatementsTable createAlias(String alias) {
    return $CasStatementsTable(attachedDatabase, alias);
  }
}

class CasRow extends DataClass implements Insertable<CasRow> {
  final int id;
  final DateTime importedOn;
  final String json;
  const CasRow({
    required this.id,
    required this.importedOn,
    required this.json,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['imported_on'] = Variable<DateTime>(importedOn);
    map['json'] = Variable<String>(json);
    return map;
  }

  CasStatementsCompanion toCompanion(bool nullToAbsent) {
    return CasStatementsCompanion(
      id: Value(id),
      importedOn: Value(importedOn),
      json: Value(json),
    );
  }

  factory CasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CasRow(
      id: serializer.fromJson<int>(json['id']),
      importedOn: serializer.fromJson<DateTime>(json['importedOn']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'importedOn': serializer.toJson<DateTime>(importedOn),
      'json': serializer.toJson<String>(json),
    };
  }

  CasRow copyWith({int? id, DateTime? importedOn, String? json}) => CasRow(
    id: id ?? this.id,
    importedOn: importedOn ?? this.importedOn,
    json: json ?? this.json,
  );
  CasRow copyWithCompanion(CasStatementsCompanion data) {
    return CasRow(
      id: data.id.present ? data.id.value : this.id,
      importedOn: data.importedOn.present
          ? data.importedOn.value
          : this.importedOn,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CasRow(')
          ..write('id: $id, ')
          ..write('importedOn: $importedOn, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, importedOn, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CasRow &&
          other.id == this.id &&
          other.importedOn == this.importedOn &&
          other.json == this.json);
}

class CasStatementsCompanion extends UpdateCompanion<CasRow> {
  final Value<int> id;
  final Value<DateTime> importedOn;
  final Value<String> json;
  const CasStatementsCompanion({
    this.id = const Value.absent(),
    this.importedOn = const Value.absent(),
    this.json = const Value.absent(),
  });
  CasStatementsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime importedOn,
    required String json,
  }) : importedOn = Value(importedOn),
       json = Value(json);
  static Insertable<CasRow> custom({
    Expression<int>? id,
    Expression<DateTime>? importedOn,
    Expression<String>? json,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (importedOn != null) 'imported_on': importedOn,
      if (json != null) 'json': json,
    });
  }

  CasStatementsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? importedOn,
    Value<String>? json,
  }) {
    return CasStatementsCompanion(
      id: id ?? this.id,
      importedOn: importedOn ?? this.importedOn,
      json: json ?? this.json,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (importedOn.present) {
      map['imported_on'] = Variable<DateTime>(importedOn.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CasStatementsCompanion(')
          ..write('id: $id, ')
          ..write('importedOn: $importedOn, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }
}

abstract class _$HisaabDb extends GeneratedDatabase {
  _$HisaabDb(QueryExecutor e) : super(e);
  $HisaabDbManager get managers => $HisaabDbManager(this);
  late final $MembersTable members = $MembersTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $InstrumentsTable instruments = $InstrumentsTable(this);
  late final $HoldingsTable holdings = $HoldingsTable(this);
  late final $PricesTable prices = $PricesTable(this);
  late final $LiabilitiesTable liabilities = $LiabilitiesTable(this);
  late final $RecurringsTable recurrings = $RecurringsTable(this);
  late final $SnapshotsTable snapshots = $SnapshotsTable(this);
  late final $CasStatementsTable casStatements = $CasStatementsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    members,
    accounts,
    instruments,
    holdings,
    prices,
    liabilities,
    recurrings,
    snapshots,
    casStatements,
  ];
}

typedef $$MembersTableCreateCompanionBuilder = MembersCompanion Function({
  Value<int> id,
  required String name,
  Value<String> relation,
  Value<String?> panMasked,
});
typedef $$MembersTableUpdateCompanionBuilder = MembersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> relation,
  Value<String?> panMasked,
});

final class $$MembersTableReferences
    extends BaseReferences<_$HisaabDb, $MembersTable, Member> {
  $$MembersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AccountsTable, List<Account>> _accountsRefsTable(
    _$HisaabDb db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: 'members__id__accounts__member_id',
  );

  $$AccountsTableProcessedTableManager get accountsRefs {
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LiabilitiesTable, List<Liability>>
  _liabilitiesRefsTable(_$HisaabDb db) => MultiTypedResultKey.fromTable(
    db.liabilities,
    aliasName: 'members__id__liabilities__member_id',
  );

  $$LiabilitiesTableProcessedTableManager get liabilitiesRefs {
    final manager = $$LiabilitiesTableTableManager(
      $_db,
      $_db.liabilities,
    ).filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_liabilitiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$HisaabDb db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'members__id__recurrings__member_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SnapshotsTable, List<Snapshot>>
  _snapshotsRefsTable(_$HisaabDb db) => MultiTypedResultKey.fromTable(
    db.snapshots,
    aliasName: 'members__id__snapshots__member_id',
  );

  $$SnapshotsTableProcessedTableManager get snapshotsRefs {
    final manager = $$SnapshotsTableTableManager(
      $_db,
      $_db.snapshots,
    ).filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_snapshotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MembersTableFilterComposer extends Composer<_$HisaabDb, $MembersTable> {
  $$MembersTableFilterComposer({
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

  ColumnFilters<String> get relation => $composableBuilder(
    column: $table.relation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get panMasked => $composableBuilder(
    column: $table.panMasked,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountsRefs(
    Expression<bool> Function($$AccountsTableFilterComposer f) f,
  ) {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> liabilitiesRefs(
    Expression<bool> Function($$LiabilitiesTableFilterComposer f) f,
  ) {
    final $$LiabilitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableFilterComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> snapshotsRefs(
    Expression<bool> Function($$SnapshotsTableFilterComposer f) f,
  ) {
    final $$SnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.snapshots,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.snapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MembersTableOrderingComposer
    extends Composer<_$HisaabDb, $MembersTable> {
  $$MembersTableOrderingComposer({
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

  ColumnOrderings<String> get relation => $composableBuilder(
    column: $table.relation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get panMasked => $composableBuilder(
    column: $table.panMasked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$HisaabDb, $MembersTable> {
  $$MembersTableAnnotationComposer({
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

  GeneratedColumn<String> get relation =>
      $composableBuilder(column: $table.relation, builder: (column) => column);

  GeneratedColumn<String> get panMasked =>
      $composableBuilder(column: $table.panMasked, builder: (column) => column);

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($$AccountsTableAnnotationComposer a) f,
  ) {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> liabilitiesRefs<T extends Object>(
    Expression<T> Function($$LiabilitiesTableAnnotationComposer a) f,
  ) {
    final $$LiabilitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> snapshotsRefs<T extends Object>(
    Expression<T> Function($$SnapshotsTableAnnotationComposer a) f,
  ) {
    final $$SnapshotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.snapshots,
      getReferencedColumn: (t) => t.memberId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SnapshotsTableAnnotationComposer(
            $db: $db,
            $table: $db.snapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $MembersTable,
          Member,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (Member, $$MembersTableReferences),
          Member,
          PrefetchHooks Function({
            bool accountsRefs,
            bool liabilitiesRefs,
            bool recurringsRefs,
            bool snapshotsRefs,
          })
        > {
  $$MembersTableTableManager(_$HisaabDb db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> relation = const Value.absent(),
                Value<String?> panMasked = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                name: name,
                relation: relation,
                panMasked: panMasked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> relation = const Value.absent(),
                Value<String?> panMasked = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                name: name,
                relation: relation,
                panMasked: panMasked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembersTable, Member>(table),
                  $$MembersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountsRefs = false,
                liabilitiesRefs = false,
                recurringsRefs = false,
                snapshotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsRefs) db.accounts,
                    if (liabilitiesRefs) db.liabilities,
                    if (recurringsRefs) db.recurrings,
                    if (snapshotsRefs) db.snapshots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountsRefs)
                        await $_getPrefetchedDataByColumns<
                          Member,
                          $MembersTable,
                          Account,
                          $AccountsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MembersTableReferences
                              ._accountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembersTableReferences(
                                db,
                                table,
                                p0,
                              ).accountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'member_id',
                          typedResults: items,
                        ),
                      if (liabilitiesRefs)
                        await $_getPrefetchedDataByColumns<
                          Member,
                          $MembersTable,
                          Liability,
                          $LiabilitiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MembersTableReferences
                              ._liabilitiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembersTableReferences(
                                db,
                                table,
                                p0,
                              ).liabilitiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'member_id',
                          typedResults: items,
                        ),
                      if (recurringsRefs)
                        await $_getPrefetchedDataByColumns<
                          Member,
                          $MembersTable,
                          Recurring,
                          $RecurringsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MembersTableReferences
                              ._recurringsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembersTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'member_id',
                          typedResults: items,
                        ),
                      if (snapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Member,
                          $MembersTable,
                          Snapshot,
                          $SnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MembersTableReferences
                              ._snapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MembersTableReferences(
                                db,
                                table,
                                p0,
                              ).snapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'member_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $MembersTable,
      Member,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (Member, $$MembersTableReferences),
      Member,
      PrefetchHooks Function({
        bool accountsRefs,
        bool liabilitiesRefs,
        bool recurringsRefs,
        bool snapshotsRefs,
      })
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required int memberId,
  required String kind,
  Value<String> provider,
  Value<String?> refMasked,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<int> memberId,
  Value<String> kind,
  Value<String> provider,
  Value<String?> refMasked,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$HisaabDb, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$HisaabDb db) =>
      db.members.createAlias('accounts__member_id__members__id');

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager(
      $_db,
      $_db.members,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$HoldingsTable, List<Holding>> _holdingsRefsTable(
    _$HisaabDb db,
  ) => MultiTypedResultKey.fromTable(
    db.holdings,
    aliasName: 'accounts__id__holdings__account_id',
  );

  $$HoldingsTableProcessedTableManager get holdingsRefs {
    final manager = $$HoldingsTableTableManager(
      $_db,
      $_db.holdings,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_holdingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$HisaabDb, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refMasked => $composableBuilder(
    column: $table.refMasked,
    builder: (column) => ColumnFilters(column),
  );

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableFilterComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> holdingsRefs(
    Expression<bool> Function($$HoldingsTableFilterComposer f) f,
  ) {
    final $$HoldingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.holdings,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HoldingsTableFilterComposer(
            $db: $db,
            $table: $db.holdings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$HisaabDb, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refMasked => $composableBuilder(
    column: $table.refMasked,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableOrderingComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$HisaabDb, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get refMasked =>
      $composableBuilder(column: $table.refMasked, builder: (column) => column);

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableAnnotationComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> holdingsRefs<T extends Object>(
    Expression<T> Function($$HoldingsTableAnnotationComposer a) f,
  ) {
    final $$HoldingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.holdings,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HoldingsTableAnnotationComposer(
            $db: $db,
            $table: $db.holdings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({bool memberId, bool holdingsRefs})
        > {
  $$AccountsTableTableManager(_$HisaabDb db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String?> refMasked = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                memberId: memberId,
                kind: kind,
                provider: provider,
                refMasked: refMasked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memberId,
                required String kind,
                Value<String> provider = const Value.absent(),
                Value<String?> refMasked = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                memberId: memberId,
                kind: kind,
                provider: provider,
                refMasked: refMasked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({memberId = false, holdingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (holdingsRefs) db.holdings],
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
                    if (memberId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.memberId,
                        referencedTable: $$AccountsTableReferences
                            ._memberIdTable(db),
                        referencedColumn: $$AccountsTableReferences
                            ._memberIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (holdingsRefs)
                    await $_getPrefetchedDataByColumns<
                      Account,
                      $AccountsTable,
                      Holding,
                      $HoldingsTable
                    >(
                      currentTable: table,
                      referencedTable: $$AccountsTableReferences
                          ._holdingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AccountsTableReferences(db, table, p0).holdingsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'account_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool memberId, bool holdingsRefs})
    >;
typedef $$InstrumentsTableCreateCompanionBuilder =
    InstrumentsCompanion Function({
      Value<int> id,
      required String kind,
      Value<String?> isin,
      Value<String?> amfiCode,
      required String name,
      Value<String?> category,
      Value<bool?> isDirect,
    });
typedef $$InstrumentsTableUpdateCompanionBuilder =
    InstrumentsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String?> isin,
      Value<String?> amfiCode,
      Value<String> name,
      Value<String?> category,
      Value<bool?> isDirect,
    });

final class $$InstrumentsTableReferences
    extends BaseReferences<_$HisaabDb, $InstrumentsTable, Instrument> {
  $$InstrumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HoldingsTable, List<Holding>> _holdingsRefsTable(
    _$HisaabDb db,
  ) => MultiTypedResultKey.fromTable(
    db.holdings,
    aliasName: 'instruments__id__holdings__instrument_id',
  );

  $$HoldingsTableProcessedTableManager get holdingsRefs {
    final manager = $$HoldingsTableTableManager(
      $_db,
      $_db.holdings,
    ).filter((f) => f.instrumentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_holdingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PricesTable, List<Price>> _pricesRefsTable(
    _$HisaabDb db,
  ) => MultiTypedResultKey.fromTable(
    db.prices,
    aliasName: 'instruments__id__prices__instrument_id',
  );

  $$PricesTableProcessedTableManager get pricesRefs {
    final manager = $$PricesTableTableManager(
      $_db,
      $_db.prices,
    ).filter((f) => f.instrumentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pricesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$HisaabDb db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'instruments__id__recurrings__instrument_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.instrumentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InstrumentsTableFilterComposer
    extends Composer<_$HisaabDb, $InstrumentsTable> {
  $$InstrumentsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isin => $composableBuilder(
    column: $table.isin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amfiCode => $composableBuilder(
    column: $table.amfiCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirect => $composableBuilder(
    column: $table.isDirect,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> holdingsRefs(
    Expression<bool> Function($$HoldingsTableFilterComposer f) f,
  ) {
    final $$HoldingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.holdings,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HoldingsTableFilterComposer(
            $db: $db,
            $table: $db.holdings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pricesRefs(
    Expression<bool> Function($$PricesTableFilterComposer f) f,
  ) {
    final $$PricesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prices,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PricesTableFilterComposer(
            $db: $db,
            $table: $db.prices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InstrumentsTableOrderingComposer
    extends Composer<_$HisaabDb, $InstrumentsTable> {
  $$InstrumentsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isin => $composableBuilder(
    column: $table.isin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amfiCode => $composableBuilder(
    column: $table.amfiCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirect => $composableBuilder(
    column: $table.isDirect,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstrumentsTableAnnotationComposer
    extends Composer<_$HisaabDb, $InstrumentsTable> {
  $$InstrumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get isin =>
      $composableBuilder(column: $table.isin, builder: (column) => column);

  GeneratedColumn<String> get amfiCode =>
      $composableBuilder(column: $table.amfiCode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isDirect =>
      $composableBuilder(column: $table.isDirect, builder: (column) => column);

  Expression<T> holdingsRefs<T extends Object>(
    Expression<T> Function($$HoldingsTableAnnotationComposer a) f,
  ) {
    final $$HoldingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.holdings,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HoldingsTableAnnotationComposer(
            $db: $db,
            $table: $db.holdings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pricesRefs<T extends Object>(
    Expression<T> Function($$PricesTableAnnotationComposer a) f,
  ) {
    final $$PricesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prices,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PricesTableAnnotationComposer(
            $db: $db,
            $table: $db.prices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.instrumentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InstrumentsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $InstrumentsTable,
          Instrument,
          $$InstrumentsTableFilterComposer,
          $$InstrumentsTableOrderingComposer,
          $$InstrumentsTableAnnotationComposer,
          $$InstrumentsTableCreateCompanionBuilder,
          $$InstrumentsTableUpdateCompanionBuilder,
          (Instrument, $$InstrumentsTableReferences),
          Instrument,
          PrefetchHooks Function({
            bool holdingsRefs,
            bool pricesRefs,
            bool recurringsRefs,
          })
        > {
  $$InstrumentsTableTableManager(_$HisaabDb db, $InstrumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstrumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InstrumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InstrumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> isin = const Value.absent(),
                Value<String?> amfiCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<bool?> isDirect = const Value.absent(),
              }) => InstrumentsCompanion(
                id: id,
                kind: kind,
                isin: isin,
                amfiCode: amfiCode,
                name: name,
                category: category,
                isDirect: isDirect,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                Value<String?> isin = const Value.absent(),
                Value<String?> amfiCode = const Value.absent(),
                required String name,
                Value<String?> category = const Value.absent(),
                Value<bool?> isDirect = const Value.absent(),
              }) => InstrumentsCompanion.insert(
                id: id,
                kind: kind,
                isin: isin,
                amfiCode: amfiCode,
                name: name,
                category: category,
                isDirect: isDirect,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstrumentsTable, Instrument>(table),
                  $$InstrumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                holdingsRefs = false,
                pricesRefs = false,
                recurringsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (holdingsRefs) db.holdings,
                    if (pricesRefs) db.prices,
                    if (recurringsRefs) db.recurrings,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (holdingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Instrument,
                          $InstrumentsTable,
                          Holding,
                          $HoldingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InstrumentsTableReferences
                              ._holdingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InstrumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).holdingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'instrument_id',
                          typedResults: items,
                        ),
                      if (pricesRefs)
                        await $_getPrefetchedDataByColumns<
                          Instrument,
                          $InstrumentsTable,
                          Price,
                          $PricesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InstrumentsTableReferences
                              ._pricesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InstrumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).pricesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'instrument_id',
                          typedResults: items,
                        ),
                      if (recurringsRefs)
                        await $_getPrefetchedDataByColumns<
                          Instrument,
                          $InstrumentsTable,
                          Recurring,
                          $RecurringsTable
                        >(
                          currentTable: table,
                          referencedTable: $$InstrumentsTableReferences
                              ._recurringsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InstrumentsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'instrument_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InstrumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $InstrumentsTable,
      Instrument,
      $$InstrumentsTableFilterComposer,
      $$InstrumentsTableOrderingComposer,
      $$InstrumentsTableAnnotationComposer,
      $$InstrumentsTableCreateCompanionBuilder,
      $$InstrumentsTableUpdateCompanionBuilder,
      (Instrument, $$InstrumentsTableReferences),
      Instrument,
      PrefetchHooks Function({
        bool holdingsRefs,
        bool pricesRefs,
        bool recurringsRefs,
      })
    >;
typedef $$HoldingsTableCreateCompanionBuilder = HoldingsCompanion Function({
  Value<int> id,
  required int accountId,
  required int instrumentId,
  Value<int?> unitsMilli,
  Value<int?> manualValuePaise,
  required DateTime openedOn,
});
typedef $$HoldingsTableUpdateCompanionBuilder = HoldingsCompanion Function({
  Value<int> id,
  Value<int> accountId,
  Value<int> instrumentId,
  Value<int?> unitsMilli,
  Value<int?> manualValuePaise,
  Value<DateTime> openedOn,
});

final class $$HoldingsTableReferences
    extends BaseReferences<_$HisaabDb, $HoldingsTable, Holding> {
  $$HoldingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$HisaabDb db) =>
      db.accounts.createAlias('holdings__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InstrumentsTable _instrumentIdTable(_$HisaabDb db) =>
      db.instruments.createAlias('holdings__instrument_id__instruments__id');

  $$InstrumentsTableProcessedTableManager get instrumentId {
    final $_column = $_itemColumn<int>('instrument_id')!;

    final manager = $$InstrumentsTableTableManager(
      $_db,
      $_db.instruments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HoldingsTableFilterComposer
    extends Composer<_$HisaabDb, $HoldingsTable> {
  $$HoldingsTableFilterComposer({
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

  ColumnFilters<int> get unitsMilli => $composableBuilder(
    column: $table.unitsMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualValuePaise => $composableBuilder(
    column: $table.manualValuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableFilterComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HoldingsTableOrderingComposer
    extends Composer<_$HisaabDb, $HoldingsTable> {
  $$HoldingsTableOrderingComposer({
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

  ColumnOrderings<int> get unitsMilli => $composableBuilder(
    column: $table.unitsMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualValuePaise => $composableBuilder(
    column: $table.manualValuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableOrderingComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HoldingsTableAnnotationComposer
    extends Composer<_$HisaabDb, $HoldingsTable> {
  $$HoldingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get unitsMilli => $composableBuilder(
    column: $table.unitsMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get manualValuePaise => $composableBuilder(
    column: $table.manualValuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HoldingsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $HoldingsTable,
          Holding,
          $$HoldingsTableFilterComposer,
          $$HoldingsTableOrderingComposer,
          $$HoldingsTableAnnotationComposer,
          $$HoldingsTableCreateCompanionBuilder,
          $$HoldingsTableUpdateCompanionBuilder,
          (Holding, $$HoldingsTableReferences),
          Holding,
          PrefetchHooks Function({bool accountId, bool instrumentId})
        > {
  $$HoldingsTableTableManager(_$HisaabDb db, $HoldingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HoldingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HoldingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HoldingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int> instrumentId = const Value.absent(),
                Value<int?> unitsMilli = const Value.absent(),
                Value<int?> manualValuePaise = const Value.absent(),
                Value<DateTime> openedOn = const Value.absent(),
              }) => HoldingsCompanion(
                id: id,
                accountId: accountId,
                instrumentId: instrumentId,
                unitsMilli: unitsMilli,
                manualValuePaise: manualValuePaise,
                openedOn: openedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int accountId,
                required int instrumentId,
                Value<int?> unitsMilli = const Value.absent(),
                Value<int?> manualValuePaise = const Value.absent(),
                required DateTime openedOn,
              }) => HoldingsCompanion.insert(
                id: id,
                accountId: accountId,
                instrumentId: instrumentId,
                unitsMilli: unitsMilli,
                manualValuePaise: manualValuePaise,
                openedOn: openedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HoldingsTable, Holding>(table),
                  $$HoldingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, instrumentId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$HoldingsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$HoldingsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (instrumentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.instrumentId,
                        referencedTable: $$HoldingsTableReferences
                            ._instrumentIdTable(db),
                        referencedColumn: $$HoldingsTableReferences
                            ._instrumentIdTable(db)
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

typedef $$HoldingsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $HoldingsTable,
      Holding,
      $$HoldingsTableFilterComposer,
      $$HoldingsTableOrderingComposer,
      $$HoldingsTableAnnotationComposer,
      $$HoldingsTableCreateCompanionBuilder,
      $$HoldingsTableUpdateCompanionBuilder,
      (Holding, $$HoldingsTableReferences),
      Holding,
      PrefetchHooks Function({bool accountId, bool instrumentId})
    >;
typedef $$PricesTableCreateCompanionBuilder = PricesCompanion Function({
  required int instrumentId,
  required DateTime date,
  required int valuePaise,
  required String source,
  Value<int> rowid,
});
typedef $$PricesTableUpdateCompanionBuilder = PricesCompanion Function({
  Value<int> instrumentId,
  Value<DateTime> date,
  Value<int> valuePaise,
  Value<String> source,
  Value<int> rowid,
});

final class $$PricesTableReferences
    extends BaseReferences<_$HisaabDb, $PricesTable, Price> {
  $$PricesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InstrumentsTable _instrumentIdTable(_$HisaabDb db) =>
      db.instruments.createAlias('prices__instrument_id__instruments__id');

  $$InstrumentsTableProcessedTableManager get instrumentId {
    final $_column = $_itemColumn<int>('instrument_id')!;

    final manager = $$InstrumentsTableTableManager(
      $_db,
      $_db.instruments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PricesTableFilterComposer extends Composer<_$HisaabDb, $PricesTable> {
  $$PricesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valuePaise => $composableBuilder(
    column: $table.valuePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableFilterComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricesTableOrderingComposer extends Composer<_$HisaabDb, $PricesTable> {
  $$PricesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valuePaise => $composableBuilder(
    column: $table.valuePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableOrderingComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricesTableAnnotationComposer
    extends Composer<_$HisaabDb, $PricesTable> {
  $$PricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get valuePaise => $composableBuilder(
    column: $table.valuePaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PricesTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $PricesTable,
          Price,
          $$PricesTableFilterComposer,
          $$PricesTableOrderingComposer,
          $$PricesTableAnnotationComposer,
          $$PricesTableCreateCompanionBuilder,
          $$PricesTableUpdateCompanionBuilder,
          (Price, $$PricesTableReferences),
          Price,
          PrefetchHooks Function({bool instrumentId})
        > {
  $$PricesTableTableManager(_$HisaabDb db, $PricesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> instrumentId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> valuePaise = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PricesCompanion(
                instrumentId: instrumentId,
                date: date,
                valuePaise: valuePaise,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int instrumentId,
                required DateTime date,
                required int valuePaise,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => PricesCompanion.insert(
                instrumentId: instrumentId,
                date: date,
                valuePaise: valuePaise,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PricesTable, Price>(table),
                  $$PricesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({instrumentId = false}) {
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
                    if (instrumentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.instrumentId,
                        referencedTable: $$PricesTableReferences
                            ._instrumentIdTable(db),
                        referencedColumn: $$PricesTableReferences
                            ._instrumentIdTable(db)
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

typedef $$PricesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $PricesTable,
      Price,
      $$PricesTableFilterComposer,
      $$PricesTableOrderingComposer,
      $$PricesTableAnnotationComposer,
      $$PricesTableCreateCompanionBuilder,
      $$PricesTableUpdateCompanionBuilder,
      (Price, $$PricesTableReferences),
      Price,
      PrefetchHooks Function({bool instrumentId})
    >;
typedef $$LiabilitiesTableCreateCompanionBuilder =
    LiabilitiesCompanion Function({
      Value<int> id,
      required int memberId,
      required String kind,
      Value<String> name,
      required int principalPaise,
      required int rateBp,
      required int emiPaise,
      required DateTime startOn,
      required int tenureMonths,
      Value<int?> manualOutstandingPaise,
    });
typedef $$LiabilitiesTableUpdateCompanionBuilder =
    LiabilitiesCompanion Function({
      Value<int> id,
      Value<int> memberId,
      Value<String> kind,
      Value<String> name,
      Value<int> principalPaise,
      Value<int> rateBp,
      Value<int> emiPaise,
      Value<DateTime> startOn,
      Value<int> tenureMonths,
      Value<int?> manualOutstandingPaise,
    });

final class $$LiabilitiesTableReferences
    extends BaseReferences<_$HisaabDb, $LiabilitiesTable, Liability> {
  $$LiabilitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$HisaabDb db) =>
      db.members.createAlias('liabilities__member_id__members__id');

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager(
      $_db,
      $_db.members,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$HisaabDb db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'liabilities__id__recurrings__liability_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.liabilityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LiabilitiesTableFilterComposer
    extends Composer<_$HisaabDb, $LiabilitiesTable> {
  $$LiabilitiesTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emiPaise => $composableBuilder(
    column: $table.emiPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tenureMonths => $composableBuilder(
    column: $table.tenureMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manualOutstandingPaise => $composableBuilder(
    column: $table.manualOutstandingPaise,
    builder: (column) => ColumnFilters(column),
  );

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableFilterComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.liabilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LiabilitiesTableOrderingComposer
    extends Composer<_$HisaabDb, $LiabilitiesTable> {
  $$LiabilitiesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emiPaise => $composableBuilder(
    column: $table.emiPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startOn => $composableBuilder(
    column: $table.startOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tenureMonths => $composableBuilder(
    column: $table.tenureMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manualOutstandingPaise => $composableBuilder(
    column: $table.manualOutstandingPaise,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableOrderingComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LiabilitiesTableAnnotationComposer
    extends Composer<_$HisaabDb, $LiabilitiesTable> {
  $$LiabilitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateBp =>
      $composableBuilder(column: $table.rateBp, builder: (column) => column);

  GeneratedColumn<int> get emiPaise =>
      $composableBuilder(column: $table.emiPaise, builder: (column) => column);

  GeneratedColumn<DateTime> get startOn =>
      $composableBuilder(column: $table.startOn, builder: (column) => column);

  GeneratedColumn<int> get tenureMonths => $composableBuilder(
    column: $table.tenureMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get manualOutstandingPaise => $composableBuilder(
    column: $table.manualOutstandingPaise,
    builder: (column) => column,
  );

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableAnnotationComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.liabilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LiabilitiesTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $LiabilitiesTable,
          Liability,
          $$LiabilitiesTableFilterComposer,
          $$LiabilitiesTableOrderingComposer,
          $$LiabilitiesTableAnnotationComposer,
          $$LiabilitiesTableCreateCompanionBuilder,
          $$LiabilitiesTableUpdateCompanionBuilder,
          (Liability, $$LiabilitiesTableReferences),
          Liability,
          PrefetchHooks Function({bool memberId, bool recurringsRefs})
        > {
  $$LiabilitiesTableTableManager(_$HisaabDb db, $LiabilitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LiabilitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LiabilitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LiabilitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> principalPaise = const Value.absent(),
                Value<int> rateBp = const Value.absent(),
                Value<int> emiPaise = const Value.absent(),
                Value<DateTime> startOn = const Value.absent(),
                Value<int> tenureMonths = const Value.absent(),
                Value<int?> manualOutstandingPaise = const Value.absent(),
              }) => LiabilitiesCompanion(
                id: id,
                memberId: memberId,
                kind: kind,
                name: name,
                principalPaise: principalPaise,
                rateBp: rateBp,
                emiPaise: emiPaise,
                startOn: startOn,
                tenureMonths: tenureMonths,
                manualOutstandingPaise: manualOutstandingPaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memberId,
                required String kind,
                Value<String> name = const Value.absent(),
                required int principalPaise,
                required int rateBp,
                required int emiPaise,
                required DateTime startOn,
                required int tenureMonths,
                Value<int?> manualOutstandingPaise = const Value.absent(),
              }) => LiabilitiesCompanion.insert(
                id: id,
                memberId: memberId,
                kind: kind,
                name: name,
                principalPaise: principalPaise,
                rateBp: rateBp,
                emiPaise: emiPaise,
                startOn: startOn,
                tenureMonths: tenureMonths,
                manualOutstandingPaise: manualOutstandingPaise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LiabilitiesTable, Liability>(table),
                  $$LiabilitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({memberId = false, recurringsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (recurringsRefs) db.recurrings],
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
                    if (memberId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.memberId,
                        referencedTable: $$LiabilitiesTableReferences
                            ._memberIdTable(db),
                        referencedColumn: $$LiabilitiesTableReferences
                            ._memberIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recurringsRefs)
                    await $_getPrefetchedDataByColumns<
                      Liability,
                      $LiabilitiesTable,
                      Recurring,
                      $RecurringsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LiabilitiesTableReferences
                          ._recurringsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LiabilitiesTableReferences(
                            db,
                            table,
                            p0,
                          ).recurringsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'liability_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LiabilitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $LiabilitiesTable,
      Liability,
      $$LiabilitiesTableFilterComposer,
      $$LiabilitiesTableOrderingComposer,
      $$LiabilitiesTableAnnotationComposer,
      $$LiabilitiesTableCreateCompanionBuilder,
      $$LiabilitiesTableUpdateCompanionBuilder,
      (Liability, $$LiabilitiesTableReferences),
      Liability,
      PrefetchHooks Function({bool memberId, bool recurringsRefs})
    >;
typedef $$RecurringsTableCreateCompanionBuilder = RecurringsCompanion Function({
  Value<int> id,
  required int memberId,
  required String kind,
  required int amountPaise,
  required String every,
  required int day,
  Value<int?> instrumentId,
  Value<int?> liabilityId,
});
typedef $$RecurringsTableUpdateCompanionBuilder = RecurringsCompanion Function({
  Value<int> id,
  Value<int> memberId,
  Value<String> kind,
  Value<int> amountPaise,
  Value<String> every,
  Value<int> day,
  Value<int?> instrumentId,
  Value<int?> liabilityId,
});

final class $$RecurringsTableReferences
    extends BaseReferences<_$HisaabDb, $RecurringsTable, Recurring> {
  $$RecurringsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$HisaabDb db) =>
      db.members.createAlias('recurrings__member_id__members__id');

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager(
      $_db,
      $_db.members,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InstrumentsTable _instrumentIdTable(_$HisaabDb db) =>
      db.instruments.createAlias('recurrings__instrument_id__instruments__id');

  $$InstrumentsTableProcessedTableManager? get instrumentId {
    final $_column = $_itemColumn<int>('instrument_id');
    if ($_column == null) return null;
    final manager = $$InstrumentsTableTableManager(
      $_db,
      $_db.instruments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_instrumentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LiabilitiesTable _liabilityIdTable(_$HisaabDb db) =>
      db.liabilities.createAlias('recurrings__liability_id__liabilities__id');

  $$LiabilitiesTableProcessedTableManager? get liabilityId {
    final $_column = $_itemColumn<int>('liability_id');
    if ($_column == null) return null;
    final manager = $$LiabilitiesTableTableManager(
      $_db,
      $_db.liabilities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_liabilityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecurringsTableFilterComposer
    extends Composer<_$HisaabDb, $RecurringsTable> {
  $$RecurringsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableFilterComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableFilterComposer get instrumentId {
    final $$InstrumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableFilterComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableFilterComposer get liabilityId {
    final $$LiabilitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableFilterComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringsTableOrderingComposer
    extends Composer<_$HisaabDb, $RecurringsTable> {
  $$RecurringsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get every => $composableBuilder(
    column: $table.every,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableOrderingComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableOrderingComposer get instrumentId {
    final $$InstrumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableOrderingComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableOrderingComposer get liabilityId {
    final $$LiabilitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableOrderingComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringsTableAnnotationComposer
    extends Composer<_$HisaabDb, $RecurringsTable> {
  $$RecurringsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get every =>
      $composableBuilder(column: $table.every, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableAnnotationComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InstrumentsTableAnnotationComposer get instrumentId {
    final $$InstrumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.instrumentId,
      referencedTable: $db.instruments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InstrumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.instruments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableAnnotationComposer get liabilityId {
    final $$LiabilitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $RecurringsTable,
          Recurring,
          $$RecurringsTableFilterComposer,
          $$RecurringsTableOrderingComposer,
          $$RecurringsTableAnnotationComposer,
          $$RecurringsTableCreateCompanionBuilder,
          $$RecurringsTableUpdateCompanionBuilder,
          (Recurring, $$RecurringsTableReferences),
          Recurring,
          PrefetchHooks Function({
            bool memberId,
            bool instrumentId,
            bool liabilityId,
          })
        > {
  $$RecurringsTableTableManager(_$HisaabDb db, $RecurringsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> every = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int?> instrumentId = const Value.absent(),
                Value<int?> liabilityId = const Value.absent(),
              }) => RecurringsCompanion(
                id: id,
                memberId: memberId,
                kind: kind,
                amountPaise: amountPaise,
                every: every,
                day: day,
                instrumentId: instrumentId,
                liabilityId: liabilityId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memberId,
                required String kind,
                required int amountPaise,
                required String every,
                required int day,
                Value<int?> instrumentId = const Value.absent(),
                Value<int?> liabilityId = const Value.absent(),
              }) => RecurringsCompanion.insert(
                id: id,
                memberId: memberId,
                kind: kind,
                amountPaise: amountPaise,
                every: every,
                day: day,
                instrumentId: instrumentId,
                liabilityId: liabilityId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurringsTable, Recurring>(table),
                  $$RecurringsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({memberId = false, instrumentId = false, liabilityId = false}) {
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
                        if (memberId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.memberId,
                            referencedTable: $$RecurringsTableReferences
                                ._memberIdTable(db),
                            referencedColumn: $$RecurringsTableReferences
                                ._memberIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (instrumentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.instrumentId,
                            referencedTable: $$RecurringsTableReferences
                                ._instrumentIdTable(db),
                            referencedColumn: $$RecurringsTableReferences
                                ._instrumentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (liabilityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.liabilityId,
                            referencedTable: $$RecurringsTableReferences
                                ._liabilityIdTable(db),
                            referencedColumn: $$RecurringsTableReferences
                                ._liabilityIdTable(db)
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

typedef $$RecurringsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $RecurringsTable,
      Recurring,
      $$RecurringsTableFilterComposer,
      $$RecurringsTableOrderingComposer,
      $$RecurringsTableAnnotationComposer,
      $$RecurringsTableCreateCompanionBuilder,
      $$RecurringsTableUpdateCompanionBuilder,
      (Recurring, $$RecurringsTableReferences),
      Recurring,
      PrefetchHooks Function({
        bool memberId,
        bool instrumentId,
        bool liabilityId,
      })
    >;
typedef $$SnapshotsTableCreateCompanionBuilder = SnapshotsCompanion Function({
  required String month,
  required int memberId,
  required int assetsPaise,
  required int liabilitiesPaise,
  required String byClassJson,
  Value<int> rowid,
});
typedef $$SnapshotsTableUpdateCompanionBuilder = SnapshotsCompanion Function({
  Value<String> month,
  Value<int> memberId,
  Value<int> assetsPaise,
  Value<int> liabilitiesPaise,
  Value<String> byClassJson,
  Value<int> rowid,
});

final class $$SnapshotsTableReferences
    extends BaseReferences<_$HisaabDb, $SnapshotsTable, Snapshot> {
  $$SnapshotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$HisaabDb db) =>
      db.members.createAlias('snapshots__member_id__members__id');

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager(
      $_db,
      $_db.members,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SnapshotsTableFilterComposer
    extends Composer<_$HisaabDb, $SnapshotsTable> {
  $$SnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assetsPaise => $composableBuilder(
    column: $table.assetsPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get liabilitiesPaise => $composableBuilder(
    column: $table.liabilitiesPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get byClassJson => $composableBuilder(
    column: $table.byClassJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableFilterComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotsTableOrderingComposer
    extends Composer<_$HisaabDb, $SnapshotsTable> {
  $$SnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assetsPaise => $composableBuilder(
    column: $table.assetsPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get liabilitiesPaise => $composableBuilder(
    column: $table.liabilitiesPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get byClassJson => $composableBuilder(
    column: $table.byClassJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableOrderingComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotsTableAnnotationComposer
    extends Composer<_$HisaabDb, $SnapshotsTable> {
  $$SnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get assetsPaise => $composableBuilder(
    column: $table.assetsPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get liabilitiesPaise => $composableBuilder(
    column: $table.liabilitiesPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get byClassJson => $composableBuilder(
    column: $table.byClassJson,
    builder: (column) => column,
  );

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memberId,
      referencedTable: $db.members,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MembersTableAnnotationComposer(
            $db: $db,
            $table: $db.members,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SnapshotsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $SnapshotsTable,
          Snapshot,
          $$SnapshotsTableFilterComposer,
          $$SnapshotsTableOrderingComposer,
          $$SnapshotsTableAnnotationComposer,
          $$SnapshotsTableCreateCompanionBuilder,
          $$SnapshotsTableUpdateCompanionBuilder,
          (Snapshot, $$SnapshotsTableReferences),
          Snapshot,
          PrefetchHooks Function({bool memberId})
        > {
  $$SnapshotsTableTableManager(_$HisaabDb db, $SnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> month = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<int> assetsPaise = const Value.absent(),
                Value<int> liabilitiesPaise = const Value.absent(),
                Value<String> byClassJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SnapshotsCompanion(
                month: month,
                memberId: memberId,
                assetsPaise: assetsPaise,
                liabilitiesPaise: liabilitiesPaise,
                byClassJson: byClassJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String month,
                required int memberId,
                required int assetsPaise,
                required int liabilitiesPaise,
                required String byClassJson,
                Value<int> rowid = const Value.absent(),
              }) => SnapshotsCompanion.insert(
                month: month,
                memberId: memberId,
                assetsPaise: assetsPaise,
                liabilitiesPaise: liabilitiesPaise,
                byClassJson: byClassJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SnapshotsTable, Snapshot>(table),
                  $$SnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({memberId = false}) {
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
                    if (memberId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.memberId,
                        referencedTable: $$SnapshotsTableReferences
                            ._memberIdTable(db),
                        referencedColumn: $$SnapshotsTableReferences
                            ._memberIdTable(db)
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

typedef $$SnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $SnapshotsTable,
      Snapshot,
      $$SnapshotsTableFilterComposer,
      $$SnapshotsTableOrderingComposer,
      $$SnapshotsTableAnnotationComposer,
      $$SnapshotsTableCreateCompanionBuilder,
      $$SnapshotsTableUpdateCompanionBuilder,
      (Snapshot, $$SnapshotsTableReferences),
      Snapshot,
      PrefetchHooks Function({bool memberId})
    >;
typedef $$CasStatementsTableCreateCompanionBuilder =
    CasStatementsCompanion Function({
      Value<int> id,
      required DateTime importedOn,
      required String json,
    });
typedef $$CasStatementsTableUpdateCompanionBuilder =
    CasStatementsCompanion Function({
      Value<int> id,
      Value<DateTime> importedOn,
      Value<String> json,
    });

class $$CasStatementsTableFilterComposer
    extends Composer<_$HisaabDb, $CasStatementsTable> {
  $$CasStatementsTableFilterComposer({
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

  ColumnFilters<DateTime> get importedOn => $composableBuilder(
    column: $table.importedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CasStatementsTableOrderingComposer
    extends Composer<_$HisaabDb, $CasStatementsTable> {
  $$CasStatementsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get importedOn => $composableBuilder(
    column: $table.importedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CasStatementsTableAnnotationComposer
    extends Composer<_$HisaabDb, $CasStatementsTable> {
  $$CasStatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get importedOn => $composableBuilder(
    column: $table.importedOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$CasStatementsTableTableManager
    extends
        RootTableManager<
          _$HisaabDb,
          $CasStatementsTable,
          CasRow,
          $$CasStatementsTableFilterComposer,
          $$CasStatementsTableOrderingComposer,
          $$CasStatementsTableAnnotationComposer,
          $$CasStatementsTableCreateCompanionBuilder,
          $$CasStatementsTableUpdateCompanionBuilder,
          (CasRow, BaseReferences<_$HisaabDb, $CasStatementsTable, CasRow>),
          CasRow,
          PrefetchHooks Function()
        > {
  $$CasStatementsTableTableManager(_$HisaabDb db, $CasStatementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CasStatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CasStatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CasStatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> importedOn = const Value.absent(),
                Value<String> json = const Value.absent(),
              }) => CasStatementsCompanion(
                id: id,
                importedOn: importedOn,
                json: json,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime importedOn,
                required String json,
              }) => CasStatementsCompanion.insert(
                id: id,
                importedOn: importedOn,
                json: json,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CasStatementsTable, CasRow>(table),
                  BaseReferences<_$HisaabDb, $CasStatementsTable, CasRow>(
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

typedef $$CasStatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$HisaabDb,
      $CasStatementsTable,
      CasRow,
      $$CasStatementsTableFilterComposer,
      $$CasStatementsTableOrderingComposer,
      $$CasStatementsTableAnnotationComposer,
      $$CasStatementsTableCreateCompanionBuilder,
      $$CasStatementsTableUpdateCompanionBuilder,
      (CasRow, BaseReferences<_$HisaabDb, $CasStatementsTable, CasRow>),
      CasRow,
      PrefetchHooks Function()
    >;

class $HisaabDbManager {
  final _$HisaabDb _db;
  $HisaabDbManager(this._db);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$InstrumentsTableTableManager get instruments =>
      $$InstrumentsTableTableManager(_db, _db.instruments);
  $$HoldingsTableTableManager get holdings =>
      $$HoldingsTableTableManager(_db, _db.holdings);
  $$PricesTableTableManager get prices =>
      $$PricesTableTableManager(_db, _db.prices);
  $$LiabilitiesTableTableManager get liabilities =>
      $$LiabilitiesTableTableManager(_db, _db.liabilities);
  $$RecurringsTableTableManager get recurrings =>
      $$RecurringsTableTableManager(_db, _db.recurrings);
  $$SnapshotsTableTableManager get snapshots =>
      $$SnapshotsTableTableManager(_db, _db.snapshots);
  $$CasStatementsTableTableManager get casStatements =>
      $$CasStatementsTableTableManager(_db, _db.casStatements);
}
