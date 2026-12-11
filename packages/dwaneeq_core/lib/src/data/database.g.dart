// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ProfilesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProfilesTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ProfilesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> baseCurrency =
      GeneratedColumn<String>(
        'base_currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($ProfilesTable.$converterbaseCurrency);
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> reminderTime = GeneratedColumn<String>(
    'reminder_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<bool> headsUpOn = GeneratedColumn<bool>(
    'heads_up_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("heads_up_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    baseCurrency,
    language,
    reminderTime,
    headsUpOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $ProfilesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ProfilesTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $ProfilesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      baseCurrency: $ProfilesTable.$converterbaseCurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_currency'],
        )!,
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      reminderTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_time'],
      ),
      headsUpOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}heads_up_on'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Currency, String> $converterbaseCurrency =
      const CurrencyText();
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final Currency baseCurrency;
  final String language;

  /// Local time as `hh:mm`, or null when the evening reminder is off.
  final String? reminderTime;
  final bool headsUpOn;
  const ProfileRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.baseCurrency,
    required this.language,
    this.reminderTime,
    required this.headsUpOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $ProfilesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $ProfilesTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ProfilesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    {
      map['base_currency'] = Variable<String>(
        $ProfilesTable.$converterbaseCurrency.toSql(baseCurrency),
      );
    }
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || reminderTime != null) {
      map['reminder_time'] = Variable<String>(reminderTime);
    }
    map['heads_up_on'] = Variable<bool>(headsUpOn);
    return map;
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      baseCurrency: serializer.fromJson<Currency>(json['baseCurrency']),
      language: serializer.fromJson<String>(json['language']),
      reminderTime: serializer.fromJson<String?>(json['reminderTime']),
      headsUpOn: serializer.fromJson<bool>(json['headsUpOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'baseCurrency': serializer.toJson<Currency>(baseCurrency),
      'language': serializer.toJson<String>(language),
      'reminderTime': serializer.toJson<String?>(reminderTime),
      'headsUpOn': serializer.toJson<bool>(headsUpOn),
    };
  }

  ProfileRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    Currency? baseCurrency,
    String? language,
    Value<String?> reminderTime = const Value.absent(),
    bool? headsUpOn,
  }) => ProfileRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    baseCurrency: baseCurrency ?? this.baseCurrency,
    language: language ?? this.language,
    reminderTime: reminderTime.present ? reminderTime.value : this.reminderTime,
    headsUpOn: headsUpOn ?? this.headsUpOn,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      language: data.language.present ? data.language.value : this.language,
      reminderTime: data.reminderTime.present
          ? data.reminderTime.value
          : this.reminderTime,
      headsUpOn: data.headsUpOn.present ? data.headsUpOn.value : this.headsUpOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('language: $language, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('headsUpOn: $headsUpOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    baseCurrency,
    language,
    reminderTime,
    headsUpOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.baseCurrency == this.baseCurrency &&
          other.language == this.language &&
          other.reminderTime == this.reminderTime &&
          other.headsUpOn == this.headsUpOn);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<Currency> baseCurrency;
  final Value<String> language;
  final Value<String?> reminderTime;
  final Value<bool> headsUpOn;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.language = const Value.absent(),
    this.reminderTime = const Value.absent(),
    this.headsUpOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Currency baseCurrency,
    required String language,
    this.reminderTime = const Value.absent(),
    this.headsUpOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       baseCurrency = Value(baseCurrency),
       language = Value(language);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? baseCurrency,
    Expression<String>? language,
    Expression<String>? reminderTime,
    Expression<bool>? headsUpOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (language != null) 'language': language,
      if (reminderTime != null) 'reminder_time': reminderTime,
      if (headsUpOn != null) 'heads_up_on': headsUpOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<Currency>? baseCurrency,
    Value<String>? language,
    Value<String?>? reminderTime,
    Value<bool>? headsUpOn,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      language: language ?? this.language,
      reminderTime: reminderTime ?? this.reminderTime,
      headsUpOn: headsUpOn ?? this.headsUpOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ProfilesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ProfilesTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ProfilesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(
        $ProfilesTable.$converterbaseCurrency.toSql(baseCurrency.value),
      );
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (reminderTime.present) {
      map['reminder_time'] = Variable<String>(reminderTime.value);
    }
    if (headsUpOn.present) {
      map['heads_up_on'] = Variable<bool>(headsUpOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('language: $language, ')
          ..write('reminderTime: $reminderTime, ')
          ..write('headsUpOn: $headsUpOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WalletsTable extends Wallets with TableInfo<$WalletsTable, WalletRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WalletsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WalletsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WalletsTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WalletsTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<WalletType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<WalletType>($WalletsTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($WalletsTable.$convertercurrency);
  @override
  late final GeneratedColumn<int> openingMinor = GeneratedColumn<int>(
    'opening_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate, String>
  openingDate = GeneratedColumn<String>(
    'opening_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<CalendarDate>($WalletsTable.$converteropeningDate);
  @override
  late final GeneratedColumnWithTypeConverter<Rate?, String> openingRate =
      GeneratedColumn<String>(
        'opening_rate',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Rate?>($WalletsTable.$converteropeningRaten);
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> archivedAt =
      GeneratedColumn<String>(
        'archived_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WalletsTable.$converterarchivedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    type,
    currency,
    openingMinor,
    openingDate,
    openingRate,
    isDefault,
    sortOrder,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallets';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $WalletsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $WalletsTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $WalletsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $WalletsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      currency: $WalletsTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      openingMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_minor'],
      )!,
      openingDate: $WalletsTable.$converteropeningDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}opening_date'],
        )!,
      ),
      openingRate: $WalletsTable.$converteropeningRaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}opening_rate'],
        ),
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archivedAt: $WalletsTable.$converterarchivedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archived_at'],
        ),
      ),
    );
  }

  @override
  $WalletsTable createAlias(String alias) {
    return $WalletsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<WalletType, String> $convertertype = const EnumText(
    WalletType.values,
  );
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
  static TypeConverter<CalendarDate, String> $converteropeningDate =
      const DateText();
  static TypeConverter<Rate, String> $converteropeningRate = const RateText();
  static TypeConverter<Rate?, String?> $converteropeningRaten =
      NullAwareTypeConverter.wrap($converteropeningRate);
  static TypeConverter<DateTime, String> $converterarchivedAt =
      const TimeText();
  static TypeConverter<DateTime?, String?> $converterarchivedAtn =
      NullAwareTypeConverter.wrap($converterarchivedAt);
}

class WalletRow extends DataClass implements Insertable<WalletRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String name;
  final WalletType type;
  final Currency currency;
  final int openingMinor;
  final CalendarDate openingDate;
  final Rate? openingRate;
  final bool isDefault;
  final int sortOrder;
  final DateTime? archivedAt;
  const WalletRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.name,
    required this.type,
    required this.currency,
    required this.openingMinor,
    required this.openingDate,
    this.openingRate,
    required this.isDefault,
    required this.sortOrder,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $WalletsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $WalletsTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $WalletsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>($WalletsTable.$convertertype.toSql(type));
    }
    {
      map['currency'] = Variable<String>(
        $WalletsTable.$convertercurrency.toSql(currency),
      );
    }
    map['opening_minor'] = Variable<int>(openingMinor);
    {
      map['opening_date'] = Variable<String>(
        $WalletsTable.$converteropeningDate.toSql(openingDate),
      );
    }
    if (!nullToAbsent || openingRate != null) {
      map['opening_rate'] = Variable<String>(
        $WalletsTable.$converteropeningRaten.toSql(openingRate),
      );
    }
    map['is_default'] = Variable<bool>(isDefault);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(
        $WalletsTable.$converterarchivedAtn.toSql(archivedAt),
      );
    }
    return map;
  }

  factory WalletRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<WalletType>(json['type']),
      currency: serializer.fromJson<Currency>(json['currency']),
      openingMinor: serializer.fromJson<int>(json['openingMinor']),
      openingDate: serializer.fromJson<CalendarDate>(json['openingDate']),
      openingRate: serializer.fromJson<Rate?>(json['openingRate']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<WalletType>(type),
      'currency': serializer.toJson<Currency>(currency),
      'openingMinor': serializer.toJson<int>(openingMinor),
      'openingDate': serializer.toJson<CalendarDate>(openingDate),
      'openingRate': serializer.toJson<Rate?>(openingRate),
      'isDefault': serializer.toJson<bool>(isDefault),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  WalletRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    WalletType? type,
    Currency? currency,
    int? openingMinor,
    CalendarDate? openingDate,
    Value<Rate?> openingRate = const Value.absent(),
    bool? isDefault,
    int? sortOrder,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => WalletRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    openingMinor: openingMinor ?? this.openingMinor,
    openingDate: openingDate ?? this.openingDate,
    openingRate: openingRate.present ? openingRate.value : this.openingRate,
    isDefault: isDefault ?? this.isDefault,
    sortOrder: sortOrder ?? this.sortOrder,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  WalletRow copyWithCompanion(WalletsCompanion data) {
    return WalletRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      openingMinor: data.openingMinor.present
          ? data.openingMinor.value
          : this.openingMinor,
      openingDate: data.openingDate.present
          ? data.openingDate.value
          : this.openingDate,
      openingRate: data.openingRate.present
          ? data.openingRate.value
          : this.openingRate,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('openingMinor: $openingMinor, ')
          ..write('openingDate: $openingDate, ')
          ..write('openingRate: $openingRate, ')
          ..write('isDefault: $isDefault, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    type,
    currency,
    openingMinor,
    openingDate,
    openingRate,
    isDefault,
    sortOrder,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.openingMinor == this.openingMinor &&
          other.openingDate == this.openingDate &&
          other.openingRate == this.openingRate &&
          other.isDefault == this.isDefault &&
          other.sortOrder == this.sortOrder &&
          other.archivedAt == this.archivedAt);
}

class WalletsCompanion extends UpdateCompanion<WalletRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<WalletType> type;
  final Value<Currency> currency;
  final Value<int> openingMinor;
  final Value<CalendarDate> openingDate;
  final Value<Rate?> openingRate;
  final Value<bool> isDefault;
  final Value<int> sortOrder;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const WalletsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.openingMinor = const Value.absent(),
    this.openingDate = const Value.absent(),
    this.openingRate = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletsCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required WalletType type,
    required Currency currency,
    required int openingMinor,
    required CalendarDate openingDate,
    this.openingRate = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       type = Value(type),
       currency = Value(currency),
       openingMinor = Value(openingMinor),
       openingDate = Value(openingDate);
  static Insertable<WalletRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<int>? openingMinor,
    Expression<String>? openingDate,
    Expression<String>? openingRate,
    Expression<bool>? isDefault,
    Expression<int>? sortOrder,
    Expression<String>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (openingMinor != null) 'opening_minor': openingMinor,
      if (openingDate != null) 'opening_date': openingDate,
      if (openingRate != null) 'opening_rate': openingRate,
      if (isDefault != null) 'is_default': isDefault,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<WalletType>? type,
    Value<Currency>? currency,
    Value<int>? openingMinor,
    Value<CalendarDate>? openingDate,
    Value<Rate?>? openingRate,
    Value<bool>? isDefault,
    Value<int>? sortOrder,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return WalletsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      openingMinor: openingMinor ?? this.openingMinor,
      openingDate: openingDate ?? this.openingDate,
      openingRate: openingRate ?? this.openingRate,
      isDefault: isDefault ?? this.isDefault,
      sortOrder: sortOrder ?? this.sortOrder,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $WalletsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $WalletsTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $WalletsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $WalletsTable.$convertertype.toSql(type.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $WalletsTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (openingMinor.present) {
      map['opening_minor'] = Variable<int>(openingMinor.value);
    }
    if (openingDate.present) {
      map['opening_date'] = Variable<String>(
        $WalletsTable.$converteropeningDate.toSql(openingDate.value),
      );
    }
    if (openingRate.present) {
      map['opening_rate'] = Variable<String>(
        $WalletsTable.$converteropeningRaten.toSql(openingRate.value),
      );
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(
        $WalletsTable.$converterarchivedAtn.toSql(archivedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('openingMinor: $openingMinor, ')
          ..write('openingDate: $openingDate, ')
          ..write('openingRate: $openingRate, ')
          ..write('isDefault: $isDefault, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CategoriesTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CategoriesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CategoryType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CategoryType>($CategoriesTable.$convertertype);
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> mergedIntoId = GeneratedColumn<String>(
    'merged_into_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> archivedAt =
      GeneratedColumn<String>(
        'archived_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CategoriesTable.$converterarchivedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    type,
    parentId,
    mergedIntoId,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $CategoriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $CategoriesTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $CategoriesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $CategoriesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      mergedIntoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merged_into_id'],
      ),
      archivedAt: $CategoriesTable.$converterarchivedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archived_at'],
        ),
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<CategoryType, String> $convertertype = const EnumText(
    CategoryType.values,
  );
  static TypeConverter<DateTime, String> $converterarchivedAt =
      const TimeText();
  static TypeConverter<DateTime?, String?> $converterarchivedAtn =
      NullAwareTypeConverter.wrap($converterarchivedAt);
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String name;
  final CategoryType type;
  final String? parentId;
  final String? mergedIntoId;
  final DateTime? archivedAt;
  const CategoryRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.name,
    required this.type,
    this.parentId,
    this.mergedIntoId,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $CategoriesTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $CategoriesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>(
        $CategoriesTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    if (!nullToAbsent || mergedIntoId != null) {
      map['merged_into_id'] = Variable<String>(mergedIntoId);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(
        $CategoriesTable.$converterarchivedAtn.toSql(archivedAt),
      );
    }
    return map;
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<CategoryType>(json['type']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      mergedIntoId: serializer.fromJson<String?>(json['mergedIntoId']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<CategoryType>(type),
      'parentId': serializer.toJson<String?>(parentId),
      'mergedIntoId': serializer.toJson<String?>(mergedIntoId),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    CategoryType? type,
    Value<String?> parentId = const Value.absent(),
    Value<String?> mergedIntoId = const Value.absent(),
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    type: type ?? this.type,
    parentId: parentId.present ? parentId.value : this.parentId,
    mergedIntoId: mergedIntoId.present ? mergedIntoId.value : this.mergedIntoId,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      mergedIntoId: data.mergedIntoId.present
          ? data.mergedIntoId.value
          : this.mergedIntoId,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('parentId: $parentId, ')
          ..write('mergedIntoId: $mergedIntoId, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    type,
    parentId,
    mergedIntoId,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.type == this.type &&
          other.parentId == this.parentId &&
          other.mergedIntoId == this.mergedIntoId &&
          other.archivedAt == this.archivedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<CategoryType> type;
  final Value<String?> parentId;
  final Value<String?> mergedIntoId;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.parentId = const Value.absent(),
    this.mergedIntoId = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required CategoryType type,
    this.parentId = const Value.absent(),
    this.mergedIntoId = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       type = Value(type);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? parentId,
    Expression<String>? mergedIntoId,
    Expression<String>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (parentId != null) 'parent_id': parentId,
      if (mergedIntoId != null) 'merged_into_id': mergedIntoId,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<CategoryType>? type,
    Value<String?>? parentId,
    Value<String?>? mergedIntoId,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      type: type ?? this.type,
      parentId: parentId ?? this.parentId,
      mergedIntoId: mergedIntoId ?? this.mergedIntoId,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $CategoriesTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $CategoriesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $CategoriesTable.$convertertype.toSql(type.value),
      );
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (mergedIntoId.present) {
      map['merged_into_id'] = Variable<String>(mergedIntoId.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(
        $CategoriesTable.$converterarchivedAtn.toSql(archivedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('parentId: $parentId, ')
          ..write('mergedIntoId: $mergedIntoId, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeopleTable extends People with TableInfo<$PeopleTable, PersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PeopleTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PeopleTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PeopleTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> aliases =
      GeneratedColumn<String>(
        'aliases',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($PeopleTable.$converteraliases);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> archivedAt =
      GeneratedColumn<String>(
        'archived_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PeopleTable.$converterarchivedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    aliases,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $PeopleTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PeopleTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $PeopleTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      aliases: $PeopleTable.$converteraliases.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aliases'],
        )!,
      ),
      archivedAt: $PeopleTable.$converterarchivedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archived_at'],
        ),
      ),
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<List<String>, String> $converteraliases =
      const NamesText();
  static TypeConverter<DateTime, String> $converterarchivedAt =
      const TimeText();
  static TypeConverter<DateTime?, String?> $converterarchivedAtn =
      NullAwareTypeConverter.wrap($converterarchivedAt);
}

class PersonRow extends DataClass implements Insertable<PersonRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String name;
  final List<String> aliases;
  final DateTime? archivedAt;
  const PersonRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.name,
    required this.aliases,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $PeopleTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $PeopleTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $PeopleTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['aliases'] = Variable<String>(
        $PeopleTable.$converteraliases.toSql(aliases),
      );
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(
        $PeopleTable.$converterarchivedAtn.toSql(archivedAt),
      );
    }
    return map;
  }

  factory PersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      aliases: serializer.fromJson<List<String>>(json['aliases']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'aliases': serializer.toJson<List<String>>(aliases),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
    };
  }

  PersonRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    List<String>? aliases,
    Value<DateTime?> archivedAt = const Value.absent(),
  }) => PersonRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    aliases: aliases ?? this.aliases,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  PersonRow copyWithCompanion(PeopleCompanion data) {
    return PersonRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    aliases,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.aliases == this.aliases &&
          other.archivedAt == this.archivedAt);
}

class PeopleCompanion extends UpdateCompanion<PersonRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<List<String>> aliases;
  final Value<DateTime?> archivedAt;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.aliases = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required List<String> aliases,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       aliases = Value(aliases);
  static Insertable<PersonRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? name,
    Expression<String>? aliases,
    Expression<String>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (aliases != null) 'aliases': aliases,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<List<String>>? aliases,
    Value<DateTime?>? archivedAt,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      aliases: aliases ?? this.aliases,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $PeopleTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $PeopleTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $PeopleTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(
        $PeopleTable.$converteraliases.toSql(aliases.value),
      );
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(
        $PeopleTable.$converterarchivedAtn.toSql(archivedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EntriesTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EntriesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($EntriesTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> occurredOn =
      GeneratedColumn<String>(
        'occurred_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CalendarDate>($EntriesTable.$converteroccurredOn);
  @override
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($EntriesTable.$convertercurrency);
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    check: () => const CustomExpression('amount_minor > 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> toWalletId = GeneratedColumn<String>(
    'to_wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Currency?, String> toCurrency =
      GeneratedColumn<String>(
        'to_currency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Currency?>($EntriesTable.$convertertoCurrencyn);
  @override
  late final GeneratedColumn<int> toAmountMinor = GeneratedColumn<int>(
    'to_amount_minor',
    aliasedName,
    true,
    check: () => const CustomExpression('to_amount_minor > 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Rate?, String> rate =
      GeneratedColumn<String>(
        'rate',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Rate?>($EntriesTable.$converterraten);
  @override
  late final GeneratedColumnWithTypeConverter<RateSource?, String> rateSource =
      GeneratedColumn<String>(
        'rate_source',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<RateSource?>($EntriesTable.$converterrateSourcen);
  @override
  late final GeneratedColumn<int> baseMinor = GeneratedColumn<int>(
    'base_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Currency?, String> baseCurrency =
      GeneratedColumn<String>(
        'base_currency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Currency?>($EntriesTable.$converterbaseCurrencyn);
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> refundOfId = GeneratedColumn<String>(
    'refund_of_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> scheduleEventId = GeneratedColumn<String>(
    'schedule_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntrySource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntrySource>($EntriesTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    kind,
    occurredOn,
    walletId,
    currency,
    amountMinor,
    toWalletId,
    toCurrency,
    toAmountMinor,
    categoryId,
    personId,
    rate,
    rateSource,
    baseMinor,
    baseCurrency,
    note,
    rawText,
    groupId,
    refundOfId,
    scheduleEventId,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $EntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EntriesTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $EntriesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      kind: $EntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      occurredOn: $EntriesTable.$converteroccurredOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}occurred_on'],
        )!,
      ),
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      ),
      currency: $EntriesTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      toWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_wallet_id'],
      ),
      toCurrency: $EntriesTable.$convertertoCurrencyn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}to_currency'],
        ),
      ),
      toAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_amount_minor'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      rate: $EntriesTable.$converterraten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rate'],
        ),
      ),
      rateSource: $EntriesTable.$converterrateSourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rate_source'],
        ),
      ),
      baseMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_minor'],
      ),
      baseCurrency: $EntriesTable.$converterbaseCurrencyn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_currency'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      refundOfId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refund_of_id'],
      ),
      scheduleEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_event_id'],
      ),
      source: $EntriesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<EntryKind, String> $converterkind = const EnumText(
    EntryKind.values,
  );
  static TypeConverter<CalendarDate, String> $converteroccurredOn =
      const DateText();
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
  static TypeConverter<Currency, String> $convertertoCurrency =
      const CurrencyText();
  static TypeConverter<Currency?, String?> $convertertoCurrencyn =
      NullAwareTypeConverter.wrap($convertertoCurrency);
  static TypeConverter<Rate, String> $converterrate = const RateText();
  static TypeConverter<Rate?, String?> $converterraten =
      NullAwareTypeConverter.wrap($converterrate);
  static TypeConverter<RateSource, String> $converterrateSource =
      const EnumText(RateSource.values);
  static TypeConverter<RateSource?, String?> $converterrateSourcen =
      NullAwareTypeConverter.wrap($converterrateSource);
  static TypeConverter<Currency, String> $converterbaseCurrency =
      const CurrencyText();
  static TypeConverter<Currency?, String?> $converterbaseCurrencyn =
      NullAwareTypeConverter.wrap($converterbaseCurrency);
  static TypeConverter<EntrySource, String> $convertersource = const EnumText(
    EntrySource.values,
  );
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final EntryKind kind;
  final CalendarDate occurredOn;
  final String? walletId;
  final Currency currency;
  final int amountMinor;
  final String? toWalletId;
  final Currency? toCurrency;
  final int? toAmountMinor;
  final String? categoryId;
  final String? personId;
  final Rate? rate;
  final RateSource? rateSource;
  final int? baseMinor;
  final Currency? baseCurrency;
  final String note;
  final String? rawText;
  final String? groupId;
  final String? refundOfId;
  final String? scheduleEventId;
  final EntrySource source;
  const EntryRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.kind,
    required this.occurredOn,
    this.walletId,
    required this.currency,
    required this.amountMinor,
    this.toWalletId,
    this.toCurrency,
    this.toAmountMinor,
    this.categoryId,
    this.personId,
    this.rate,
    this.rateSource,
    this.baseMinor,
    this.baseCurrency,
    required this.note,
    this.rawText,
    this.groupId,
    this.refundOfId,
    this.scheduleEventId,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $EntriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $EntriesTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $EntriesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    {
      map['kind'] = Variable<String>($EntriesTable.$converterkind.toSql(kind));
    }
    {
      map['occurred_on'] = Variable<String>(
        $EntriesTable.$converteroccurredOn.toSql(occurredOn),
      );
    }
    if (!nullToAbsent || walletId != null) {
      map['wallet_id'] = Variable<String>(walletId);
    }
    {
      map['currency'] = Variable<String>(
        $EntriesTable.$convertercurrency.toSql(currency),
      );
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    if (!nullToAbsent || toWalletId != null) {
      map['to_wallet_id'] = Variable<String>(toWalletId);
    }
    if (!nullToAbsent || toCurrency != null) {
      map['to_currency'] = Variable<String>(
        $EntriesTable.$convertertoCurrencyn.toSql(toCurrency),
      );
    }
    if (!nullToAbsent || toAmountMinor != null) {
      map['to_amount_minor'] = Variable<int>(toAmountMinor);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    if (!nullToAbsent || rate != null) {
      map['rate'] = Variable<String>($EntriesTable.$converterraten.toSql(rate));
    }
    if (!nullToAbsent || rateSource != null) {
      map['rate_source'] = Variable<String>(
        $EntriesTable.$converterrateSourcen.toSql(rateSource),
      );
    }
    if (!nullToAbsent || baseMinor != null) {
      map['base_minor'] = Variable<int>(baseMinor);
    }
    if (!nullToAbsent || baseCurrency != null) {
      map['base_currency'] = Variable<String>(
        $EntriesTable.$converterbaseCurrencyn.toSql(baseCurrency),
      );
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    if (!nullToAbsent || refundOfId != null) {
      map['refund_of_id'] = Variable<String>(refundOfId);
    }
    if (!nullToAbsent || scheduleEventId != null) {
      map['schedule_event_id'] = Variable<String>(scheduleEventId);
    }
    {
      map['source'] = Variable<String>(
        $EntriesTable.$convertersource.toSql(source),
      );
    }
    return map;
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      kind: serializer.fromJson<EntryKind>(json['kind']),
      occurredOn: serializer.fromJson<CalendarDate>(json['occurredOn']),
      walletId: serializer.fromJson<String?>(json['walletId']),
      currency: serializer.fromJson<Currency>(json['currency']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      toWalletId: serializer.fromJson<String?>(json['toWalletId']),
      toCurrency: serializer.fromJson<Currency?>(json['toCurrency']),
      toAmountMinor: serializer.fromJson<int?>(json['toAmountMinor']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      personId: serializer.fromJson<String?>(json['personId']),
      rate: serializer.fromJson<Rate?>(json['rate']),
      rateSource: serializer.fromJson<RateSource?>(json['rateSource']),
      baseMinor: serializer.fromJson<int?>(json['baseMinor']),
      baseCurrency: serializer.fromJson<Currency?>(json['baseCurrency']),
      note: serializer.fromJson<String>(json['note']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      refundOfId: serializer.fromJson<String?>(json['refundOfId']),
      scheduleEventId: serializer.fromJson<String?>(json['scheduleEventId']),
      source: serializer.fromJson<EntrySource>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'kind': serializer.toJson<EntryKind>(kind),
      'occurredOn': serializer.toJson<CalendarDate>(occurredOn),
      'walletId': serializer.toJson<String?>(walletId),
      'currency': serializer.toJson<Currency>(currency),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'toWalletId': serializer.toJson<String?>(toWalletId),
      'toCurrency': serializer.toJson<Currency?>(toCurrency),
      'toAmountMinor': serializer.toJson<int?>(toAmountMinor),
      'categoryId': serializer.toJson<String?>(categoryId),
      'personId': serializer.toJson<String?>(personId),
      'rate': serializer.toJson<Rate?>(rate),
      'rateSource': serializer.toJson<RateSource?>(rateSource),
      'baseMinor': serializer.toJson<int?>(baseMinor),
      'baseCurrency': serializer.toJson<Currency?>(baseCurrency),
      'note': serializer.toJson<String>(note),
      'rawText': serializer.toJson<String?>(rawText),
      'groupId': serializer.toJson<String?>(groupId),
      'refundOfId': serializer.toJson<String?>(refundOfId),
      'scheduleEventId': serializer.toJson<String?>(scheduleEventId),
      'source': serializer.toJson<EntrySource>(source),
    };
  }

  EntryRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    EntryKind? kind,
    CalendarDate? occurredOn,
    Value<String?> walletId = const Value.absent(),
    Currency? currency,
    int? amountMinor,
    Value<String?> toWalletId = const Value.absent(),
    Value<Currency?> toCurrency = const Value.absent(),
    Value<int?> toAmountMinor = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    Value<Rate?> rate = const Value.absent(),
    Value<RateSource?> rateSource = const Value.absent(),
    Value<int?> baseMinor = const Value.absent(),
    Value<Currency?> baseCurrency = const Value.absent(),
    String? note,
    Value<String?> rawText = const Value.absent(),
    Value<String?> groupId = const Value.absent(),
    Value<String?> refundOfId = const Value.absent(),
    Value<String?> scheduleEventId = const Value.absent(),
    EntrySource? source,
  }) => EntryRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    kind: kind ?? this.kind,
    occurredOn: occurredOn ?? this.occurredOn,
    walletId: walletId.present ? walletId.value : this.walletId,
    currency: currency ?? this.currency,
    amountMinor: amountMinor ?? this.amountMinor,
    toWalletId: toWalletId.present ? toWalletId.value : this.toWalletId,
    toCurrency: toCurrency.present ? toCurrency.value : this.toCurrency,
    toAmountMinor: toAmountMinor.present
        ? toAmountMinor.value
        : this.toAmountMinor,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    personId: personId.present ? personId.value : this.personId,
    rate: rate.present ? rate.value : this.rate,
    rateSource: rateSource.present ? rateSource.value : this.rateSource,
    baseMinor: baseMinor.present ? baseMinor.value : this.baseMinor,
    baseCurrency: baseCurrency.present ? baseCurrency.value : this.baseCurrency,
    note: note ?? this.note,
    rawText: rawText.present ? rawText.value : this.rawText,
    groupId: groupId.present ? groupId.value : this.groupId,
    refundOfId: refundOfId.present ? refundOfId.value : this.refundOfId,
    scheduleEventId: scheduleEventId.present
        ? scheduleEventId.value
        : this.scheduleEventId,
    source: source ?? this.source,
  );
  EntryRow copyWithCompanion(EntriesCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      currency: data.currency.present ? data.currency.value : this.currency,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      toWalletId: data.toWalletId.present
          ? data.toWalletId.value
          : this.toWalletId,
      toCurrency: data.toCurrency.present
          ? data.toCurrency.value
          : this.toCurrency,
      toAmountMinor: data.toAmountMinor.present
          ? data.toAmountMinor.value
          : this.toAmountMinor,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      personId: data.personId.present ? data.personId.value : this.personId,
      rate: data.rate.present ? data.rate.value : this.rate,
      rateSource: data.rateSource.present
          ? data.rateSource.value
          : this.rateSource,
      baseMinor: data.baseMinor.present ? data.baseMinor.value : this.baseMinor,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      note: data.note.present ? data.note.value : this.note,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      refundOfId: data.refundOfId.present
          ? data.refundOfId.value
          : this.refundOfId,
      scheduleEventId: data.scheduleEventId.present
          ? data.scheduleEventId.value
          : this.scheduleEventId,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('walletId: $walletId, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('toWalletId: $toWalletId, ')
          ..write('toCurrency: $toCurrency, ')
          ..write('toAmountMinor: $toAmountMinor, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('rate: $rate, ')
          ..write('rateSource: $rateSource, ')
          ..write('baseMinor: $baseMinor, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('note: $note, ')
          ..write('rawText: $rawText, ')
          ..write('groupId: $groupId, ')
          ..write('refundOfId: $refundOfId, ')
          ..write('scheduleEventId: $scheduleEventId, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    kind,
    occurredOn,
    walletId,
    currency,
    amountMinor,
    toWalletId,
    toCurrency,
    toAmountMinor,
    categoryId,
    personId,
    rate,
    rateSource,
    baseMinor,
    baseCurrency,
    note,
    rawText,
    groupId,
    refundOfId,
    scheduleEventId,
    source,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.kind == this.kind &&
          other.occurredOn == this.occurredOn &&
          other.walletId == this.walletId &&
          other.currency == this.currency &&
          other.amountMinor == this.amountMinor &&
          other.toWalletId == this.toWalletId &&
          other.toCurrency == this.toCurrency &&
          other.toAmountMinor == this.toAmountMinor &&
          other.categoryId == this.categoryId &&
          other.personId == this.personId &&
          other.rate == this.rate &&
          other.rateSource == this.rateSource &&
          other.baseMinor == this.baseMinor &&
          other.baseCurrency == this.baseCurrency &&
          other.note == this.note &&
          other.rawText == this.rawText &&
          other.groupId == this.groupId &&
          other.refundOfId == this.refundOfId &&
          other.scheduleEventId == this.scheduleEventId &&
          other.source == this.source);
}

class EntriesCompanion extends UpdateCompanion<EntryRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<EntryKind> kind;
  final Value<CalendarDate> occurredOn;
  final Value<String?> walletId;
  final Value<Currency> currency;
  final Value<int> amountMinor;
  final Value<String?> toWalletId;
  final Value<Currency?> toCurrency;
  final Value<int?> toAmountMinor;
  final Value<String?> categoryId;
  final Value<String?> personId;
  final Value<Rate?> rate;
  final Value<RateSource?> rateSource;
  final Value<int?> baseMinor;
  final Value<Currency?> baseCurrency;
  final Value<String> note;
  final Value<String?> rawText;
  final Value<String?> groupId;
  final Value<String?> refundOfId;
  final Value<String?> scheduleEventId;
  final Value<EntrySource> source;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.walletId = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.toWalletId = const Value.absent(),
    this.toCurrency = const Value.absent(),
    this.toAmountMinor = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    this.rate = const Value.absent(),
    this.rateSource = const Value.absent(),
    this.baseMinor = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.note = const Value.absent(),
    this.rawText = const Value.absent(),
    this.groupId = const Value.absent(),
    this.refundOfId = const Value.absent(),
    this.scheduleEventId = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required EntryKind kind,
    required CalendarDate occurredOn,
    this.walletId = const Value.absent(),
    required Currency currency,
    required int amountMinor,
    this.toWalletId = const Value.absent(),
    this.toCurrency = const Value.absent(),
    this.toAmountMinor = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    this.rate = const Value.absent(),
    this.rateSource = const Value.absent(),
    this.baseMinor = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.note = const Value.absent(),
    this.rawText = const Value.absent(),
    this.groupId = const Value.absent(),
    this.refundOfId = const Value.absent(),
    this.scheduleEventId = const Value.absent(),
    required EntrySource source,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       kind = Value(kind),
       occurredOn = Value(occurredOn),
       currency = Value(currency),
       amountMinor = Value(amountMinor),
       source = Value(source);
  static Insertable<EntryRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? kind,
    Expression<String>? occurredOn,
    Expression<String>? walletId,
    Expression<String>? currency,
    Expression<int>? amountMinor,
    Expression<String>? toWalletId,
    Expression<String>? toCurrency,
    Expression<int>? toAmountMinor,
    Expression<String>? categoryId,
    Expression<String>? personId,
    Expression<String>? rate,
    Expression<String>? rateSource,
    Expression<int>? baseMinor,
    Expression<String>? baseCurrency,
    Expression<String>? note,
    Expression<String>? rawText,
    Expression<String>? groupId,
    Expression<String>? refundOfId,
    Expression<String>? scheduleEventId,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (kind != null) 'kind': kind,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (walletId != null) 'wallet_id': walletId,
      if (currency != null) 'currency': currency,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (toWalletId != null) 'to_wallet_id': toWalletId,
      if (toCurrency != null) 'to_currency': toCurrency,
      if (toAmountMinor != null) 'to_amount_minor': toAmountMinor,
      if (categoryId != null) 'category_id': categoryId,
      if (personId != null) 'person_id': personId,
      if (rate != null) 'rate': rate,
      if (rateSource != null) 'rate_source': rateSource,
      if (baseMinor != null) 'base_minor': baseMinor,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (note != null) 'note': note,
      if (rawText != null) 'raw_text': rawText,
      if (groupId != null) 'group_id': groupId,
      if (refundOfId != null) 'refund_of_id': refundOfId,
      if (scheduleEventId != null) 'schedule_event_id': scheduleEventId,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<EntryKind>? kind,
    Value<CalendarDate>? occurredOn,
    Value<String?>? walletId,
    Value<Currency>? currency,
    Value<int>? amountMinor,
    Value<String?>? toWalletId,
    Value<Currency?>? toCurrency,
    Value<int?>? toAmountMinor,
    Value<String?>? categoryId,
    Value<String?>? personId,
    Value<Rate?>? rate,
    Value<RateSource?>? rateSource,
    Value<int?>? baseMinor,
    Value<Currency?>? baseCurrency,
    Value<String>? note,
    Value<String?>? rawText,
    Value<String?>? groupId,
    Value<String?>? refundOfId,
    Value<String?>? scheduleEventId,
    Value<EntrySource>? source,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      kind: kind ?? this.kind,
      occurredOn: occurredOn ?? this.occurredOn,
      walletId: walletId ?? this.walletId,
      currency: currency ?? this.currency,
      amountMinor: amountMinor ?? this.amountMinor,
      toWalletId: toWalletId ?? this.toWalletId,
      toCurrency: toCurrency ?? this.toCurrency,
      toAmountMinor: toAmountMinor ?? this.toAmountMinor,
      categoryId: categoryId ?? this.categoryId,
      personId: personId ?? this.personId,
      rate: rate ?? this.rate,
      rateSource: rateSource ?? this.rateSource,
      baseMinor: baseMinor ?? this.baseMinor,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      note: note ?? this.note,
      rawText: rawText ?? this.rawText,
      groupId: groupId ?? this.groupId,
      refundOfId: refundOfId ?? this.refundOfId,
      scheduleEventId: scheduleEventId ?? this.scheduleEventId,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $EntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $EntriesTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $EntriesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $EntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(
        $EntriesTable.$converteroccurredOn.toSql(occurredOn.value),
      );
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $EntriesTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (toWalletId.present) {
      map['to_wallet_id'] = Variable<String>(toWalletId.value);
    }
    if (toCurrency.present) {
      map['to_currency'] = Variable<String>(
        $EntriesTable.$convertertoCurrencyn.toSql(toCurrency.value),
      );
    }
    if (toAmountMinor.present) {
      map['to_amount_minor'] = Variable<int>(toAmountMinor.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (rate.present) {
      map['rate'] = Variable<String>(
        $EntriesTable.$converterraten.toSql(rate.value),
      );
    }
    if (rateSource.present) {
      map['rate_source'] = Variable<String>(
        $EntriesTable.$converterrateSourcen.toSql(rateSource.value),
      );
    }
    if (baseMinor.present) {
      map['base_minor'] = Variable<int>(baseMinor.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(
        $EntriesTable.$converterbaseCurrencyn.toSql(baseCurrency.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (refundOfId.present) {
      map['refund_of_id'] = Variable<String>(refundOfId.value);
    }
    if (scheduleEventId.present) {
      map['schedule_event_id'] = Variable<String>(scheduleEventId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $EntriesTable.$convertersource.toSql(source.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('walletId: $walletId, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('toWalletId: $toWalletId, ')
          ..write('toCurrency: $toCurrency, ')
          ..write('toAmountMinor: $toAmountMinor, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('rate: $rate, ')
          ..write('rateSource: $rateSource, ')
          ..write('baseMinor: $baseMinor, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('note: $note, ')
          ..write('rawText: $rawText, ')
          ..write('groupId: $groupId, ')
          ..write('refundOfId: $refundOfId, ')
          ..write('scheduleEventId: $scheduleEventId, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShortcutsTable extends Shortcuts
    with TableInfo<$ShortcutsTable, ShortcutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShortcutsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ShortcutsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ShortcutsTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ShortcutsTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($ShortcutsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($ShortcutsTable.$convertercurrency);
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    label,
    kind,
    currency,
    amountMinor,
    walletId,
    categoryId,
    personId,
    isPinned,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shortcuts';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShortcutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShortcutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $ShortcutsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ShortcutsTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $ShortcutsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      kind: $ShortcutsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      currency: $ShortcutsTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      ),
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ShortcutsTable createAlias(String alias) {
    return $ShortcutsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<EntryKind, String> $converterkind = const EnumText(
    EntryKind.values,
  );
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
}

class ShortcutRow extends DataClass implements Insertable<ShortcutRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String label;
  final EntryKind kind;
  final Currency currency;
  final int? amountMinor;
  final String? walletId;
  final String? categoryId;
  final String? personId;
  final bool isPinned;
  final int sortOrder;
  const ShortcutRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.label,
    required this.kind,
    required this.currency,
    this.amountMinor,
    this.walletId,
    this.categoryId,
    this.personId,
    required this.isPinned,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $ShortcutsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $ShortcutsTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ShortcutsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['label'] = Variable<String>(label);
    {
      map['kind'] = Variable<String>(
        $ShortcutsTable.$converterkind.toSql(kind),
      );
    }
    {
      map['currency'] = Variable<String>(
        $ShortcutsTable.$convertercurrency.toSql(currency),
      );
    }
    if (!nullToAbsent || amountMinor != null) {
      map['amount_minor'] = Variable<int>(amountMinor);
    }
    if (!nullToAbsent || walletId != null) {
      map['wallet_id'] = Variable<String>(walletId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  factory ShortcutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShortcutRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      label: serializer.fromJson<String>(json['label']),
      kind: serializer.fromJson<EntryKind>(json['kind']),
      currency: serializer.fromJson<Currency>(json['currency']),
      amountMinor: serializer.fromJson<int?>(json['amountMinor']),
      walletId: serializer.fromJson<String?>(json['walletId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      personId: serializer.fromJson<String?>(json['personId']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'label': serializer.toJson<String>(label),
      'kind': serializer.toJson<EntryKind>(kind),
      'currency': serializer.toJson<Currency>(currency),
      'amountMinor': serializer.toJson<int?>(amountMinor),
      'walletId': serializer.toJson<String?>(walletId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'personId': serializer.toJson<String?>(personId),
      'isPinned': serializer.toJson<bool>(isPinned),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ShortcutRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? label,
    EntryKind? kind,
    Currency? currency,
    Value<int?> amountMinor = const Value.absent(),
    Value<String?> walletId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    bool? isPinned,
    int? sortOrder,
  }) => ShortcutRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    label: label ?? this.label,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    amountMinor: amountMinor.present ? amountMinor.value : this.amountMinor,
    walletId: walletId.present ? walletId.value : this.walletId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    personId: personId.present ? personId.value : this.personId,
    isPinned: isPinned ?? this.isPinned,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ShortcutRow copyWithCompanion(ShortcutsCompanion data) {
    return ShortcutRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      label: data.label.present ? data.label.value : this.label,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      personId: data.personId.present ? data.personId.value : this.personId,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShortcutRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('walletId: $walletId, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    label,
    kind,
    currency,
    amountMinor,
    walletId,
    categoryId,
    personId,
    isPinned,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShortcutRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.label == this.label &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.amountMinor == this.amountMinor &&
          other.walletId == this.walletId &&
          other.categoryId == this.categoryId &&
          other.personId == this.personId &&
          other.isPinned == this.isPinned &&
          other.sortOrder == this.sortOrder);
}

class ShortcutsCompanion extends UpdateCompanion<ShortcutRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> label;
  final Value<EntryKind> kind;
  final Value<Currency> currency;
  final Value<int?> amountMinor;
  final Value<String?> walletId;
  final Value<String?> categoryId;
  final Value<String?> personId;
  final Value<bool> isPinned;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ShortcutsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.walletId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShortcutsCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String label,
    required EntryKind kind,
    required Currency currency,
    this.amountMinor = const Value.absent(),
    this.walletId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       label = Value(label),
       kind = Value(kind),
       currency = Value(currency);
  static Insertable<ShortcutRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? label,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<int>? amountMinor,
    Expression<String>? walletId,
    Expression<String>? categoryId,
    Expression<String>? personId,
    Expression<bool>? isPinned,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (label != null) 'label': label,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (walletId != null) 'wallet_id': walletId,
      if (categoryId != null) 'category_id': categoryId,
      if (personId != null) 'person_id': personId,
      if (isPinned != null) 'is_pinned': isPinned,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShortcutsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? label,
    Value<EntryKind>? kind,
    Value<Currency>? currency,
    Value<int?>? amountMinor,
    Value<String?>? walletId,
    Value<String?>? categoryId,
    Value<String?>? personId,
    Value<bool>? isPinned,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ShortcutsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      amountMinor: amountMinor ?? this.amountMinor,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      personId: personId ?? this.personId,
      isPinned: isPinned ?? this.isPinned,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ShortcutsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ShortcutsTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ShortcutsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ShortcutsTable.$converterkind.toSql(kind.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $ShortcutsTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShortcutsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('walletId: $walletId, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SchedulesTable extends Schedules
    with TableInfo<$SchedulesTable, ScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchedulesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SchedulesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SchedulesTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SchedulesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($SchedulesTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($SchedulesTable.$convertercurrency);
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AmountMode, String> amountMode =
      GeneratedColumn<String>(
        'amount_mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AmountMode>($SchedulesTable.$converteramountMode);
  @override
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> toWalletId = GeneratedColumn<String>(
    'to_wallet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> startOn =
      GeneratedColumn<String>(
        'start_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CalendarDate>($SchedulesTable.$converterstartOn);
  @override
  late final GeneratedColumn<int> everyN = GeneratedColumn<int>(
    'every_n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RepeatUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RepeatUnit>($SchedulesTable.$converterunit);
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate?, String> endOn =
      GeneratedColumn<String>(
        'end_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CalendarDate?>($SchedulesTable.$converterendOnn);
  @override
  late final GeneratedColumn<bool> autoSave = GeneratedColumn<bool>(
    'auto_save',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_save" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    kind,
    currency,
    amountMinor,
    amountMode,
    walletId,
    toWalletId,
    categoryId,
    personId,
    startOn,
    everyN,
    unit,
    endOn,
    autoSave,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedules';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $SchedulesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $SchedulesTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $SchedulesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $SchedulesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      currency: $SchedulesTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      amountMode: $SchedulesTable.$converteramountMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amount_mode'],
        )!,
      ),
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      ),
      toWalletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_wallet_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      ),
      startOn: $SchedulesTable.$converterstartOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_on'],
        )!,
      ),
      everyN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_n'],
      )!,
      unit: $SchedulesTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      endOn: $SchedulesTable.$converterendOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_on'],
        ),
      ),
      autoSave: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_save'],
      )!,
    );
  }

  @override
  $SchedulesTable createAlias(String alias) {
    return $SchedulesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<EntryKind, String> $converterkind = const EnumText(
    EntryKind.values,
  );
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
  static TypeConverter<AmountMode, String> $converteramountMode =
      const EnumText(AmountMode.values);
  static TypeConverter<CalendarDate, String> $converterstartOn =
      const DateText();
  static TypeConverter<RepeatUnit, String> $converterunit = const EnumText(
    RepeatUnit.values,
  );
  static TypeConverter<CalendarDate, String> $converterendOn = const DateText();
  static TypeConverter<CalendarDate?, String?> $converterendOnn =
      NullAwareTypeConverter.wrap($converterendOn);
}

class ScheduleRow extends DataClass implements Insertable<ScheduleRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String name;
  final EntryKind kind;
  final Currency currency;
  final int amountMinor;
  final AmountMode amountMode;
  final String? walletId;
  final String? toWalletId;
  final String? categoryId;
  final String? personId;
  final CalendarDate startOn;
  final int everyN;
  final RepeatUnit unit;
  final CalendarDate? endOn;
  final bool autoSave;
  const ScheduleRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.name,
    required this.kind,
    required this.currency,
    required this.amountMinor,
    required this.amountMode,
    this.walletId,
    this.toWalletId,
    this.categoryId,
    this.personId,
    required this.startOn,
    required this.everyN,
    required this.unit,
    this.endOn,
    required this.autoSave,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $SchedulesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $SchedulesTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $SchedulesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $SchedulesTable.$converterkind.toSql(kind),
      );
    }
    {
      map['currency'] = Variable<String>(
        $SchedulesTable.$convertercurrency.toSql(currency),
      );
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    {
      map['amount_mode'] = Variable<String>(
        $SchedulesTable.$converteramountMode.toSql(amountMode),
      );
    }
    if (!nullToAbsent || walletId != null) {
      map['wallet_id'] = Variable<String>(walletId);
    }
    if (!nullToAbsent || toWalletId != null) {
      map['to_wallet_id'] = Variable<String>(toWalletId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || personId != null) {
      map['person_id'] = Variable<String>(personId);
    }
    {
      map['start_on'] = Variable<String>(
        $SchedulesTable.$converterstartOn.toSql(startOn),
      );
    }
    map['every_n'] = Variable<int>(everyN);
    {
      map['unit'] = Variable<String>(
        $SchedulesTable.$converterunit.toSql(unit),
      );
    }
    if (!nullToAbsent || endOn != null) {
      map['end_on'] = Variable<String>(
        $SchedulesTable.$converterendOnn.toSql(endOn),
      );
    }
    map['auto_save'] = Variable<bool>(autoSave);
    return map;
  }

  factory ScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<EntryKind>(json['kind']),
      currency: serializer.fromJson<Currency>(json['currency']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      amountMode: serializer.fromJson<AmountMode>(json['amountMode']),
      walletId: serializer.fromJson<String?>(json['walletId']),
      toWalletId: serializer.fromJson<String?>(json['toWalletId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      personId: serializer.fromJson<String?>(json['personId']),
      startOn: serializer.fromJson<CalendarDate>(json['startOn']),
      everyN: serializer.fromJson<int>(json['everyN']),
      unit: serializer.fromJson<RepeatUnit>(json['unit']),
      endOn: serializer.fromJson<CalendarDate?>(json['endOn']),
      autoSave: serializer.fromJson<bool>(json['autoSave']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<EntryKind>(kind),
      'currency': serializer.toJson<Currency>(currency),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'amountMode': serializer.toJson<AmountMode>(amountMode),
      'walletId': serializer.toJson<String?>(walletId),
      'toWalletId': serializer.toJson<String?>(toWalletId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'personId': serializer.toJson<String?>(personId),
      'startOn': serializer.toJson<CalendarDate>(startOn),
      'everyN': serializer.toJson<int>(everyN),
      'unit': serializer.toJson<RepeatUnit>(unit),
      'endOn': serializer.toJson<CalendarDate?>(endOn),
      'autoSave': serializer.toJson<bool>(autoSave),
    };
  }

  ScheduleRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    EntryKind? kind,
    Currency? currency,
    int? amountMinor,
    AmountMode? amountMode,
    Value<String?> walletId = const Value.absent(),
    Value<String?> toWalletId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> personId = const Value.absent(),
    CalendarDate? startOn,
    int? everyN,
    RepeatUnit? unit,
    Value<CalendarDate?> endOn = const Value.absent(),
    bool? autoSave,
  }) => ScheduleRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    currency: currency ?? this.currency,
    amountMinor: amountMinor ?? this.amountMinor,
    amountMode: amountMode ?? this.amountMode,
    walletId: walletId.present ? walletId.value : this.walletId,
    toWalletId: toWalletId.present ? toWalletId.value : this.toWalletId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    personId: personId.present ? personId.value : this.personId,
    startOn: startOn ?? this.startOn,
    everyN: everyN ?? this.everyN,
    unit: unit ?? this.unit,
    endOn: endOn.present ? endOn.value : this.endOn,
    autoSave: autoSave ?? this.autoSave,
  );
  ScheduleRow copyWithCompanion(SchedulesCompanion data) {
    return ScheduleRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      currency: data.currency.present ? data.currency.value : this.currency,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      amountMode: data.amountMode.present
          ? data.amountMode.value
          : this.amountMode,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      toWalletId: data.toWalletId.present
          ? data.toWalletId.value
          : this.toWalletId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      personId: data.personId.present ? data.personId.value : this.personId,
      startOn: data.startOn.present ? data.startOn.value : this.startOn,
      everyN: data.everyN.present ? data.everyN.value : this.everyN,
      unit: data.unit.present ? data.unit.value : this.unit,
      endOn: data.endOn.present ? data.endOn.value : this.endOn,
      autoSave: data.autoSave.present ? data.autoSave.value : this.autoSave,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('amountMode: $amountMode, ')
          ..write('walletId: $walletId, ')
          ..write('toWalletId: $toWalletId, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('startOn: $startOn, ')
          ..write('everyN: $everyN, ')
          ..write('unit: $unit, ')
          ..write('endOn: $endOn, ')
          ..write('autoSave: $autoSave')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    kind,
    currency,
    amountMinor,
    amountMode,
    walletId,
    toWalletId,
    categoryId,
    personId,
    startOn,
    everyN,
    unit,
    endOn,
    autoSave,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.currency == this.currency &&
          other.amountMinor == this.amountMinor &&
          other.amountMode == this.amountMode &&
          other.walletId == this.walletId &&
          other.toWalletId == this.toWalletId &&
          other.categoryId == this.categoryId &&
          other.personId == this.personId &&
          other.startOn == this.startOn &&
          other.everyN == this.everyN &&
          other.unit == this.unit &&
          other.endOn == this.endOn &&
          other.autoSave == this.autoSave);
}

class SchedulesCompanion extends UpdateCompanion<ScheduleRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<EntryKind> kind;
  final Value<Currency> currency;
  final Value<int> amountMinor;
  final Value<AmountMode> amountMode;
  final Value<String?> walletId;
  final Value<String?> toWalletId;
  final Value<String?> categoryId;
  final Value<String?> personId;
  final Value<CalendarDate> startOn;
  final Value<int> everyN;
  final Value<RepeatUnit> unit;
  final Value<CalendarDate?> endOn;
  final Value<bool> autoSave;
  final Value<int> rowid;
  const SchedulesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.amountMode = const Value.absent(),
    this.walletId = const Value.absent(),
    this.toWalletId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    this.startOn = const Value.absent(),
    this.everyN = const Value.absent(),
    this.unit = const Value.absent(),
    this.endOn = const Value.absent(),
    this.autoSave = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SchedulesCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required EntryKind kind,
    required Currency currency,
    required int amountMinor,
    required AmountMode amountMode,
    this.walletId = const Value.absent(),
    this.toWalletId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.personId = const Value.absent(),
    required CalendarDate startOn,
    required int everyN,
    required RepeatUnit unit,
    this.endOn = const Value.absent(),
    this.autoSave = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       kind = Value(kind),
       currency = Value(currency),
       amountMinor = Value(amountMinor),
       amountMode = Value(amountMode),
       startOn = Value(startOn),
       everyN = Value(everyN),
       unit = Value(unit);
  static Insertable<ScheduleRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? currency,
    Expression<int>? amountMinor,
    Expression<String>? amountMode,
    Expression<String>? walletId,
    Expression<String>? toWalletId,
    Expression<String>? categoryId,
    Expression<String>? personId,
    Expression<String>? startOn,
    Expression<int>? everyN,
    Expression<String>? unit,
    Expression<String>? endOn,
    Expression<bool>? autoSave,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (currency != null) 'currency': currency,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (amountMode != null) 'amount_mode': amountMode,
      if (walletId != null) 'wallet_id': walletId,
      if (toWalletId != null) 'to_wallet_id': toWalletId,
      if (categoryId != null) 'category_id': categoryId,
      if (personId != null) 'person_id': personId,
      if (startOn != null) 'start_on': startOn,
      if (everyN != null) 'every_n': everyN,
      if (unit != null) 'unit': unit,
      if (endOn != null) 'end_on': endOn,
      if (autoSave != null) 'auto_save': autoSave,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SchedulesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<EntryKind>? kind,
    Value<Currency>? currency,
    Value<int>? amountMinor,
    Value<AmountMode>? amountMode,
    Value<String?>? walletId,
    Value<String?>? toWalletId,
    Value<String?>? categoryId,
    Value<String?>? personId,
    Value<CalendarDate>? startOn,
    Value<int>? everyN,
    Value<RepeatUnit>? unit,
    Value<CalendarDate?>? endOn,
    Value<bool>? autoSave,
    Value<int>? rowid,
  }) {
    return SchedulesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      currency: currency ?? this.currency,
      amountMinor: amountMinor ?? this.amountMinor,
      amountMode: amountMode ?? this.amountMode,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      categoryId: categoryId ?? this.categoryId,
      personId: personId ?? this.personId,
      startOn: startOn ?? this.startOn,
      everyN: everyN ?? this.everyN,
      unit: unit ?? this.unit,
      endOn: endOn ?? this.endOn,
      autoSave: autoSave ?? this.autoSave,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $SchedulesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $SchedulesTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $SchedulesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $SchedulesTable.$converterkind.toSql(kind.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $SchedulesTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (amountMode.present) {
      map['amount_mode'] = Variable<String>(
        $SchedulesTable.$converteramountMode.toSql(amountMode.value),
      );
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (toWalletId.present) {
      map['to_wallet_id'] = Variable<String>(toWalletId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (startOn.present) {
      map['start_on'] = Variable<String>(
        $SchedulesTable.$converterstartOn.toSql(startOn.value),
      );
    }
    if (everyN.present) {
      map['every_n'] = Variable<int>(everyN.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $SchedulesTable.$converterunit.toSql(unit.value),
      );
    }
    if (endOn.present) {
      map['end_on'] = Variable<String>(
        $SchedulesTable.$converterendOnn.toSql(endOn.value),
      );
    }
    if (autoSave.present) {
      map['auto_save'] = Variable<bool>(autoSave.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchedulesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('currency: $currency, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('amountMode: $amountMode, ')
          ..write('walletId: $walletId, ')
          ..write('toWalletId: $toWalletId, ')
          ..write('categoryId: $categoryId, ')
          ..write('personId: $personId, ')
          ..write('startOn: $startOn, ')
          ..write('everyN: $everyN, ')
          ..write('unit: $unit, ')
          ..write('endOn: $endOn, ')
          ..write('autoSave: $autoSave, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleEventsTable extends ScheduleEvents
    with TableInfo<$ScheduleEventsTable, ScheduleEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleEventsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ScheduleEventsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ScheduleEventsTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ScheduleEventsTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
    'schedule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> dueOn =
      GeneratedColumn<String>(
        'due_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CalendarDate>($ScheduleEventsTable.$converterdueOn);
  @override
  late final GeneratedColumnWithTypeConverter<ScheduleEventStatus, String>
  status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ScheduleEventStatus>($ScheduleEventsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate?, String>
  postponedTo = GeneratedColumn<String>(
    'postponed_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<CalendarDate?>($ScheduleEventsTable.$converterpostponedTon);
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    scheduleId,
    dueOn,
    status,
    postponedTo,
    entryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_events';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScheduleEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $ScheduleEventsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ScheduleEventsTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $ScheduleEventsTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_id'],
      )!,
      dueOn: $ScheduleEventsTable.$converterdueOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_on'],
        )!,
      ),
      status: $ScheduleEventsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      postponedTo: $ScheduleEventsTable.$converterpostponedTon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}postponed_to'],
        ),
      ),
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      ),
    );
  }

  @override
  $ScheduleEventsTable createAlias(String alias) {
    return $ScheduleEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<CalendarDate, String> $converterdueOn = const DateText();
  static TypeConverter<ScheduleEventStatus, String> $converterstatus =
      const EnumText(ScheduleEventStatus.values);
  static TypeConverter<CalendarDate, String> $converterpostponedTo =
      const DateText();
  static TypeConverter<CalendarDate?, String?> $converterpostponedTon =
      NullAwareTypeConverter.wrap($converterpostponedTo);
}

class ScheduleEventRow extends DataClass
    implements Insertable<ScheduleEventRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String scheduleId;
  final CalendarDate dueOn;
  final ScheduleEventStatus status;
  final CalendarDate? postponedTo;
  final String? entryId;
  const ScheduleEventRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.scheduleId,
    required this.dueOn,
    required this.status,
    this.postponedTo,
    this.entryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $ScheduleEventsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $ScheduleEventsTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $ScheduleEventsTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['schedule_id'] = Variable<String>(scheduleId);
    {
      map['due_on'] = Variable<String>(
        $ScheduleEventsTable.$converterdueOn.toSql(dueOn),
      );
    }
    {
      map['status'] = Variable<String>(
        $ScheduleEventsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || postponedTo != null) {
      map['postponed_to'] = Variable<String>(
        $ScheduleEventsTable.$converterpostponedTon.toSql(postponedTo),
      );
    }
    if (!nullToAbsent || entryId != null) {
      map['entry_id'] = Variable<String>(entryId);
    }
    return map;
  }

  factory ScheduleEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleEventRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      dueOn: serializer.fromJson<CalendarDate>(json['dueOn']),
      status: serializer.fromJson<ScheduleEventStatus>(json['status']),
      postponedTo: serializer.fromJson<CalendarDate?>(json['postponedTo']),
      entryId: serializer.fromJson<String?>(json['entryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'dueOn': serializer.toJson<CalendarDate>(dueOn),
      'status': serializer.toJson<ScheduleEventStatus>(status),
      'postponedTo': serializer.toJson<CalendarDate?>(postponedTo),
      'entryId': serializer.toJson<String?>(entryId),
    };
  }

  ScheduleEventRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? scheduleId,
    CalendarDate? dueOn,
    ScheduleEventStatus? status,
    Value<CalendarDate?> postponedTo = const Value.absent(),
    Value<String?> entryId = const Value.absent(),
  }) => ScheduleEventRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    scheduleId: scheduleId ?? this.scheduleId,
    dueOn: dueOn ?? this.dueOn,
    status: status ?? this.status,
    postponedTo: postponedTo.present ? postponedTo.value : this.postponedTo,
    entryId: entryId.present ? entryId.value : this.entryId,
  );
  ScheduleEventRow copyWithCompanion(ScheduleEventsCompanion data) {
    return ScheduleEventRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      status: data.status.present ? data.status.value : this.status,
      postponedTo: data.postponedTo.present
          ? data.postponedTo.value
          : this.postponedTo,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleEventRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('dueOn: $dueOn, ')
          ..write('status: $status, ')
          ..write('postponedTo: $postponedTo, ')
          ..write('entryId: $entryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    scheduleId,
    dueOn,
    status,
    postponedTo,
    entryId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleEventRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.scheduleId == this.scheduleId &&
          other.dueOn == this.dueOn &&
          other.status == this.status &&
          other.postponedTo == this.postponedTo &&
          other.entryId == this.entryId);
}

class ScheduleEventsCompanion extends UpdateCompanion<ScheduleEventRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> scheduleId;
  final Value<CalendarDate> dueOn;
  final Value<ScheduleEventStatus> status;
  final Value<CalendarDate?> postponedTo;
  final Value<String?> entryId;
  final Value<int> rowid;
  const ScheduleEventsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.status = const Value.absent(),
    this.postponedTo = const Value.absent(),
    this.entryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleEventsCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String scheduleId,
    required CalendarDate dueOn,
    required ScheduleEventStatus status,
    this.postponedTo = const Value.absent(),
    this.entryId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       scheduleId = Value(scheduleId),
       dueOn = Value(dueOn),
       status = Value(status);
  static Insertable<ScheduleEventRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? scheduleId,
    Expression<String>? dueOn,
    Expression<String>? status,
    Expression<String>? postponedTo,
    Expression<String>? entryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (dueOn != null) 'due_on': dueOn,
      if (status != null) 'status': status,
      if (postponedTo != null) 'postponed_to': postponedTo,
      if (entryId != null) 'entry_id': entryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleEventsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? scheduleId,
    Value<CalendarDate>? dueOn,
    Value<ScheduleEventStatus>? status,
    Value<CalendarDate?>? postponedTo,
    Value<String?>? entryId,
    Value<int>? rowid,
  }) {
    return ScheduleEventsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      scheduleId: scheduleId ?? this.scheduleId,
      dueOn: dueOn ?? this.dueOn,
      status: status ?? this.status,
      postponedTo: postponedTo ?? this.postponedTo,
      entryId: entryId ?? this.entryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $ScheduleEventsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $ScheduleEventsTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $ScheduleEventsTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(
        $ScheduleEventsTable.$converterdueOn.toSql(dueOn.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ScheduleEventsTable.$converterstatus.toSql(status.value),
      );
    }
    if (postponedTo.present) {
      map['postponed_to'] = Variable<String>(
        $ScheduleEventsTable.$converterpostponedTon.toSql(postponedTo.value),
      );
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleEventsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('dueOn: $dueOn, ')
          ..write('status: $status, ')
          ..write('postponedTo: $postponedTo, ')
          ..write('entryId: $entryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WishesTable extends Wishes with TableInfo<$WishesTable, WishRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WishesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($WishesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> updatedAt =
      GeneratedColumn<String>(
        'updated_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WishesTable.$converterupdatedAtn);
  @override
  late final GeneratedColumn<int> serverSeq = GeneratedColumn<int>(
    'server_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> deletedAt =
      GeneratedColumn<String>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WishesTable.$converterdeletedAtn);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($WishesTable.$convertercurrency);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> doneAt =
      GeneratedColumn<String>(
        'done_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($WishesTable.$converterdoneAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    priceMinor,
    currency,
    doneAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wishes';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WishRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WishRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $WishesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $WishesTable.$converterupdatedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}updated_at'],
        ),
      ),
      serverSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_seq'],
      ),
      deletedAt: $WishesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      currency: $WishesTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      doneAt: $WishesTable.$converterdoneAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}done_at'],
        ),
      ),
    );
  }

  @override
  $WishesTable createAlias(String alias) {
    return $WishesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
  static TypeConverter<DateTime, String> $converterupdatedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterupdatedAtn =
      NullAwareTypeConverter.wrap($converterupdatedAt);
  static TypeConverter<DateTime, String> $converterdeletedAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
  static TypeConverter<DateTime, String> $converterdoneAt = const TimeText();
  static TypeConverter<DateTime?, String?> $converterdoneAtn =
      NullAwareTypeConverter.wrap($converterdoneAt);
}

class WishRow extends DataClass implements Insertable<WishRow> {
  final String id;
  final DateTime createdAt;

  /// Set by the server. Null until the row has been synced.
  final DateTime? updatedAt;
  final int? serverSeq;
  final DateTime? deletedAt;
  final String name;
  final int priceMinor;
  final Currency currency;
  final DateTime? doneAt;
  const WishRow({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.serverSeq,
    this.deletedAt,
    required this.name,
    required this.priceMinor,
    required this.currency,
    this.doneAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<String>(
        $WishesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<String>(
        $WishesTable.$converterupdatedAtn.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverSeq != null) {
      map['server_seq'] = Variable<int>(serverSeq);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(
        $WishesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    map['name'] = Variable<String>(name);
    map['price_minor'] = Variable<int>(priceMinor);
    {
      map['currency'] = Variable<String>(
        $WishesTable.$convertercurrency.toSql(currency),
      );
    }
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<String>(
        $WishesTable.$converterdoneAtn.toSql(doneAt),
      );
    }
    return map;
  }

  factory WishRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WishRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      serverSeq: serializer.fromJson<int?>(json['serverSeq']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      currency: serializer.fromJson<Currency>(json['currency']),
      doneAt: serializer.fromJson<DateTime?>(json['doneAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'serverSeq': serializer.toJson<int?>(serverSeq),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'currency': serializer.toJson<Currency>(currency),
      'doneAt': serializer.toJson<DateTime?>(doneAt),
    };
  }

  WishRow copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> serverSeq = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    int? priceMinor,
    Currency? currency,
    Value<DateTime?> doneAt = const Value.absent(),
  }) => WishRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    serverSeq: serverSeq.present ? serverSeq.value : this.serverSeq,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    priceMinor: priceMinor ?? this.priceMinor,
    currency: currency ?? this.currency,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
  );
  WishRow copyWithCompanion(WishesCompanion data) {
    return WishRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverSeq: data.serverSeq.present ? data.serverSeq.value : this.serverSeq,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WishRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('doneAt: $doneAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverSeq,
    deletedAt,
    name,
    priceMinor,
    currency,
    doneAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WishRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverSeq == this.serverSeq &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.priceMinor == this.priceMinor &&
          other.currency == this.currency &&
          other.doneAt == this.doneAt);
}

class WishesCompanion extends UpdateCompanion<WishRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> serverSeq;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<int> priceMinor;
  final Value<Currency> currency;
  final Value<DateTime?> doneAt;
  final Value<int> rowid;
  const WishesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WishesCompanion.insert({
    required String id,
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.serverSeq = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    required int priceMinor,
    required Currency currency,
    this.doneAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       name = Value(name),
       priceMinor = Value(priceMinor),
       currency = Value(currency);
  static Insertable<WishRow> custom({
    Expression<String>? id,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? serverSeq,
    Expression<String>? deletedAt,
    Expression<String>? name,
    Expression<int>? priceMinor,
    Expression<String>? currency,
    Expression<String>? doneAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverSeq != null) 'server_seq': serverSeq,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (currency != null) 'currency': currency,
      if (doneAt != null) 'done_at': doneAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WishesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? serverSeq,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<int>? priceMinor,
    Value<Currency>? currency,
    Value<DateTime?>? doneAt,
    Value<int>? rowid,
  }) {
    return WishesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverSeq: serverSeq ?? this.serverSeq,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      priceMinor: priceMinor ?? this.priceMinor,
      currency: currency ?? this.currency,
      doneAt: doneAt ?? this.doneAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $WishesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(
        $WishesTable.$converterupdatedAtn.toSql(updatedAt.value),
      );
    }
    if (serverSeq.present) {
      map['server_seq'] = Variable<int>(serverSeq.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(
        $WishesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $WishesTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (doneAt.present) {
      map['done_at'] = Variable<String>(
        $WishesTable.$converterdoneAtn.toSql(doneAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WishesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverSeq: $serverSeq, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('doneAt: $doneAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExchangeRatesTable extends ExchangeRates
    with TableInfo<$ExchangeRatesTable, ExchangeRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExchangeRatesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> rateOn =
      GeneratedColumn<String>(
        'rate_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CalendarDate>($ExchangeRatesTable.$converterrateOn);
  @override
  late final GeneratedColumnWithTypeConverter<Currency, String> currency =
      GeneratedColumn<String>(
        'currency',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Currency>($ExchangeRatesTable.$convertercurrency);
  @override
  late final GeneratedColumnWithTypeConverter<Rate, String> perUsd =
      GeneratedColumn<String>(
        'per_usd',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Rate>($ExchangeRatesTable.$converterperUsd);
  @override
  List<GeneratedColumn> get $columns => [rateOn, currency, perUsd];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exchange_rates';
  @override
  Set<GeneratedColumn> get $primaryKey => {rateOn, currency};
  @override
  ExchangeRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExchangeRateRow(
      rateOn: $ExchangeRatesTable.$converterrateOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rate_on'],
        )!,
      ),
      currency: $ExchangeRatesTable.$convertercurrency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}currency'],
        )!,
      ),
      perUsd: $ExchangeRatesTable.$converterperUsd.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}per_usd'],
        )!,
      ),
    );
  }

  @override
  $ExchangeRatesTable createAlias(String alias) {
    return $ExchangeRatesTable(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $converterrateOn =
      const DateText();
  static TypeConverter<Currency, String> $convertercurrency =
      const CurrencyText();
  static TypeConverter<Rate, String> $converterperUsd = const RateText();
}

class ExchangeRateRow extends DataClass implements Insertable<ExchangeRateRow> {
  final CalendarDate rateOn;
  final Currency currency;
  final Rate perUsd;
  const ExchangeRateRow({
    required this.rateOn,
    required this.currency,
    required this.perUsd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['rate_on'] = Variable<String>(
        $ExchangeRatesTable.$converterrateOn.toSql(rateOn),
      );
    }
    {
      map['currency'] = Variable<String>(
        $ExchangeRatesTable.$convertercurrency.toSql(currency),
      );
    }
    {
      map['per_usd'] = Variable<String>(
        $ExchangeRatesTable.$converterperUsd.toSql(perUsd),
      );
    }
    return map;
  }

  factory ExchangeRateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExchangeRateRow(
      rateOn: serializer.fromJson<CalendarDate>(json['rateOn']),
      currency: serializer.fromJson<Currency>(json['currency']),
      perUsd: serializer.fromJson<Rate>(json['perUsd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rateOn': serializer.toJson<CalendarDate>(rateOn),
      'currency': serializer.toJson<Currency>(currency),
      'perUsd': serializer.toJson<Rate>(perUsd),
    };
  }

  ExchangeRateRow copyWith({
    CalendarDate? rateOn,
    Currency? currency,
    Rate? perUsd,
  }) => ExchangeRateRow(
    rateOn: rateOn ?? this.rateOn,
    currency: currency ?? this.currency,
    perUsd: perUsd ?? this.perUsd,
  );
  ExchangeRateRow copyWithCompanion(ExchangeRatesCompanion data) {
    return ExchangeRateRow(
      rateOn: data.rateOn.present ? data.rateOn.value : this.rateOn,
      currency: data.currency.present ? data.currency.value : this.currency,
      perUsd: data.perUsd.present ? data.perUsd.value : this.perUsd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRateRow(')
          ..write('rateOn: $rateOn, ')
          ..write('currency: $currency, ')
          ..write('perUsd: $perUsd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(rateOn, currency, perUsd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExchangeRateRow &&
          other.rateOn == this.rateOn &&
          other.currency == this.currency &&
          other.perUsd == this.perUsd);
}

class ExchangeRatesCompanion extends UpdateCompanion<ExchangeRateRow> {
  final Value<CalendarDate> rateOn;
  final Value<Currency> currency;
  final Value<Rate> perUsd;
  final Value<int> rowid;
  const ExchangeRatesCompanion({
    this.rateOn = const Value.absent(),
    this.currency = const Value.absent(),
    this.perUsd = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExchangeRatesCompanion.insert({
    required CalendarDate rateOn,
    required Currency currency,
    required Rate perUsd,
    this.rowid = const Value.absent(),
  }) : rateOn = Value(rateOn),
       currency = Value(currency),
       perUsd = Value(perUsd);
  static Insertable<ExchangeRateRow> custom({
    Expression<String>? rateOn,
    Expression<String>? currency,
    Expression<String>? perUsd,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rateOn != null) 'rate_on': rateOn,
      if (currency != null) 'currency': currency,
      if (perUsd != null) 'per_usd': perUsd,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExchangeRatesCompanion copyWith({
    Value<CalendarDate>? rateOn,
    Value<Currency>? currency,
    Value<Rate>? perUsd,
    Value<int>? rowid,
  }) {
    return ExchangeRatesCompanion(
      rateOn: rateOn ?? this.rateOn,
      currency: currency ?? this.currency,
      perUsd: perUsd ?? this.perUsd,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rateOn.present) {
      map['rate_on'] = Variable<String>(
        $ExchangeRatesTable.$converterrateOn.toSql(rateOn.value),
      );
    }
    if (currency.present) {
      map['currency'] = Variable<String>(
        $ExchangeRatesTable.$convertercurrency.toSql(currency.value),
      );
    }
    if (perUsd.present) {
      map['per_usd'] = Variable<String>(
        $ExchangeRatesTable.$converterperUsd.toSql(perUsd.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExchangeRatesCompanion(')
          ..write('rateOn: $rateOn, ')
          ..write('currency: $currency, ')
          ..write('perUsd: $perUsd, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> createdAt =
      GeneratedColumn<String>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutboxTable.$convertercreatedAt);
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    changeId,
    createdAt,
    payload,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      createdAt: $OutboxTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertercreatedAt = const TimeText();
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String changeId;
  final DateTime createdAt;

  /// A JSON list of the row changes that must be applied together.
  final String payload;

  /// Why the server refused this change, if it did.
  final String? error;
  const OutboxRow({
    required this.seq,
    required this.changeId,
    required this.createdAt,
    required this.payload,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['change_id'] = Variable<String>(changeId);
    {
      map['created_at'] = Variable<String>(
        $OutboxTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    map['payload'] = Variable<String>(payload);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      changeId: serializer.fromJson<String>(json['changeId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      payload: serializer.fromJson<String>(json['payload']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'changeId': serializer.toJson<String>(changeId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'payload': serializer.toJson<String>(payload),
      'error': serializer.toJson<String?>(error),
    };
  }

  OutboxRow copyWith({
    int? seq,
    String? changeId,
    DateTime? createdAt,
    String? payload,
    Value<String?> error = const Value.absent(),
  }) => OutboxRow(
    seq: seq ?? this.seq,
    changeId: changeId ?? this.changeId,
    createdAt: createdAt ?? this.createdAt,
    payload: payload ?? this.payload,
    error: error.present ? error.value : this.error,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      payload: data.payload.present ? data.payload.value : this.payload,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('payload: $payload, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, changeId, createdAt, payload, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.changeId == this.changeId &&
          other.createdAt == this.createdAt &&
          other.payload == this.payload &&
          other.error == this.error);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> changeId;
  final Value<DateTime> createdAt;
  final Value<String> payload;
  final Value<String?> error;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.changeId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.payload = const Value.absent(),
    this.error = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String changeId,
    required DateTime createdAt,
    required String payload,
    this.error = const Value.absent(),
  }) : changeId = Value(changeId),
       createdAt = Value(createdAt),
       payload = Value(payload);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? changeId,
    Expression<String>? createdAt,
    Expression<String>? payload,
    Expression<String>? error,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (changeId != null) 'change_id': changeId,
      if (createdAt != null) 'created_at': createdAt,
      if (payload != null) 'payload': payload,
      if (error != null) 'error': error,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? changeId,
    Value<DateTime>? createdAt,
    Value<String>? payload,
    Value<String?>? error,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      changeId: changeId ?? this.changeId,
      createdAt: createdAt ?? this.createdAt,
      payload: payload ?? this.payload,
      error: error ?? this.error,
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
    if (createdAt.present) {
      map['created_at'] = Variable<String>(
        $OutboxTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('changeId: $changeId, ')
          ..write('createdAt: $createdAt, ')
          ..write('payload: $payload, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => const CustomExpression('id = 1'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumn<int> lastServerSeq = GeneratedColumn<int>(
    'last_server_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> lastSyncAt =
      GeneratedColumn<String>(
        'last_sync_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SyncStateTable.$converterlastSyncAtn);
  @override
  List<GeneratedColumn> get $columns => [id, lastServerSeq, lastSyncAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastServerSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_server_seq'],
      )!,
      lastSyncAt: $SyncStateTable.$converterlastSyncAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_sync_at'],
        ),
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterlastSyncAt =
      const TimeText();
  static TypeConverter<DateTime?, String?> $converterlastSyncAtn =
      NullAwareTypeConverter.wrap($converterlastSyncAt);
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final int id;
  final int lastServerSeq;
  final DateTime? lastSyncAt;
  const SyncStateRow({
    required this.id,
    required this.lastServerSeq,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_server_seq'] = Variable<int>(lastServerSeq);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<String>(
        $SyncStateTable.$converterlastSyncAtn.toSql(lastSyncAt),
      );
    }
    return map;
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<int>(json['id']),
      lastServerSeq: serializer.fromJson<int>(json['lastServerSeq']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastServerSeq': serializer.toJson<int>(lastServerSeq),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
    };
  }

  SyncStateRow copyWith({
    int? id,
    int? lastServerSeq,
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => SyncStateRow(
    id: id ?? this.id,
    lastServerSeq: lastServerSeq ?? this.lastServerSeq,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      lastServerSeq: data.lastServerSeq.present
          ? data.lastServerSeq.value
          : this.lastServerSeq,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('lastServerSeq: $lastServerSeq, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastServerSeq, lastSyncAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.lastServerSeq == this.lastServerSeq &&
          other.lastSyncAt == this.lastSyncAt);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<int> id;
  final Value<int> lastServerSeq;
  final Value<DateTime?> lastSyncAt;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.lastServerSeq = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    this.lastServerSeq = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
  });
  static Insertable<SyncStateRow> custom({
    Expression<int>? id,
    Expression<int>? lastServerSeq,
    Expression<String>? lastSyncAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastServerSeq != null) 'last_server_seq': lastServerSeq,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
    });
  }

  SyncStateCompanion copyWith({
    Value<int>? id,
    Value<int>? lastServerSeq,
    Value<DateTime?>? lastSyncAt,
  }) {
    return SyncStateCompanion(
      id: id ?? this.id,
      lastServerSeq: lastServerSeq ?? this.lastServerSeq,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastServerSeq.present) {
      map['last_server_seq'] = Variable<int>(lastServerSeq.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<String>(
        $SyncStateTable.$converterlastSyncAtn.toSql(lastSyncAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('lastServerSeq: $lastServerSeq, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String name;
  final String content;
  const DraftRow({required this.name, required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['content'] = Variable<String>(content);
    return map;
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      name: serializer.fromJson<String>(json['name']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'content': serializer.toJson<String>(content),
    };
  }

  DraftRow copyWith({String? name, String? content}) =>
      DraftRow(name: name ?? this.name, content: content ?? this.content);
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      name: data.name.present ? data.name.value : this.name,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('name: $name, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.name == this.name &&
          other.content == this.content);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> name;
  final Value<String> content;
  final Value<int> rowid;
  const DraftsCompanion({
    this.name = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String name,
    required String content,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       content = Value(content);
  static Insertable<DraftRow> custom({
    Expression<String>? name,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? name,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      name: name ?? this.name,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $WalletsTable wallets = $WalletsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $ShortcutsTable shortcuts = $ShortcutsTable(this);
  late final $SchedulesTable schedules = $SchedulesTable(this);
  late final $ScheduleEventsTable scheduleEvents = $ScheduleEventsTable(this);
  late final $WishesTable wishes = $WishesTable(this);
  late final $ExchangeRatesTable exchangeRates = $ExchangeRatesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final Index entriesByDate = Index(
    'entries_by_date',
    'CREATE INDEX entries_by_date ON entries (occurred_on)',
  );
  late final Index entriesByGroup = Index(
    'entries_by_group',
    'CREATE INDEX entries_by_group ON entries (group_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    wallets,
    categories,
    people,
    entries,
    shortcuts,
    schedules,
    scheduleEvents,
    wishes,
    exchangeRates,
    outbox,
    syncState,
    drafts,
    entriesByDate,
    entriesByGroup,
  ];
}
