// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PrayersTable extends Prayers with TableInfo<$PrayersTable, Prayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _prayerNameMeta =
      const VerificationMeta('prayerName');
  @override
  late final GeneratedColumn<String> prayerName = GeneratedColumn<String>(
      'prayer_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _loggedAtMeta =
      const VerificationMeta('loggedAt');
  @override
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
      'logged_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isMutableMeta =
      const VerificationMeta('isMutable');
  @override
  late final GeneratedColumn<bool> isMutable = GeneratedColumn<bool>(
      'is_mutable', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_mutable" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _correctionDeadlineMeta =
      const VerificationMeta('correctionDeadline');
  @override
  late final GeneratedColumn<int> correctionDeadline = GeneratedColumn<int>(
      'correction_deadline', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        prayerName,
        date,
        status,
        loggedAt,
        method,
        isMutable,
        correctionDeadline
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayers';
  @override
  VerificationContext validateIntegrity(Insertable<Prayer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('prayer_name')) {
      context.handle(
          _prayerNameMeta,
          prayerName.isAcceptableOrUnknown(
              data['prayer_name']!, _prayerNameMeta));
    } else if (isInserting) {
      context.missing(_prayerNameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(_loggedAtMeta,
          loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta));
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('is_mutable')) {
      context.handle(_isMutableMeta,
          isMutable.isAcceptableOrUnknown(data['is_mutable']!, _isMutableMeta));
    }
    if (data.containsKey('correction_deadline')) {
      context.handle(
          _correctionDeadlineMeta,
          correctionDeadline.isAcceptableOrUnknown(
              data['correction_deadline']!, _correctionDeadlineMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {date, prayerName},
      ];
  @override
  Prayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Prayer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      prayerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_name'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      loggedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}logged_at']),
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      isMutable: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_mutable'])!,
      correctionDeadline: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}correction_deadline']),
    );
  }

  @override
  $PrayersTable createAlias(String alias) {
    return $PrayersTable(attachedDatabase, alias);
  }
}

class Prayer extends DataClass implements Insertable<Prayer> {
  final int id;
  final String prayerName;
  final int date;
  final String status;
  final int? loggedAt;
  final String method;
  final bool isMutable;
  final int? correctionDeadline;
  const Prayer(
      {required this.id,
      required this.prayerName,
      required this.date,
      required this.status,
      this.loggedAt,
      required this.method,
      required this.isMutable,
      this.correctionDeadline});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['prayer_name'] = Variable<String>(prayerName);
    map['date'] = Variable<int>(date);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || loggedAt != null) {
      map['logged_at'] = Variable<int>(loggedAt);
    }
    map['method'] = Variable<String>(method);
    map['is_mutable'] = Variable<bool>(isMutable);
    if (!nullToAbsent || correctionDeadline != null) {
      map['correction_deadline'] = Variable<int>(correctionDeadline);
    }
    return map;
  }

  PrayersCompanion toCompanion(bool nullToAbsent) {
    return PrayersCompanion(
      id: Value(id),
      prayerName: Value(prayerName),
      date: Value(date),
      status: Value(status),
      loggedAt: loggedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(loggedAt),
      method: Value(method),
      isMutable: Value(isMutable),
      correctionDeadline: correctionDeadline == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionDeadline),
    );
  }

  factory Prayer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Prayer(
      id: serializer.fromJson<int>(json['id']),
      prayerName: serializer.fromJson<String>(json['prayerName']),
      date: serializer.fromJson<int>(json['date']),
      status: serializer.fromJson<String>(json['status']),
      loggedAt: serializer.fromJson<int?>(json['loggedAt']),
      method: serializer.fromJson<String>(json['method']),
      isMutable: serializer.fromJson<bool>(json['isMutable']),
      correctionDeadline: serializer.fromJson<int?>(json['correctionDeadline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'prayerName': serializer.toJson<String>(prayerName),
      'date': serializer.toJson<int>(date),
      'status': serializer.toJson<String>(status),
      'loggedAt': serializer.toJson<int?>(loggedAt),
      'method': serializer.toJson<String>(method),
      'isMutable': serializer.toJson<bool>(isMutable),
      'correctionDeadline': serializer.toJson<int?>(correctionDeadline),
    };
  }

  Prayer copyWith(
          {int? id,
          String? prayerName,
          int? date,
          String? status,
          Value<int?> loggedAt = const Value.absent(),
          String? method,
          bool? isMutable,
          Value<int?> correctionDeadline = const Value.absent()}) =>
      Prayer(
        id: id ?? this.id,
        prayerName: prayerName ?? this.prayerName,
        date: date ?? this.date,
        status: status ?? this.status,
        loggedAt: loggedAt.present ? loggedAt.value : this.loggedAt,
        method: method ?? this.method,
        isMutable: isMutable ?? this.isMutable,
        correctionDeadline: correctionDeadline.present
            ? correctionDeadline.value
            : this.correctionDeadline,
      );
  Prayer copyWithCompanion(PrayersCompanion data) {
    return Prayer(
      id: data.id.present ? data.id.value : this.id,
      prayerName:
          data.prayerName.present ? data.prayerName.value : this.prayerName,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      method: data.method.present ? data.method.value : this.method,
      isMutable: data.isMutable.present ? data.isMutable.value : this.isMutable,
      correctionDeadline: data.correctionDeadline.present
          ? data.correctionDeadline.value
          : this.correctionDeadline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Prayer(')
          ..write('id: $id, ')
          ..write('prayerName: $prayerName, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('method: $method, ')
          ..write('isMutable: $isMutable, ')
          ..write('correctionDeadline: $correctionDeadline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, prayerName, date, status, loggedAt,
      method, isMutable, correctionDeadline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Prayer &&
          other.id == this.id &&
          other.prayerName == this.prayerName &&
          other.date == this.date &&
          other.status == this.status &&
          other.loggedAt == this.loggedAt &&
          other.method == this.method &&
          other.isMutable == this.isMutable &&
          other.correctionDeadline == this.correctionDeadline);
}

class PrayersCompanion extends UpdateCompanion<Prayer> {
  final Value<int> id;
  final Value<String> prayerName;
  final Value<int> date;
  final Value<String> status;
  final Value<int?> loggedAt;
  final Value<String> method;
  final Value<bool> isMutable;
  final Value<int?> correctionDeadline;
  const PrayersCompanion({
    this.id = const Value.absent(),
    this.prayerName = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.method = const Value.absent(),
    this.isMutable = const Value.absent(),
    this.correctionDeadline = const Value.absent(),
  });
  PrayersCompanion.insert({
    this.id = const Value.absent(),
    required String prayerName,
    required int date,
    required String status,
    this.loggedAt = const Value.absent(),
    required String method,
    this.isMutable = const Value.absent(),
    this.correctionDeadline = const Value.absent(),
  })  : prayerName = Value(prayerName),
        date = Value(date),
        status = Value(status),
        method = Value(method);
  static Insertable<Prayer> custom({
    Expression<int>? id,
    Expression<String>? prayerName,
    Expression<int>? date,
    Expression<String>? status,
    Expression<int>? loggedAt,
    Expression<String>? method,
    Expression<bool>? isMutable,
    Expression<int>? correctionDeadline,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (prayerName != null) 'prayer_name': prayerName,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (method != null) 'method': method,
      if (isMutable != null) 'is_mutable': isMutable,
      if (correctionDeadline != null) 'correction_deadline': correctionDeadline,
    });
  }

  PrayersCompanion copyWith(
      {Value<int>? id,
      Value<String>? prayerName,
      Value<int>? date,
      Value<String>? status,
      Value<int?>? loggedAt,
      Value<String>? method,
      Value<bool>? isMutable,
      Value<int?>? correctionDeadline}) {
    return PrayersCompanion(
      id: id ?? this.id,
      prayerName: prayerName ?? this.prayerName,
      date: date ?? this.date,
      status: status ?? this.status,
      loggedAt: loggedAt ?? this.loggedAt,
      method: method ?? this.method,
      isMutable: isMutable ?? this.isMutable,
      correctionDeadline: correctionDeadline ?? this.correctionDeadline,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (prayerName.present) {
      map['prayer_name'] = Variable<String>(prayerName.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (isMutable.present) {
      map['is_mutable'] = Variable<bool>(isMutable.value);
    }
    if (correctionDeadline.present) {
      map['correction_deadline'] = Variable<int>(correctionDeadline.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayersCompanion(')
          ..write('id: $id, ')
          ..write('prayerName: $prayerName, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('method: $method, ')
          ..write('isMutable: $isMutable, ')
          ..write('correctionDeadline: $correctionDeadline')
          ..write(')'))
        .toString();
  }
}

class $QazaQueueTable extends QazaQueue
    with TableInfo<$QazaQueueTable, QazaQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QazaQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _prayerNameMeta =
      const VerificationMeta('prayerName');
  @override
  late final GeneratedColumn<String> prayerName = GeneratedColumn<String>(
      'prayer_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missedDateMeta =
      const VerificationMeta('missedDate');
  @override
  late final GeneratedColumn<int> missedDate = GeneratedColumn<int>(
      'missed_date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assignedDateMeta =
      const VerificationMeta('assignedDate');
  @override
  late final GeneratedColumn<int> assignedDate = GeneratedColumn<int>(
      'assigned_date', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _completedDateMeta =
      const VerificationMeta('completedDate');
  @override
  late final GeneratedColumn<int> completedDate = GeneratedColumn<int>(
      'completed_date', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, prayerName, missedDate, status, assignedDate, completedDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qaza_queue';
  @override
  VerificationContext validateIntegrity(Insertable<QazaQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('prayer_name')) {
      context.handle(
          _prayerNameMeta,
          prayerName.isAcceptableOrUnknown(
              data['prayer_name']!, _prayerNameMeta));
    } else if (isInserting) {
      context.missing(_prayerNameMeta);
    }
    if (data.containsKey('missed_date')) {
      context.handle(
          _missedDateMeta,
          missedDate.isAcceptableOrUnknown(
              data['missed_date']!, _missedDateMeta));
    } else if (isInserting) {
      context.missing(_missedDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('assigned_date')) {
      context.handle(
          _assignedDateMeta,
          assignedDate.isAcceptableOrUnknown(
              data['assigned_date']!, _assignedDateMeta));
    }
    if (data.containsKey('completed_date')) {
      context.handle(
          _completedDateMeta,
          completedDate.isAcceptableOrUnknown(
              data['completed_date']!, _completedDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QazaQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QazaQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      prayerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_name'])!,
      missedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}missed_date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      assignedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}assigned_date']),
      completedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}completed_date']),
    );
  }

  @override
  $QazaQueueTable createAlias(String alias) {
    return $QazaQueueTable(attachedDatabase, alias);
  }
}

class QazaQueueData extends DataClass implements Insertable<QazaQueueData> {
  final int id;
  final String prayerName;
  final int missedDate;
  final String status;
  final int? assignedDate;
  final int? completedDate;
  const QazaQueueData(
      {required this.id,
      required this.prayerName,
      required this.missedDate,
      required this.status,
      this.assignedDate,
      this.completedDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['prayer_name'] = Variable<String>(prayerName);
    map['missed_date'] = Variable<int>(missedDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assignedDate != null) {
      map['assigned_date'] = Variable<int>(assignedDate);
    }
    if (!nullToAbsent || completedDate != null) {
      map['completed_date'] = Variable<int>(completedDate);
    }
    return map;
  }

  QazaQueueCompanion toCompanion(bool nullToAbsent) {
    return QazaQueueCompanion(
      id: Value(id),
      prayerName: Value(prayerName),
      missedDate: Value(missedDate),
      status: Value(status),
      assignedDate: assignedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedDate),
      completedDate: completedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(completedDate),
    );
  }

  factory QazaQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QazaQueueData(
      id: serializer.fromJson<int>(json['id']),
      prayerName: serializer.fromJson<String>(json['prayerName']),
      missedDate: serializer.fromJson<int>(json['missedDate']),
      status: serializer.fromJson<String>(json['status']),
      assignedDate: serializer.fromJson<int?>(json['assignedDate']),
      completedDate: serializer.fromJson<int?>(json['completedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'prayerName': serializer.toJson<String>(prayerName),
      'missedDate': serializer.toJson<int>(missedDate),
      'status': serializer.toJson<String>(status),
      'assignedDate': serializer.toJson<int?>(assignedDate),
      'completedDate': serializer.toJson<int?>(completedDate),
    };
  }

  QazaQueueData copyWith(
          {int? id,
          String? prayerName,
          int? missedDate,
          String? status,
          Value<int?> assignedDate = const Value.absent(),
          Value<int?> completedDate = const Value.absent()}) =>
      QazaQueueData(
        id: id ?? this.id,
        prayerName: prayerName ?? this.prayerName,
        missedDate: missedDate ?? this.missedDate,
        status: status ?? this.status,
        assignedDate:
            assignedDate.present ? assignedDate.value : this.assignedDate,
        completedDate:
            completedDate.present ? completedDate.value : this.completedDate,
      );
  QazaQueueData copyWithCompanion(QazaQueueCompanion data) {
    return QazaQueueData(
      id: data.id.present ? data.id.value : this.id,
      prayerName:
          data.prayerName.present ? data.prayerName.value : this.prayerName,
      missedDate:
          data.missedDate.present ? data.missedDate.value : this.missedDate,
      status: data.status.present ? data.status.value : this.status,
      assignedDate: data.assignedDate.present
          ? data.assignedDate.value
          : this.assignedDate,
      completedDate: data.completedDate.present
          ? data.completedDate.value
          : this.completedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QazaQueueData(')
          ..write('id: $id, ')
          ..write('prayerName: $prayerName, ')
          ..write('missedDate: $missedDate, ')
          ..write('status: $status, ')
          ..write('assignedDate: $assignedDate, ')
          ..write('completedDate: $completedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, prayerName, missedDate, status, assignedDate, completedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QazaQueueData &&
          other.id == this.id &&
          other.prayerName == this.prayerName &&
          other.missedDate == this.missedDate &&
          other.status == this.status &&
          other.assignedDate == this.assignedDate &&
          other.completedDate == this.completedDate);
}

class QazaQueueCompanion extends UpdateCompanion<QazaQueueData> {
  final Value<int> id;
  final Value<String> prayerName;
  final Value<int> missedDate;
  final Value<String> status;
  final Value<int?> assignedDate;
  final Value<int?> completedDate;
  const QazaQueueCompanion({
    this.id = const Value.absent(),
    this.prayerName = const Value.absent(),
    this.missedDate = const Value.absent(),
    this.status = const Value.absent(),
    this.assignedDate = const Value.absent(),
    this.completedDate = const Value.absent(),
  });
  QazaQueueCompanion.insert({
    this.id = const Value.absent(),
    required String prayerName,
    required int missedDate,
    required String status,
    this.assignedDate = const Value.absent(),
    this.completedDate = const Value.absent(),
  })  : prayerName = Value(prayerName),
        missedDate = Value(missedDate),
        status = Value(status);
  static Insertable<QazaQueueData> custom({
    Expression<int>? id,
    Expression<String>? prayerName,
    Expression<int>? missedDate,
    Expression<String>? status,
    Expression<int>? assignedDate,
    Expression<int>? completedDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (prayerName != null) 'prayer_name': prayerName,
      if (missedDate != null) 'missed_date': missedDate,
      if (status != null) 'status': status,
      if (assignedDate != null) 'assigned_date': assignedDate,
      if (completedDate != null) 'completed_date': completedDate,
    });
  }

  QazaQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? prayerName,
      Value<int>? missedDate,
      Value<String>? status,
      Value<int?>? assignedDate,
      Value<int?>? completedDate}) {
    return QazaQueueCompanion(
      id: id ?? this.id,
      prayerName: prayerName ?? this.prayerName,
      missedDate: missedDate ?? this.missedDate,
      status: status ?? this.status,
      assignedDate: assignedDate ?? this.assignedDate,
      completedDate: completedDate ?? this.completedDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (prayerName.present) {
      map['prayer_name'] = Variable<String>(prayerName.value);
    }
    if (missedDate.present) {
      map['missed_date'] = Variable<int>(missedDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assignedDate.present) {
      map['assigned_date'] = Variable<int>(assignedDate.value);
    }
    if (completedDate.present) {
      map['completed_date'] = Variable<int>(completedDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QazaQueueCompanion(')
          ..write('id: $id, ')
          ..write('prayerName: $prayerName, ')
          ..write('missedDate: $missedDate, ')
          ..write('status: $status, ')
          ..write('assignedDate: $assignedDate, ')
          ..write('completedDate: $completedDate')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryMeta =
      const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
      'country', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _calculationMethodMeta =
      const VerificationMeta('calculationMethod');
  @override
  late final GeneratedColumn<int> calculationMethod = GeneratedColumn<int>(
      'calculation_method', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _madhabMeta = const VerificationMeta('madhab');
  @override
  late final GeneratedColumn<String> madhab = GeneratedColumn<String>(
      'madhab', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('HANAFI'));
  static const VerificationMeta _dailyQazaGoalMeta =
      const VerificationMeta('dailyQazaGoal');
  @override
  late final GeneratedColumn<int> dailyQazaGoal = GeneratedColumn<int>(
      'daily_qaza_goal', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _streaksVisibleMeta =
      const VerificationMeta('streaksVisible');
  @override
  late final GeneratedColumn<bool> streaksVisible = GeneratedColumn<bool>(
      'streaks_visible', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("streaks_visible" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
      'notifications_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notifications_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _exactAlarmPermittedMeta =
      const VerificationMeta('exactAlarmPermitted');
  @override
  late final GeneratedColumn<bool> exactAlarmPermitted = GeneratedColumn<bool>(
      'exact_alarm_permitted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("exact_alarm_permitted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _batteryWhitelistConfirmedMeta =
      const VerificationMeta('batteryWhitelistConfirmed');
  @override
  late final GeneratedColumn<bool> batteryWhitelistConfirmed =
      GeneratedColumn<bool>('battery_whitelist_confirmed', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("battery_whitelist_confirmed" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _onboardingCompleteMeta =
      const VerificationMeta('onboardingComplete');
  @override
  late final GeneratedColumn<bool> onboardingComplete = GeneratedColumn<bool>(
      'onboarding_complete', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_complete" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _locationManualOverrideMeta =
      const VerificationMeta('locationManualOverride');
  @override
  late final GeneratedColumn<bool> locationManualOverride =
      GeneratedColumn<bool>('location_manual_override', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("location_manual_override" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _lastGraceModeResetDateMeta =
      const VerificationMeta('lastGraceModeResetDate');
  @override
  late final GeneratedColumn<int> lastGraceModeResetDate = GeneratedColumn<int>(
      'last_grace_mode_reset_date', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _firebaseUidMeta =
      const VerificationMeta('firebaseUid');
  @override
  late final GeneratedColumn<String> firebaseUid = GeneratedColumn<String>(
      'firebase_uid', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isGuestMeta =
      const VerificationMeta('isGuest');
  @override
  late final GeneratedColumn<bool> isGuest = GeneratedColumn<bool>(
      'is_guest', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_guest" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _hasExistingQazaMeta =
      const VerificationMeta('hasExistingQaza');
  @override
  late final GeneratedColumn<bool> hasExistingQaza = GeneratedColumn<bool>(
      'has_existing_qaza', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_existing_qaza" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _enableAdhanAlertsMeta =
      const VerificationMeta('enableAdhanAlerts');
  @override
  late final GeneratedColumn<bool> enableAdhanAlerts = GeneratedColumn<bool>(
      'enable_adhan_alerts', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_adhan_alerts" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _enableQazaRemindersMeta =
      const VerificationMeta('enableQazaReminders');
  @override
  late final GeneratedColumn<bool> enableQazaReminders = GeneratedColumn<bool>(
      'enable_qaza_reminders', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_qaza_reminders" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _graceModeEnabledMeta =
      const VerificationMeta('graceModeEnabled');
  @override
  late final GeneratedColumn<bool> graceModeEnabled = GeneratedColumn<bool>(
      'grace_mode_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("grace_mode_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _prayerTimesCacheSignatureMeta =
      const VerificationMeta('prayerTimesCacheSignature');
  @override
  late final GeneratedColumn<String> prayerTimesCacheSignature =
      GeneratedColumn<String>('prayer_times_cache_signature', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _prayerGateEnabledMeta =
      const VerificationMeta('prayerGateEnabled');
  @override
  late final GeneratedColumn<bool> prayerGateEnabled = GeneratedColumn<bool>(
      'prayer_gate_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("prayer_gate_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _systemOverlayEnabledMeta =
      const VerificationMeta('systemOverlayEnabled');
  @override
  late final GeneratedColumn<bool> systemOverlayEnabled = GeneratedColumn<bool>(
      'system_overlay_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("system_overlay_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _systemOverlayPermissionGrantedMeta =
      const VerificationMeta('systemOverlayPermissionGranted');
  @override
  late final GeneratedColumn<bool> systemOverlayPermissionGranted =
      GeneratedColumn<bool>(
          'system_overlay_permission_granted', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("system_overlay_permission_granted" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _lastGraceBypassedMeta =
      const VerificationMeta('lastGraceBypassed');
  @override
  late final GeneratedColumn<String> lastGraceBypassed =
      GeneratedColumn<String>('last_grace_bypassed', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _blockedAppPackagesMeta =
      const VerificationMeta('blockedAppPackages');
  @override
  late final GeneratedColumn<String> blockedAppPackages =
      GeneratedColumn<String>('blocked_app_packages', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('[]'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        city,
        country,
        calculationMethod,
        madhab,
        dailyQazaGoal,
        streaksVisible,
        notificationsEnabled,
        exactAlarmPermitted,
        batteryWhitelistConfirmed,
        onboardingComplete,
        locationManualOverride,
        lastGraceModeResetDate,
        firebaseUid,
        email,
        displayName,
        isGuest,
        hasExistingQaza,
        enableAdhanAlerts,
        enableQazaReminders,
        createdAt,
        graceModeEnabled,
        prayerTimesCacheSignature,
        prayerGateEnabled,
        systemOverlayEnabled,
        systemOverlayPermissionGranted,
        lastGraceBypassed,
        blockedAppPackages
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta,
          country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('calculation_method')) {
      context.handle(
          _calculationMethodMeta,
          calculationMethod.isAcceptableOrUnknown(
              data['calculation_method']!, _calculationMethodMeta));
    }
    if (data.containsKey('madhab')) {
      context.handle(_madhabMeta,
          madhab.isAcceptableOrUnknown(data['madhab']!, _madhabMeta));
    }
    if (data.containsKey('daily_qaza_goal')) {
      context.handle(
          _dailyQazaGoalMeta,
          dailyQazaGoal.isAcceptableOrUnknown(
              data['daily_qaza_goal']!, _dailyQazaGoalMeta));
    }
    if (data.containsKey('streaks_visible')) {
      context.handle(
          _streaksVisibleMeta,
          streaksVisible.isAcceptableOrUnknown(
              data['streaks_visible']!, _streaksVisibleMeta));
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
          _notificationsEnabledMeta,
          notificationsEnabled.isAcceptableOrUnknown(
              data['notifications_enabled']!, _notificationsEnabledMeta));
    }
    if (data.containsKey('exact_alarm_permitted')) {
      context.handle(
          _exactAlarmPermittedMeta,
          exactAlarmPermitted.isAcceptableOrUnknown(
              data['exact_alarm_permitted']!, _exactAlarmPermittedMeta));
    }
    if (data.containsKey('battery_whitelist_confirmed')) {
      context.handle(
          _batteryWhitelistConfirmedMeta,
          batteryWhitelistConfirmed.isAcceptableOrUnknown(
              data['battery_whitelist_confirmed']!,
              _batteryWhitelistConfirmedMeta));
    }
    if (data.containsKey('onboarding_complete')) {
      context.handle(
          _onboardingCompleteMeta,
          onboardingComplete.isAcceptableOrUnknown(
              data['onboarding_complete']!, _onboardingCompleteMeta));
    }
    if (data.containsKey('location_manual_override')) {
      context.handle(
          _locationManualOverrideMeta,
          locationManualOverride.isAcceptableOrUnknown(
              data['location_manual_override']!, _locationManualOverrideMeta));
    }
    if (data.containsKey('last_grace_mode_reset_date')) {
      context.handle(
          _lastGraceModeResetDateMeta,
          lastGraceModeResetDate.isAcceptableOrUnknown(
              data['last_grace_mode_reset_date']!,
              _lastGraceModeResetDateMeta));
    }
    if (data.containsKey('firebase_uid')) {
      context.handle(
          _firebaseUidMeta,
          firebaseUid.isAcceptableOrUnknown(
              data['firebase_uid']!, _firebaseUidMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    }
    if (data.containsKey('is_guest')) {
      context.handle(_isGuestMeta,
          isGuest.isAcceptableOrUnknown(data['is_guest']!, _isGuestMeta));
    }
    if (data.containsKey('has_existing_qaza')) {
      context.handle(
          _hasExistingQazaMeta,
          hasExistingQaza.isAcceptableOrUnknown(
              data['has_existing_qaza']!, _hasExistingQazaMeta));
    }
    if (data.containsKey('enable_adhan_alerts')) {
      context.handle(
          _enableAdhanAlertsMeta,
          enableAdhanAlerts.isAcceptableOrUnknown(
              data['enable_adhan_alerts']!, _enableAdhanAlertsMeta));
    }
    if (data.containsKey('enable_qaza_reminders')) {
      context.handle(
          _enableQazaRemindersMeta,
          enableQazaReminders.isAcceptableOrUnknown(
              data['enable_qaza_reminders']!, _enableQazaRemindersMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('grace_mode_enabled')) {
      context.handle(
          _graceModeEnabledMeta,
          graceModeEnabled.isAcceptableOrUnknown(
              data['grace_mode_enabled']!, _graceModeEnabledMeta));
    }
    if (data.containsKey('prayer_times_cache_signature')) {
      context.handle(
          _prayerTimesCacheSignatureMeta,
          prayerTimesCacheSignature.isAcceptableOrUnknown(
              data['prayer_times_cache_signature']!,
              _prayerTimesCacheSignatureMeta));
    }
    if (data.containsKey('prayer_gate_enabled')) {
      context.handle(
          _prayerGateEnabledMeta,
          prayerGateEnabled.isAcceptableOrUnknown(
              data['prayer_gate_enabled']!, _prayerGateEnabledMeta));
    }
    if (data.containsKey('system_overlay_enabled')) {
      context.handle(
          _systemOverlayEnabledMeta,
          systemOverlayEnabled.isAcceptableOrUnknown(
              data['system_overlay_enabled']!, _systemOverlayEnabledMeta));
    }
    if (data.containsKey('system_overlay_permission_granted')) {
      context.handle(
          _systemOverlayPermissionGrantedMeta,
          systemOverlayPermissionGranted.isAcceptableOrUnknown(
              data['system_overlay_permission_granted']!,
              _systemOverlayPermissionGrantedMeta));
    }
    if (data.containsKey('last_grace_bypassed')) {
      context.handle(
          _lastGraceBypassedMeta,
          lastGraceBypassed.isAcceptableOrUnknown(
              data['last_grace_bypassed']!, _lastGraceBypassedMeta));
    }
    if (data.containsKey('blocked_app_packages')) {
      context.handle(
          _blockedAppPackagesMeta,
          blockedAppPackages.isAcceptableOrUnknown(
              data['blocked_app_packages']!, _blockedAppPackagesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city'])!,
      country: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country']),
      calculationMethod: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}calculation_method'])!,
      madhab: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}madhab'])!,
      dailyQazaGoal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}daily_qaza_goal'])!,
      streaksVisible: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}streaks_visible'])!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}notifications_enabled'])!,
      exactAlarmPermitted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}exact_alarm_permitted'])!,
      batteryWhitelistConfirmed: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}battery_whitelist_confirmed'])!,
      onboardingComplete: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_complete'])!,
      locationManualOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}location_manual_override'])!,
      lastGraceModeResetDate: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_grace_mode_reset_date']),
      firebaseUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}firebase_uid']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name']),
      isGuest: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_guest'])!,
      hasExistingQaza: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}has_existing_qaza'])!,
      enableAdhanAlerts: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}enable_adhan_alerts'])!,
      enableQazaReminders: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}enable_qaza_reminders'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      graceModeEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}grace_mode_enabled'])!,
      prayerTimesCacheSignature: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}prayer_times_cache_signature']),
      prayerGateEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}prayer_gate_enabled'])!,
      systemOverlayEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}system_overlay_enabled'])!,
      systemOverlayPermissionGranted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}system_overlay_permission_granted'])!,
      lastGraceBypassed: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_grace_bypassed']),
      blockedAppPackages: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}blocked_app_packages'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final int id;
  final String? name;
  final String city;
  final String? country;
  final int calculationMethod;
  final String madhab;
  final int dailyQazaGoal;
  final bool streaksVisible;
  final bool notificationsEnabled;
  final bool exactAlarmPermitted;
  final bool batteryWhitelistConfirmed;
  final bool onboardingComplete;
  final bool locationManualOverride;
  final int? lastGraceModeResetDate;
  final String? firebaseUid;
  final String? email;
  final String? displayName;
  final bool isGuest;
  final bool hasExistingQaza;
  final bool enableAdhanAlerts;
  final bool enableQazaReminders;
  final DateTime createdAt;
  final bool graceModeEnabled;
  final String? prayerTimesCacheSignature;
  final bool prayerGateEnabled;
  final bool systemOverlayEnabled;
  final bool systemOverlayPermissionGranted;
  final String? lastGraceBypassed;
  final String blockedAppPackages;
  const Setting(
      {required this.id,
      this.name,
      required this.city,
      this.country,
      required this.calculationMethod,
      required this.madhab,
      required this.dailyQazaGoal,
      required this.streaksVisible,
      required this.notificationsEnabled,
      required this.exactAlarmPermitted,
      required this.batteryWhitelistConfirmed,
      required this.onboardingComplete,
      required this.locationManualOverride,
      this.lastGraceModeResetDate,
      this.firebaseUid,
      this.email,
      this.displayName,
      required this.isGuest,
      required this.hasExistingQaza,
      required this.enableAdhanAlerts,
      required this.enableQazaReminders,
      required this.createdAt,
      required this.graceModeEnabled,
      this.prayerTimesCacheSignature,
      required this.prayerGateEnabled,
      required this.systemOverlayEnabled,
      required this.systemOverlayPermissionGranted,
      this.lastGraceBypassed,
      required this.blockedAppPackages});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['city'] = Variable<String>(city);
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    map['calculation_method'] = Variable<int>(calculationMethod);
    map['madhab'] = Variable<String>(madhab);
    map['daily_qaza_goal'] = Variable<int>(dailyQazaGoal);
    map['streaks_visible'] = Variable<bool>(streaksVisible);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['exact_alarm_permitted'] = Variable<bool>(exactAlarmPermitted);
    map['battery_whitelist_confirmed'] =
        Variable<bool>(batteryWhitelistConfirmed);
    map['onboarding_complete'] = Variable<bool>(onboardingComplete);
    map['location_manual_override'] = Variable<bool>(locationManualOverride);
    if (!nullToAbsent || lastGraceModeResetDate != null) {
      map['last_grace_mode_reset_date'] = Variable<int>(lastGraceModeResetDate);
    }
    if (!nullToAbsent || firebaseUid != null) {
      map['firebase_uid'] = Variable<String>(firebaseUid);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['is_guest'] = Variable<bool>(isGuest);
    map['has_existing_qaza'] = Variable<bool>(hasExistingQaza);
    map['enable_adhan_alerts'] = Variable<bool>(enableAdhanAlerts);
    map['enable_qaza_reminders'] = Variable<bool>(enableQazaReminders);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['grace_mode_enabled'] = Variable<bool>(graceModeEnabled);
    if (!nullToAbsent || prayerTimesCacheSignature != null) {
      map['prayer_times_cache_signature'] =
          Variable<String>(prayerTimesCacheSignature);
    }
    map['prayer_gate_enabled'] = Variable<bool>(prayerGateEnabled);
    map['system_overlay_enabled'] = Variable<bool>(systemOverlayEnabled);
    map['system_overlay_permission_granted'] =
        Variable<bool>(systemOverlayPermissionGranted);
    if (!nullToAbsent || lastGraceBypassed != null) {
      map['last_grace_bypassed'] = Variable<String>(lastGraceBypassed);
    }
    map['blocked_app_packages'] = Variable<String>(blockedAppPackages);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      city: Value(city),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      calculationMethod: Value(calculationMethod),
      madhab: Value(madhab),
      dailyQazaGoal: Value(dailyQazaGoal),
      streaksVisible: Value(streaksVisible),
      notificationsEnabled: Value(notificationsEnabled),
      exactAlarmPermitted: Value(exactAlarmPermitted),
      batteryWhitelistConfirmed: Value(batteryWhitelistConfirmed),
      onboardingComplete: Value(onboardingComplete),
      locationManualOverride: Value(locationManualOverride),
      lastGraceModeResetDate: lastGraceModeResetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGraceModeResetDate),
      firebaseUid: firebaseUid == null && nullToAbsent
          ? const Value.absent()
          : Value(firebaseUid),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      isGuest: Value(isGuest),
      hasExistingQaza: Value(hasExistingQaza),
      enableAdhanAlerts: Value(enableAdhanAlerts),
      enableQazaReminders: Value(enableQazaReminders),
      createdAt: Value(createdAt),
      graceModeEnabled: Value(graceModeEnabled),
      prayerTimesCacheSignature:
          prayerTimesCacheSignature == null && nullToAbsent
              ? const Value.absent()
              : Value(prayerTimesCacheSignature),
      prayerGateEnabled: Value(prayerGateEnabled),
      systemOverlayEnabled: Value(systemOverlayEnabled),
      systemOverlayPermissionGranted: Value(systemOverlayPermissionGranted),
      lastGraceBypassed: lastGraceBypassed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastGraceBypassed),
      blockedAppPackages: Value(blockedAppPackages),
    );
  }

  factory Setting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      city: serializer.fromJson<String>(json['city']),
      country: serializer.fromJson<String?>(json['country']),
      calculationMethod: serializer.fromJson<int>(json['calculationMethod']),
      madhab: serializer.fromJson<String>(json['madhab']),
      dailyQazaGoal: serializer.fromJson<int>(json['dailyQazaGoal']),
      streaksVisible: serializer.fromJson<bool>(json['streaksVisible']),
      notificationsEnabled:
          serializer.fromJson<bool>(json['notificationsEnabled']),
      exactAlarmPermitted:
          serializer.fromJson<bool>(json['exactAlarmPermitted']),
      batteryWhitelistConfirmed:
          serializer.fromJson<bool>(json['batteryWhitelistConfirmed']),
      onboardingComplete: serializer.fromJson<bool>(json['onboardingComplete']),
      locationManualOverride:
          serializer.fromJson<bool>(json['locationManualOverride']),
      lastGraceModeResetDate:
          serializer.fromJson<int?>(json['lastGraceModeResetDate']),
      firebaseUid: serializer.fromJson<String?>(json['firebaseUid']),
      email: serializer.fromJson<String?>(json['email']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      isGuest: serializer.fromJson<bool>(json['isGuest']),
      hasExistingQaza: serializer.fromJson<bool>(json['hasExistingQaza']),
      enableAdhanAlerts: serializer.fromJson<bool>(json['enableAdhanAlerts']),
      enableQazaReminders:
          serializer.fromJson<bool>(json['enableQazaReminders']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      graceModeEnabled: serializer.fromJson<bool>(json['graceModeEnabled']),
      prayerTimesCacheSignature:
          serializer.fromJson<String?>(json['prayerTimesCacheSignature']),
      prayerGateEnabled: serializer.fromJson<bool>(json['prayerGateEnabled']),
      systemOverlayEnabled:
          serializer.fromJson<bool>(json['systemOverlayEnabled']),
      systemOverlayPermissionGranted:
          serializer.fromJson<bool>(json['systemOverlayPermissionGranted']),
      lastGraceBypassed:
          serializer.fromJson<String?>(json['lastGraceBypassed']),
      blockedAppPackages:
          serializer.fromJson<String>(json['blockedAppPackages']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String?>(name),
      'city': serializer.toJson<String>(city),
      'country': serializer.toJson<String?>(country),
      'calculationMethod': serializer.toJson<int>(calculationMethod),
      'madhab': serializer.toJson<String>(madhab),
      'dailyQazaGoal': serializer.toJson<int>(dailyQazaGoal),
      'streaksVisible': serializer.toJson<bool>(streaksVisible),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'exactAlarmPermitted': serializer.toJson<bool>(exactAlarmPermitted),
      'batteryWhitelistConfirmed':
          serializer.toJson<bool>(batteryWhitelistConfirmed),
      'onboardingComplete': serializer.toJson<bool>(onboardingComplete),
      'locationManualOverride': serializer.toJson<bool>(locationManualOverride),
      'lastGraceModeResetDate': serializer.toJson<int?>(lastGraceModeResetDate),
      'firebaseUid': serializer.toJson<String?>(firebaseUid),
      'email': serializer.toJson<String?>(email),
      'displayName': serializer.toJson<String?>(displayName),
      'isGuest': serializer.toJson<bool>(isGuest),
      'hasExistingQaza': serializer.toJson<bool>(hasExistingQaza),
      'enableAdhanAlerts': serializer.toJson<bool>(enableAdhanAlerts),
      'enableQazaReminders': serializer.toJson<bool>(enableQazaReminders),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'graceModeEnabled': serializer.toJson<bool>(graceModeEnabled),
      'prayerTimesCacheSignature':
          serializer.toJson<String?>(prayerTimesCacheSignature),
      'prayerGateEnabled': serializer.toJson<bool>(prayerGateEnabled),
      'systemOverlayEnabled': serializer.toJson<bool>(systemOverlayEnabled),
      'systemOverlayPermissionGranted':
          serializer.toJson<bool>(systemOverlayPermissionGranted),
      'lastGraceBypassed': serializer.toJson<String?>(lastGraceBypassed),
      'blockedAppPackages': serializer.toJson<String>(blockedAppPackages),
    };
  }

  Setting copyWith(
          {int? id,
          Value<String?> name = const Value.absent(),
          String? city,
          Value<String?> country = const Value.absent(),
          int? calculationMethod,
          String? madhab,
          int? dailyQazaGoal,
          bool? streaksVisible,
          bool? notificationsEnabled,
          bool? exactAlarmPermitted,
          bool? batteryWhitelistConfirmed,
          bool? onboardingComplete,
          bool? locationManualOverride,
          Value<int?> lastGraceModeResetDate = const Value.absent(),
          Value<String?> firebaseUid = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> displayName = const Value.absent(),
          bool? isGuest,
          bool? hasExistingQaza,
          bool? enableAdhanAlerts,
          bool? enableQazaReminders,
          DateTime? createdAt,
          bool? graceModeEnabled,
          Value<String?> prayerTimesCacheSignature = const Value.absent(),
          bool? prayerGateEnabled,
          bool? systemOverlayEnabled,
          bool? systemOverlayPermissionGranted,
          Value<String?> lastGraceBypassed = const Value.absent(),
          String? blockedAppPackages}) =>
      Setting(
        id: id ?? this.id,
        name: name.present ? name.value : this.name,
        city: city ?? this.city,
        country: country.present ? country.value : this.country,
        calculationMethod: calculationMethod ?? this.calculationMethod,
        madhab: madhab ?? this.madhab,
        dailyQazaGoal: dailyQazaGoal ?? this.dailyQazaGoal,
        streaksVisible: streaksVisible ?? this.streaksVisible,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        exactAlarmPermitted: exactAlarmPermitted ?? this.exactAlarmPermitted,
        batteryWhitelistConfirmed:
            batteryWhitelistConfirmed ?? this.batteryWhitelistConfirmed,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        locationManualOverride:
            locationManualOverride ?? this.locationManualOverride,
        lastGraceModeResetDate: lastGraceModeResetDate.present
            ? lastGraceModeResetDate.value
            : this.lastGraceModeResetDate,
        firebaseUid: firebaseUid.present ? firebaseUid.value : this.firebaseUid,
        email: email.present ? email.value : this.email,
        displayName: displayName.present ? displayName.value : this.displayName,
        isGuest: isGuest ?? this.isGuest,
        hasExistingQaza: hasExistingQaza ?? this.hasExistingQaza,
        enableAdhanAlerts: enableAdhanAlerts ?? this.enableAdhanAlerts,
        enableQazaReminders: enableQazaReminders ?? this.enableQazaReminders,
        createdAt: createdAt ?? this.createdAt,
        graceModeEnabled: graceModeEnabled ?? this.graceModeEnabled,
        prayerTimesCacheSignature: prayerTimesCacheSignature.present
            ? prayerTimesCacheSignature.value
            : this.prayerTimesCacheSignature,
        prayerGateEnabled: prayerGateEnabled ?? this.prayerGateEnabled,
        systemOverlayEnabled: systemOverlayEnabled ?? this.systemOverlayEnabled,
        systemOverlayPermissionGranted: systemOverlayPermissionGranted ??
            this.systemOverlayPermissionGranted,
        lastGraceBypassed: lastGraceBypassed.present
            ? lastGraceBypassed.value
            : this.lastGraceBypassed,
        blockedAppPackages: blockedAppPackages ?? this.blockedAppPackages,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      city: data.city.present ? data.city.value : this.city,
      country: data.country.present ? data.country.value : this.country,
      calculationMethod: data.calculationMethod.present
          ? data.calculationMethod.value
          : this.calculationMethod,
      madhab: data.madhab.present ? data.madhab.value : this.madhab,
      dailyQazaGoal: data.dailyQazaGoal.present
          ? data.dailyQazaGoal.value
          : this.dailyQazaGoal,
      streaksVisible: data.streaksVisible.present
          ? data.streaksVisible.value
          : this.streaksVisible,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      exactAlarmPermitted: data.exactAlarmPermitted.present
          ? data.exactAlarmPermitted.value
          : this.exactAlarmPermitted,
      batteryWhitelistConfirmed: data.batteryWhitelistConfirmed.present
          ? data.batteryWhitelistConfirmed.value
          : this.batteryWhitelistConfirmed,
      onboardingComplete: data.onboardingComplete.present
          ? data.onboardingComplete.value
          : this.onboardingComplete,
      locationManualOverride: data.locationManualOverride.present
          ? data.locationManualOverride.value
          : this.locationManualOverride,
      lastGraceModeResetDate: data.lastGraceModeResetDate.present
          ? data.lastGraceModeResetDate.value
          : this.lastGraceModeResetDate,
      firebaseUid:
          data.firebaseUid.present ? data.firebaseUid.value : this.firebaseUid,
      email: data.email.present ? data.email.value : this.email,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      isGuest: data.isGuest.present ? data.isGuest.value : this.isGuest,
      hasExistingQaza: data.hasExistingQaza.present
          ? data.hasExistingQaza.value
          : this.hasExistingQaza,
      enableAdhanAlerts: data.enableAdhanAlerts.present
          ? data.enableAdhanAlerts.value
          : this.enableAdhanAlerts,
      enableQazaReminders: data.enableQazaReminders.present
          ? data.enableQazaReminders.value
          : this.enableQazaReminders,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      graceModeEnabled: data.graceModeEnabled.present
          ? data.graceModeEnabled.value
          : this.graceModeEnabled,
      prayerTimesCacheSignature: data.prayerTimesCacheSignature.present
          ? data.prayerTimesCacheSignature.value
          : this.prayerTimesCacheSignature,
      prayerGateEnabled: data.prayerGateEnabled.present
          ? data.prayerGateEnabled.value
          : this.prayerGateEnabled,
      systemOverlayEnabled: data.systemOverlayEnabled.present
          ? data.systemOverlayEnabled.value
          : this.systemOverlayEnabled,
      systemOverlayPermissionGranted:
          data.systemOverlayPermissionGranted.present
              ? data.systemOverlayPermissionGranted.value
              : this.systemOverlayPermissionGranted,
      lastGraceBypassed: data.lastGraceBypassed.present
          ? data.lastGraceBypassed.value
          : this.lastGraceBypassed,
      blockedAppPackages: data.blockedAppPackages.present
          ? data.blockedAppPackages.value
          : this.blockedAppPackages,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('city: $city, ')
          ..write('country: $country, ')
          ..write('calculationMethod: $calculationMethod, ')
          ..write('madhab: $madhab, ')
          ..write('dailyQazaGoal: $dailyQazaGoal, ')
          ..write('streaksVisible: $streaksVisible, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('exactAlarmPermitted: $exactAlarmPermitted, ')
          ..write('batteryWhitelistConfirmed: $batteryWhitelistConfirmed, ')
          ..write('onboardingComplete: $onboardingComplete, ')
          ..write('locationManualOverride: $locationManualOverride, ')
          ..write('lastGraceModeResetDate: $lastGraceModeResetDate, ')
          ..write('firebaseUid: $firebaseUid, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('isGuest: $isGuest, ')
          ..write('hasExistingQaza: $hasExistingQaza, ')
          ..write('enableAdhanAlerts: $enableAdhanAlerts, ')
          ..write('enableQazaReminders: $enableQazaReminders, ')
          ..write('createdAt: $createdAt, ')
          ..write('graceModeEnabled: $graceModeEnabled, ')
          ..write('prayerTimesCacheSignature: $prayerTimesCacheSignature, ')
          ..write('prayerGateEnabled: $prayerGateEnabled, ')
          ..write('systemOverlayEnabled: $systemOverlayEnabled, ')
          ..write(
              'systemOverlayPermissionGranted: $systemOverlayPermissionGranted, ')
          ..write('lastGraceBypassed: $lastGraceBypassed, ')
          ..write('blockedAppPackages: $blockedAppPackages')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        city,
        country,
        calculationMethod,
        madhab,
        dailyQazaGoal,
        streaksVisible,
        notificationsEnabled,
        exactAlarmPermitted,
        batteryWhitelistConfirmed,
        onboardingComplete,
        locationManualOverride,
        lastGraceModeResetDate,
        firebaseUid,
        email,
        displayName,
        isGuest,
        hasExistingQaza,
        enableAdhanAlerts,
        enableQazaReminders,
        createdAt,
        graceModeEnabled,
        prayerTimesCacheSignature,
        prayerGateEnabled,
        systemOverlayEnabled,
        systemOverlayPermissionGranted,
        lastGraceBypassed,
        blockedAppPackages
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.id == this.id &&
          other.name == this.name &&
          other.city == this.city &&
          other.country == this.country &&
          other.calculationMethod == this.calculationMethod &&
          other.madhab == this.madhab &&
          other.dailyQazaGoal == this.dailyQazaGoal &&
          other.streaksVisible == this.streaksVisible &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.exactAlarmPermitted == this.exactAlarmPermitted &&
          other.batteryWhitelistConfirmed == this.batteryWhitelistConfirmed &&
          other.onboardingComplete == this.onboardingComplete &&
          other.locationManualOverride == this.locationManualOverride &&
          other.lastGraceModeResetDate == this.lastGraceModeResetDate &&
          other.firebaseUid == this.firebaseUid &&
          other.email == this.email &&
          other.displayName == this.displayName &&
          other.isGuest == this.isGuest &&
          other.hasExistingQaza == this.hasExistingQaza &&
          other.enableAdhanAlerts == this.enableAdhanAlerts &&
          other.enableQazaReminders == this.enableQazaReminders &&
          other.createdAt == this.createdAt &&
          other.graceModeEnabled == this.graceModeEnabled &&
          other.prayerTimesCacheSignature == this.prayerTimesCacheSignature &&
          other.prayerGateEnabled == this.prayerGateEnabled &&
          other.systemOverlayEnabled == this.systemOverlayEnabled &&
          other.systemOverlayPermissionGranted ==
              this.systemOverlayPermissionGranted &&
          other.lastGraceBypassed == this.lastGraceBypassed &&
          other.blockedAppPackages == this.blockedAppPackages);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<int> id;
  final Value<String?> name;
  final Value<String> city;
  final Value<String?> country;
  final Value<int> calculationMethod;
  final Value<String> madhab;
  final Value<int> dailyQazaGoal;
  final Value<bool> streaksVisible;
  final Value<bool> notificationsEnabled;
  final Value<bool> exactAlarmPermitted;
  final Value<bool> batteryWhitelistConfirmed;
  final Value<bool> onboardingComplete;
  final Value<bool> locationManualOverride;
  final Value<int?> lastGraceModeResetDate;
  final Value<String?> firebaseUid;
  final Value<String?> email;
  final Value<String?> displayName;
  final Value<bool> isGuest;
  final Value<bool> hasExistingQaza;
  final Value<bool> enableAdhanAlerts;
  final Value<bool> enableQazaReminders;
  final Value<DateTime> createdAt;
  final Value<bool> graceModeEnabled;
  final Value<String?> prayerTimesCacheSignature;
  final Value<bool> prayerGateEnabled;
  final Value<bool> systemOverlayEnabled;
  final Value<bool> systemOverlayPermissionGranted;
  final Value<String?> lastGraceBypassed;
  final Value<String> blockedAppPackages;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.city = const Value.absent(),
    this.country = const Value.absent(),
    this.calculationMethod = const Value.absent(),
    this.madhab = const Value.absent(),
    this.dailyQazaGoal = const Value.absent(),
    this.streaksVisible = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.exactAlarmPermitted = const Value.absent(),
    this.batteryWhitelistConfirmed = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.locationManualOverride = const Value.absent(),
    this.lastGraceModeResetDate = const Value.absent(),
    this.firebaseUid = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.hasExistingQaza = const Value.absent(),
    this.enableAdhanAlerts = const Value.absent(),
    this.enableQazaReminders = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.graceModeEnabled = const Value.absent(),
    this.prayerTimesCacheSignature = const Value.absent(),
    this.prayerGateEnabled = const Value.absent(),
    this.systemOverlayEnabled = const Value.absent(),
    this.systemOverlayPermissionGranted = const Value.absent(),
    this.lastGraceBypassed = const Value.absent(),
    this.blockedAppPackages = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.city = const Value.absent(),
    this.country = const Value.absent(),
    this.calculationMethod = const Value.absent(),
    this.madhab = const Value.absent(),
    this.dailyQazaGoal = const Value.absent(),
    this.streaksVisible = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.exactAlarmPermitted = const Value.absent(),
    this.batteryWhitelistConfirmed = const Value.absent(),
    this.onboardingComplete = const Value.absent(),
    this.locationManualOverride = const Value.absent(),
    this.lastGraceModeResetDate = const Value.absent(),
    this.firebaseUid = const Value.absent(),
    this.email = const Value.absent(),
    this.displayName = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.hasExistingQaza = const Value.absent(),
    this.enableAdhanAlerts = const Value.absent(),
    this.enableQazaReminders = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.graceModeEnabled = const Value.absent(),
    this.prayerTimesCacheSignature = const Value.absent(),
    this.prayerGateEnabled = const Value.absent(),
    this.systemOverlayEnabled = const Value.absent(),
    this.systemOverlayPermissionGranted = const Value.absent(),
    this.lastGraceBypassed = const Value.absent(),
    this.blockedAppPackages = const Value.absent(),
  });
  static Insertable<Setting> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? city,
    Expression<String>? country,
    Expression<int>? calculationMethod,
    Expression<String>? madhab,
    Expression<int>? dailyQazaGoal,
    Expression<bool>? streaksVisible,
    Expression<bool>? notificationsEnabled,
    Expression<bool>? exactAlarmPermitted,
    Expression<bool>? batteryWhitelistConfirmed,
    Expression<bool>? onboardingComplete,
    Expression<bool>? locationManualOverride,
    Expression<int>? lastGraceModeResetDate,
    Expression<String>? firebaseUid,
    Expression<String>? email,
    Expression<String>? displayName,
    Expression<bool>? isGuest,
    Expression<bool>? hasExistingQaza,
    Expression<bool>? enableAdhanAlerts,
    Expression<bool>? enableQazaReminders,
    Expression<DateTime>? createdAt,
    Expression<bool>? graceModeEnabled,
    Expression<String>? prayerTimesCacheSignature,
    Expression<bool>? prayerGateEnabled,
    Expression<bool>? systemOverlayEnabled,
    Expression<bool>? systemOverlayPermissionGranted,
    Expression<String>? lastGraceBypassed,
    Expression<String>? blockedAppPackages,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (city != null) 'city': city,
      if (country != null) 'country': country,
      if (calculationMethod != null) 'calculation_method': calculationMethod,
      if (madhab != null) 'madhab': madhab,
      if (dailyQazaGoal != null) 'daily_qaza_goal': dailyQazaGoal,
      if (streaksVisible != null) 'streaks_visible': streaksVisible,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (exactAlarmPermitted != null)
        'exact_alarm_permitted': exactAlarmPermitted,
      if (batteryWhitelistConfirmed != null)
        'battery_whitelist_confirmed': batteryWhitelistConfirmed,
      if (onboardingComplete != null) 'onboarding_complete': onboardingComplete,
      if (locationManualOverride != null)
        'location_manual_override': locationManualOverride,
      if (lastGraceModeResetDate != null)
        'last_grace_mode_reset_date': lastGraceModeResetDate,
      if (firebaseUid != null) 'firebase_uid': firebaseUid,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (isGuest != null) 'is_guest': isGuest,
      if (hasExistingQaza != null) 'has_existing_qaza': hasExistingQaza,
      if (enableAdhanAlerts != null) 'enable_adhan_alerts': enableAdhanAlerts,
      if (enableQazaReminders != null)
        'enable_qaza_reminders': enableQazaReminders,
      if (createdAt != null) 'created_at': createdAt,
      if (graceModeEnabled != null) 'grace_mode_enabled': graceModeEnabled,
      if (prayerTimesCacheSignature != null)
        'prayer_times_cache_signature': prayerTimesCacheSignature,
      if (prayerGateEnabled != null) 'prayer_gate_enabled': prayerGateEnabled,
      if (systemOverlayEnabled != null)
        'system_overlay_enabled': systemOverlayEnabled,
      if (systemOverlayPermissionGranted != null)
        'system_overlay_permission_granted': systemOverlayPermissionGranted,
      if (lastGraceBypassed != null) 'last_grace_bypassed': lastGraceBypassed,
      if (blockedAppPackages != null)
        'blocked_app_packages': blockedAppPackages,
    });
  }

  SettingsCompanion copyWith(
      {Value<int>? id,
      Value<String?>? name,
      Value<String>? city,
      Value<String?>? country,
      Value<int>? calculationMethod,
      Value<String>? madhab,
      Value<int>? dailyQazaGoal,
      Value<bool>? streaksVisible,
      Value<bool>? notificationsEnabled,
      Value<bool>? exactAlarmPermitted,
      Value<bool>? batteryWhitelistConfirmed,
      Value<bool>? onboardingComplete,
      Value<bool>? locationManualOverride,
      Value<int?>? lastGraceModeResetDate,
      Value<String?>? firebaseUid,
      Value<String?>? email,
      Value<String?>? displayName,
      Value<bool>? isGuest,
      Value<bool>? hasExistingQaza,
      Value<bool>? enableAdhanAlerts,
      Value<bool>? enableQazaReminders,
      Value<DateTime>? createdAt,
      Value<bool>? graceModeEnabled,
      Value<String?>? prayerTimesCacheSignature,
      Value<bool>? prayerGateEnabled,
      Value<bool>? systemOverlayEnabled,
      Value<bool>? systemOverlayPermissionGranted,
      Value<String?>? lastGraceBypassed,
      Value<String>? blockedAppPackages}) {
    return SettingsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      country: country ?? this.country,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
      dailyQazaGoal: dailyQazaGoal ?? this.dailyQazaGoal,
      streaksVisible: streaksVisible ?? this.streaksVisible,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      exactAlarmPermitted: exactAlarmPermitted ?? this.exactAlarmPermitted,
      batteryWhitelistConfirmed:
          batteryWhitelistConfirmed ?? this.batteryWhitelistConfirmed,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      locationManualOverride:
          locationManualOverride ?? this.locationManualOverride,
      lastGraceModeResetDate:
          lastGraceModeResetDate ?? this.lastGraceModeResetDate,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      isGuest: isGuest ?? this.isGuest,
      hasExistingQaza: hasExistingQaza ?? this.hasExistingQaza,
      enableAdhanAlerts: enableAdhanAlerts ?? this.enableAdhanAlerts,
      enableQazaReminders: enableQazaReminders ?? this.enableQazaReminders,
      createdAt: createdAt ?? this.createdAt,
      graceModeEnabled: graceModeEnabled ?? this.graceModeEnabled,
      prayerTimesCacheSignature:
          prayerTimesCacheSignature ?? this.prayerTimesCacheSignature,
      prayerGateEnabled: prayerGateEnabled ?? this.prayerGateEnabled,
      systemOverlayEnabled: systemOverlayEnabled ?? this.systemOverlayEnabled,
      systemOverlayPermissionGranted:
          systemOverlayPermissionGranted ?? this.systemOverlayPermissionGranted,
      lastGraceBypassed: lastGraceBypassed ?? this.lastGraceBypassed,
      blockedAppPackages: blockedAppPackages ?? this.blockedAppPackages,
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
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (calculationMethod.present) {
      map['calculation_method'] = Variable<int>(calculationMethod.value);
    }
    if (madhab.present) {
      map['madhab'] = Variable<String>(madhab.value);
    }
    if (dailyQazaGoal.present) {
      map['daily_qaza_goal'] = Variable<int>(dailyQazaGoal.value);
    }
    if (streaksVisible.present) {
      map['streaks_visible'] = Variable<bool>(streaksVisible.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (exactAlarmPermitted.present) {
      map['exact_alarm_permitted'] = Variable<bool>(exactAlarmPermitted.value);
    }
    if (batteryWhitelistConfirmed.present) {
      map['battery_whitelist_confirmed'] =
          Variable<bool>(batteryWhitelistConfirmed.value);
    }
    if (onboardingComplete.present) {
      map['onboarding_complete'] = Variable<bool>(onboardingComplete.value);
    }
    if (locationManualOverride.present) {
      map['location_manual_override'] =
          Variable<bool>(locationManualOverride.value);
    }
    if (lastGraceModeResetDate.present) {
      map['last_grace_mode_reset_date'] =
          Variable<int>(lastGraceModeResetDate.value);
    }
    if (firebaseUid.present) {
      map['firebase_uid'] = Variable<String>(firebaseUid.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (isGuest.present) {
      map['is_guest'] = Variable<bool>(isGuest.value);
    }
    if (hasExistingQaza.present) {
      map['has_existing_qaza'] = Variable<bool>(hasExistingQaza.value);
    }
    if (enableAdhanAlerts.present) {
      map['enable_adhan_alerts'] = Variable<bool>(enableAdhanAlerts.value);
    }
    if (enableQazaReminders.present) {
      map['enable_qaza_reminders'] = Variable<bool>(enableQazaReminders.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (graceModeEnabled.present) {
      map['grace_mode_enabled'] = Variable<bool>(graceModeEnabled.value);
    }
    if (prayerTimesCacheSignature.present) {
      map['prayer_times_cache_signature'] =
          Variable<String>(prayerTimesCacheSignature.value);
    }
    if (prayerGateEnabled.present) {
      map['prayer_gate_enabled'] = Variable<bool>(prayerGateEnabled.value);
    }
    if (systemOverlayEnabled.present) {
      map['system_overlay_enabled'] =
          Variable<bool>(systemOverlayEnabled.value);
    }
    if (systemOverlayPermissionGranted.present) {
      map['system_overlay_permission_granted'] =
          Variable<bool>(systemOverlayPermissionGranted.value);
    }
    if (lastGraceBypassed.present) {
      map['last_grace_bypassed'] = Variable<String>(lastGraceBypassed.value);
    }
    if (blockedAppPackages.present) {
      map['blocked_app_packages'] = Variable<String>(blockedAppPackages.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('city: $city, ')
          ..write('country: $country, ')
          ..write('calculationMethod: $calculationMethod, ')
          ..write('madhab: $madhab, ')
          ..write('dailyQazaGoal: $dailyQazaGoal, ')
          ..write('streaksVisible: $streaksVisible, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('exactAlarmPermitted: $exactAlarmPermitted, ')
          ..write('batteryWhitelistConfirmed: $batteryWhitelistConfirmed, ')
          ..write('onboardingComplete: $onboardingComplete, ')
          ..write('locationManualOverride: $locationManualOverride, ')
          ..write('lastGraceModeResetDate: $lastGraceModeResetDate, ')
          ..write('firebaseUid: $firebaseUid, ')
          ..write('email: $email, ')
          ..write('displayName: $displayName, ')
          ..write('isGuest: $isGuest, ')
          ..write('hasExistingQaza: $hasExistingQaza, ')
          ..write('enableAdhanAlerts: $enableAdhanAlerts, ')
          ..write('enableQazaReminders: $enableQazaReminders, ')
          ..write('createdAt: $createdAt, ')
          ..write('graceModeEnabled: $graceModeEnabled, ')
          ..write('prayerTimesCacheSignature: $prayerTimesCacheSignature, ')
          ..write('prayerGateEnabled: $prayerGateEnabled, ')
          ..write('systemOverlayEnabled: $systemOverlayEnabled, ')
          ..write(
              'systemOverlayPermissionGranted: $systemOverlayPermissionGranted, ')
          ..write('lastGraceBypassed: $lastGraceBypassed, ')
          ..write('blockedAppPackages: $blockedAppPackages')
          ..write(')'))
        .toString();
  }
}

class $PrayerTimesTable extends PrayerTimes
    with TableInfo<$PrayerTimesTable, PrayerTime> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerTimesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
      'date', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _fajrMeta = const VerificationMeta('fajr');
  @override
  late final GeneratedColumn<int> fajr = GeneratedColumn<int>(
      'fajr', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dhuhrMeta = const VerificationMeta('dhuhr');
  @override
  late final GeneratedColumn<int> dhuhr = GeneratedColumn<int>(
      'dhuhr', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _asrMeta = const VerificationMeta('asr');
  @override
  late final GeneratedColumn<int> asr = GeneratedColumn<int>(
      'asr', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _maghribMeta =
      const VerificationMeta('maghrib');
  @override
  late final GeneratedColumn<int> maghrib = GeneratedColumn<int>(
      'maghrib', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ishaMeta = const VerificationMeta('isha');
  @override
  late final GeneratedColumn<int> isha = GeneratedColumn<int>(
      'isha', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta =
      const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
      'fetched_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [date, fajr, dhuhr, asr, maghrib, isha, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_times';
  @override
  VerificationContext validateIntegrity(Insertable<PrayerTime> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    }
    if (data.containsKey('fajr')) {
      context.handle(
          _fajrMeta, fajr.isAcceptableOrUnknown(data['fajr']!, _fajrMeta));
    } else if (isInserting) {
      context.missing(_fajrMeta);
    }
    if (data.containsKey('dhuhr')) {
      context.handle(
          _dhuhrMeta, dhuhr.isAcceptableOrUnknown(data['dhuhr']!, _dhuhrMeta));
    } else if (isInserting) {
      context.missing(_dhuhrMeta);
    }
    if (data.containsKey('asr')) {
      context.handle(
          _asrMeta, asr.isAcceptableOrUnknown(data['asr']!, _asrMeta));
    } else if (isInserting) {
      context.missing(_asrMeta);
    }
    if (data.containsKey('maghrib')) {
      context.handle(_maghribMeta,
          maghrib.isAcceptableOrUnknown(data['maghrib']!, _maghribMeta));
    } else if (isInserting) {
      context.missing(_maghribMeta);
    }
    if (data.containsKey('isha')) {
      context.handle(
          _ishaMeta, isha.isAcceptableOrUnknown(data['isha']!, _ishaMeta));
    } else if (isInserting) {
      context.missing(_ishaMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta,
          fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  PrayerTime map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerTime(
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date'])!,
      fajr: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fajr'])!,
      dhuhr: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dhuhr'])!,
      asr: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}asr'])!,
      maghrib: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}maghrib'])!,
      isha: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isha'])!,
      fetchedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $PrayerTimesTable createAlias(String alias) {
    return $PrayerTimesTable(attachedDatabase, alias);
  }
}

class PrayerTime extends DataClass implements Insertable<PrayerTime> {
  final int date;
  final int fajr;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;
  final int fetchedAt;
  const PrayerTime(
      {required this.date,
      required this.fajr,
      required this.dhuhr,
      required this.asr,
      required this.maghrib,
      required this.isha,
      required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<int>(date);
    map['fajr'] = Variable<int>(fajr);
    map['dhuhr'] = Variable<int>(dhuhr);
    map['asr'] = Variable<int>(asr);
    map['maghrib'] = Variable<int>(maghrib);
    map['isha'] = Variable<int>(isha);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  PrayerTimesCompanion toCompanion(bool nullToAbsent) {
    return PrayerTimesCompanion(
      date: Value(date),
      fajr: Value(fajr),
      dhuhr: Value(dhuhr),
      asr: Value(asr),
      maghrib: Value(maghrib),
      isha: Value(isha),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory PrayerTime.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerTime(
      date: serializer.fromJson<int>(json['date']),
      fajr: serializer.fromJson<int>(json['fajr']),
      dhuhr: serializer.fromJson<int>(json['dhuhr']),
      asr: serializer.fromJson<int>(json['asr']),
      maghrib: serializer.fromJson<int>(json['maghrib']),
      isha: serializer.fromJson<int>(json['isha']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<int>(date),
      'fajr': serializer.toJson<int>(fajr),
      'dhuhr': serializer.toJson<int>(dhuhr),
      'asr': serializer.toJson<int>(asr),
      'maghrib': serializer.toJson<int>(maghrib),
      'isha': serializer.toJson<int>(isha),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  PrayerTime copyWith(
          {int? date,
          int? fajr,
          int? dhuhr,
          int? asr,
          int? maghrib,
          int? isha,
          int? fetchedAt}) =>
      PrayerTime(
        date: date ?? this.date,
        fajr: fajr ?? this.fajr,
        dhuhr: dhuhr ?? this.dhuhr,
        asr: asr ?? this.asr,
        maghrib: maghrib ?? this.maghrib,
        isha: isha ?? this.isha,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  PrayerTime copyWithCompanion(PrayerTimesCompanion data) {
    return PrayerTime(
      date: data.date.present ? data.date.value : this.date,
      fajr: data.fajr.present ? data.fajr.value : this.fajr,
      dhuhr: data.dhuhr.present ? data.dhuhr.value : this.dhuhr,
      asr: data.asr.present ? data.asr.value : this.asr,
      maghrib: data.maghrib.present ? data.maghrib.value : this.maghrib,
      isha: data.isha.present ? data.isha.value : this.isha,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerTime(')
          ..write('date: $date, ')
          ..write('fajr: $fajr, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(date, fajr, dhuhr, asr, maghrib, isha, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerTime &&
          other.date == this.date &&
          other.fajr == this.fajr &&
          other.dhuhr == this.dhuhr &&
          other.asr == this.asr &&
          other.maghrib == this.maghrib &&
          other.isha == this.isha &&
          other.fetchedAt == this.fetchedAt);
}

class PrayerTimesCompanion extends UpdateCompanion<PrayerTime> {
  final Value<int> date;
  final Value<int> fajr;
  final Value<int> dhuhr;
  final Value<int> asr;
  final Value<int> maghrib;
  final Value<int> isha;
  final Value<int> fetchedAt;
  const PrayerTimesCompanion({
    this.date = const Value.absent(),
    this.fajr = const Value.absent(),
    this.dhuhr = const Value.absent(),
    this.asr = const Value.absent(),
    this.maghrib = const Value.absent(),
    this.isha = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  PrayerTimesCompanion.insert({
    this.date = const Value.absent(),
    required int fajr,
    required int dhuhr,
    required int asr,
    required int maghrib,
    required int isha,
    required int fetchedAt,
  })  : fajr = Value(fajr),
        dhuhr = Value(dhuhr),
        asr = Value(asr),
        maghrib = Value(maghrib),
        isha = Value(isha),
        fetchedAt = Value(fetchedAt);
  static Insertable<PrayerTime> custom({
    Expression<int>? date,
    Expression<int>? fajr,
    Expression<int>? dhuhr,
    Expression<int>? asr,
    Expression<int>? maghrib,
    Expression<int>? isha,
    Expression<int>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (fajr != null) 'fajr': fajr,
      if (dhuhr != null) 'dhuhr': dhuhr,
      if (asr != null) 'asr': asr,
      if (maghrib != null) 'maghrib': maghrib,
      if (isha != null) 'isha': isha,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  PrayerTimesCompanion copyWith(
      {Value<int>? date,
      Value<int>? fajr,
      Value<int>? dhuhr,
      Value<int>? asr,
      Value<int>? maghrib,
      Value<int>? isha,
      Value<int>? fetchedAt}) {
    return PrayerTimesCompanion(
      date: date ?? this.date,
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (fajr.present) {
      map['fajr'] = Variable<int>(fajr.value);
    }
    if (dhuhr.present) {
      map['dhuhr'] = Variable<int>(dhuhr.value);
    }
    if (asr.present) {
      map['asr'] = Variable<int>(asr.value);
    }
    if (maghrib.present) {
      map['maghrib'] = Variable<int>(maghrib.value);
    }
    if (isha.present) {
      map['isha'] = Variable<int>(isha.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerTimesCompanion(')
          ..write('date: $date, ')
          ..write('fajr: $fajr, ')
          ..write('dhuhr: $dhuhr, ')
          ..write('asr: $asr, ')
          ..write('maghrib: $maghrib, ')
          ..write('isha: $isha, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $AdhanPreferencesTableTable extends AdhanPreferencesTable
    with TableInfo<$AdhanPreferencesTableTable, AdhanPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdhanPreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _prayerNameMeta =
      const VerificationMeta('prayerName');
  @override
  late final GeneratedColumn<String> prayerName = GeneratedColumn<String>(
      'prayer_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _adhanEnabledMeta =
      const VerificationMeta('adhanEnabled');
  @override
  late final GeneratedColumn<bool> adhanEnabled = GeneratedColumn<bool>(
      'adhan_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("adhan_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _audioVariantMeta =
      const VerificationMeta('audioVariant');
  @override
  late final GeneratedColumn<String> audioVariant = GeneratedColumn<String>(
      'audio_variant', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('standard'));
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
      'volume', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _snoozeDurationMinutesMeta =
      const VerificationMeta('snoozeDurationMinutes');
  @override
  late final GeneratedColumn<int> snoozeDurationMinutes = GeneratedColumn<int>(
      'snooze_duration_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(5));
  static const VerificationMeta _maxSnoozeCountMeta =
      const VerificationMeta('maxSnoozeCount');
  @override
  late final GeneratedColumn<int> maxSnoozeCount = GeneratedColumn<int>(
      'max_snooze_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(2));
  static const VerificationMeta _preReminderMinutesMeta =
      const VerificationMeta('preReminderMinutes');
  @override
  late final GeneratedColumn<int> preReminderMinutes = GeneratedColumn<int>(
      'pre_reminder_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(10));
  static const VerificationMeta _vibrateEnabledMeta =
      const VerificationMeta('vibrateEnabled');
  @override
  late final GeneratedColumn<bool> vibrateEnabled = GeneratedColumn<bool>(
      'vibrate_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("vibrate_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        prayerName,
        adhanEnabled,
        audioVariant,
        volume,
        snoozeDurationMinutes,
        maxSnoozeCount,
        preReminderMinutes,
        vibrateEnabled
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adhan_preferences_table';
  @override
  VerificationContext validateIntegrity(Insertable<AdhanPreferenceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('prayer_name')) {
      context.handle(
          _prayerNameMeta,
          prayerName.isAcceptableOrUnknown(
              data['prayer_name']!, _prayerNameMeta));
    } else if (isInserting) {
      context.missing(_prayerNameMeta);
    }
    if (data.containsKey('adhan_enabled')) {
      context.handle(
          _adhanEnabledMeta,
          adhanEnabled.isAcceptableOrUnknown(
              data['adhan_enabled']!, _adhanEnabledMeta));
    }
    if (data.containsKey('audio_variant')) {
      context.handle(
          _audioVariantMeta,
          audioVariant.isAcceptableOrUnknown(
              data['audio_variant']!, _audioVariantMeta));
    }
    if (data.containsKey('volume')) {
      context.handle(_volumeMeta,
          volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta));
    }
    if (data.containsKey('snooze_duration_minutes')) {
      context.handle(
          _snoozeDurationMinutesMeta,
          snoozeDurationMinutes.isAcceptableOrUnknown(
              data['snooze_duration_minutes']!, _snoozeDurationMinutesMeta));
    }
    if (data.containsKey('max_snooze_count')) {
      context.handle(
          _maxSnoozeCountMeta,
          maxSnoozeCount.isAcceptableOrUnknown(
              data['max_snooze_count']!, _maxSnoozeCountMeta));
    }
    if (data.containsKey('pre_reminder_minutes')) {
      context.handle(
          _preReminderMinutesMeta,
          preReminderMinutes.isAcceptableOrUnknown(
              data['pre_reminder_minutes']!, _preReminderMinutesMeta));
    }
    if (data.containsKey('vibrate_enabled')) {
      context.handle(
          _vibrateEnabledMeta,
          vibrateEnabled.isAcceptableOrUnknown(
              data['vibrate_enabled']!, _vibrateEnabledMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {prayerName};
  @override
  AdhanPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdhanPreferenceRow(
      prayerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}prayer_name'])!,
      adhanEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}adhan_enabled'])!,
      audioVariant: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audio_variant'])!,
      volume: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}volume'])!,
      snoozeDurationMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}snooze_duration_minutes'])!,
      maxSnoozeCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_snooze_count'])!,
      preReminderMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}pre_reminder_minutes'])!,
      vibrateEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}vibrate_enabled'])!,
    );
  }

  @override
  $AdhanPreferencesTableTable createAlias(String alias) {
    return $AdhanPreferencesTableTable(attachedDatabase, alias);
  }
}

class AdhanPreferenceRow extends DataClass
    implements Insertable<AdhanPreferenceRow> {
  final String prayerName;
  final bool adhanEnabled;
  final String audioVariant;
  final double volume;
  final int snoozeDurationMinutes;
  final int maxSnoozeCount;
  final int preReminderMinutes;
  final bool vibrateEnabled;
  const AdhanPreferenceRow(
      {required this.prayerName,
      required this.adhanEnabled,
      required this.audioVariant,
      required this.volume,
      required this.snoozeDurationMinutes,
      required this.maxSnoozeCount,
      required this.preReminderMinutes,
      required this.vibrateEnabled});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['prayer_name'] = Variable<String>(prayerName);
    map['adhan_enabled'] = Variable<bool>(adhanEnabled);
    map['audio_variant'] = Variable<String>(audioVariant);
    map['volume'] = Variable<double>(volume);
    map['snooze_duration_minutes'] = Variable<int>(snoozeDurationMinutes);
    map['max_snooze_count'] = Variable<int>(maxSnoozeCount);
    map['pre_reminder_minutes'] = Variable<int>(preReminderMinutes);
    map['vibrate_enabled'] = Variable<bool>(vibrateEnabled);
    return map;
  }

  AdhanPreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return AdhanPreferencesTableCompanion(
      prayerName: Value(prayerName),
      adhanEnabled: Value(adhanEnabled),
      audioVariant: Value(audioVariant),
      volume: Value(volume),
      snoozeDurationMinutes: Value(snoozeDurationMinutes),
      maxSnoozeCount: Value(maxSnoozeCount),
      preReminderMinutes: Value(preReminderMinutes),
      vibrateEnabled: Value(vibrateEnabled),
    );
  }

  factory AdhanPreferenceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdhanPreferenceRow(
      prayerName: serializer.fromJson<String>(json['prayerName']),
      adhanEnabled: serializer.fromJson<bool>(json['adhanEnabled']),
      audioVariant: serializer.fromJson<String>(json['audioVariant']),
      volume: serializer.fromJson<double>(json['volume']),
      snoozeDurationMinutes:
          serializer.fromJson<int>(json['snoozeDurationMinutes']),
      maxSnoozeCount: serializer.fromJson<int>(json['maxSnoozeCount']),
      preReminderMinutes: serializer.fromJson<int>(json['preReminderMinutes']),
      vibrateEnabled: serializer.fromJson<bool>(json['vibrateEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'prayerName': serializer.toJson<String>(prayerName),
      'adhanEnabled': serializer.toJson<bool>(adhanEnabled),
      'audioVariant': serializer.toJson<String>(audioVariant),
      'volume': serializer.toJson<double>(volume),
      'snoozeDurationMinutes': serializer.toJson<int>(snoozeDurationMinutes),
      'maxSnoozeCount': serializer.toJson<int>(maxSnoozeCount),
      'preReminderMinutes': serializer.toJson<int>(preReminderMinutes),
      'vibrateEnabled': serializer.toJson<bool>(vibrateEnabled),
    };
  }

  AdhanPreferenceRow copyWith(
          {String? prayerName,
          bool? adhanEnabled,
          String? audioVariant,
          double? volume,
          int? snoozeDurationMinutes,
          int? maxSnoozeCount,
          int? preReminderMinutes,
          bool? vibrateEnabled}) =>
      AdhanPreferenceRow(
        prayerName: prayerName ?? this.prayerName,
        adhanEnabled: adhanEnabled ?? this.adhanEnabled,
        audioVariant: audioVariant ?? this.audioVariant,
        volume: volume ?? this.volume,
        snoozeDurationMinutes:
            snoozeDurationMinutes ?? this.snoozeDurationMinutes,
        maxSnoozeCount: maxSnoozeCount ?? this.maxSnoozeCount,
        preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
        vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      );
  AdhanPreferenceRow copyWithCompanion(AdhanPreferencesTableCompanion data) {
    return AdhanPreferenceRow(
      prayerName:
          data.prayerName.present ? data.prayerName.value : this.prayerName,
      adhanEnabled: data.adhanEnabled.present
          ? data.adhanEnabled.value
          : this.adhanEnabled,
      audioVariant: data.audioVariant.present
          ? data.audioVariant.value
          : this.audioVariant,
      volume: data.volume.present ? data.volume.value : this.volume,
      snoozeDurationMinutes: data.snoozeDurationMinutes.present
          ? data.snoozeDurationMinutes.value
          : this.snoozeDurationMinutes,
      maxSnoozeCount: data.maxSnoozeCount.present
          ? data.maxSnoozeCount.value
          : this.maxSnoozeCount,
      preReminderMinutes: data.preReminderMinutes.present
          ? data.preReminderMinutes.value
          : this.preReminderMinutes,
      vibrateEnabled: data.vibrateEnabled.present
          ? data.vibrateEnabled.value
          : this.vibrateEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdhanPreferenceRow(')
          ..write('prayerName: $prayerName, ')
          ..write('adhanEnabled: $adhanEnabled, ')
          ..write('audioVariant: $audioVariant, ')
          ..write('volume: $volume, ')
          ..write('snoozeDurationMinutes: $snoozeDurationMinutes, ')
          ..write('maxSnoozeCount: $maxSnoozeCount, ')
          ..write('preReminderMinutes: $preReminderMinutes, ')
          ..write('vibrateEnabled: $vibrateEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      prayerName,
      adhanEnabled,
      audioVariant,
      volume,
      snoozeDurationMinutes,
      maxSnoozeCount,
      preReminderMinutes,
      vibrateEnabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdhanPreferenceRow &&
          other.prayerName == this.prayerName &&
          other.adhanEnabled == this.adhanEnabled &&
          other.audioVariant == this.audioVariant &&
          other.volume == this.volume &&
          other.snoozeDurationMinutes == this.snoozeDurationMinutes &&
          other.maxSnoozeCount == this.maxSnoozeCount &&
          other.preReminderMinutes == this.preReminderMinutes &&
          other.vibrateEnabled == this.vibrateEnabled);
}

class AdhanPreferencesTableCompanion
    extends UpdateCompanion<AdhanPreferenceRow> {
  final Value<String> prayerName;
  final Value<bool> adhanEnabled;
  final Value<String> audioVariant;
  final Value<double> volume;
  final Value<int> snoozeDurationMinutes;
  final Value<int> maxSnoozeCount;
  final Value<int> preReminderMinutes;
  final Value<bool> vibrateEnabled;
  final Value<int> rowid;
  const AdhanPreferencesTableCompanion({
    this.prayerName = const Value.absent(),
    this.adhanEnabled = const Value.absent(),
    this.audioVariant = const Value.absent(),
    this.volume = const Value.absent(),
    this.snoozeDurationMinutes = const Value.absent(),
    this.maxSnoozeCount = const Value.absent(),
    this.preReminderMinutes = const Value.absent(),
    this.vibrateEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdhanPreferencesTableCompanion.insert({
    required String prayerName,
    this.adhanEnabled = const Value.absent(),
    this.audioVariant = const Value.absent(),
    this.volume = const Value.absent(),
    this.snoozeDurationMinutes = const Value.absent(),
    this.maxSnoozeCount = const Value.absent(),
    this.preReminderMinutes = const Value.absent(),
    this.vibrateEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : prayerName = Value(prayerName);
  static Insertable<AdhanPreferenceRow> custom({
    Expression<String>? prayerName,
    Expression<bool>? adhanEnabled,
    Expression<String>? audioVariant,
    Expression<double>? volume,
    Expression<int>? snoozeDurationMinutes,
    Expression<int>? maxSnoozeCount,
    Expression<int>? preReminderMinutes,
    Expression<bool>? vibrateEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (prayerName != null) 'prayer_name': prayerName,
      if (adhanEnabled != null) 'adhan_enabled': adhanEnabled,
      if (audioVariant != null) 'audio_variant': audioVariant,
      if (volume != null) 'volume': volume,
      if (snoozeDurationMinutes != null)
        'snooze_duration_minutes': snoozeDurationMinutes,
      if (maxSnoozeCount != null) 'max_snooze_count': maxSnoozeCount,
      if (preReminderMinutes != null)
        'pre_reminder_minutes': preReminderMinutes,
      if (vibrateEnabled != null) 'vibrate_enabled': vibrateEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdhanPreferencesTableCompanion copyWith(
      {Value<String>? prayerName,
      Value<bool>? adhanEnabled,
      Value<String>? audioVariant,
      Value<double>? volume,
      Value<int>? snoozeDurationMinutes,
      Value<int>? maxSnoozeCount,
      Value<int>? preReminderMinutes,
      Value<bool>? vibrateEnabled,
      Value<int>? rowid}) {
    return AdhanPreferencesTableCompanion(
      prayerName: prayerName ?? this.prayerName,
      adhanEnabled: adhanEnabled ?? this.adhanEnabled,
      audioVariant: audioVariant ?? this.audioVariant,
      volume: volume ?? this.volume,
      snoozeDurationMinutes:
          snoozeDurationMinutes ?? this.snoozeDurationMinutes,
      maxSnoozeCount: maxSnoozeCount ?? this.maxSnoozeCount,
      preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (prayerName.present) {
      map['prayer_name'] = Variable<String>(prayerName.value);
    }
    if (adhanEnabled.present) {
      map['adhan_enabled'] = Variable<bool>(adhanEnabled.value);
    }
    if (audioVariant.present) {
      map['audio_variant'] = Variable<String>(audioVariant.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (snoozeDurationMinutes.present) {
      map['snooze_duration_minutes'] =
          Variable<int>(snoozeDurationMinutes.value);
    }
    if (maxSnoozeCount.present) {
      map['max_snooze_count'] = Variable<int>(maxSnoozeCount.value);
    }
    if (preReminderMinutes.present) {
      map['pre_reminder_minutes'] = Variable<int>(preReminderMinutes.value);
    }
    if (vibrateEnabled.present) {
      map['vibrate_enabled'] = Variable<bool>(vibrateEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdhanPreferencesTableCompanion(')
          ..write('prayerName: $prayerName, ')
          ..write('adhanEnabled: $adhanEnabled, ')
          ..write('audioVariant: $audioVariant, ')
          ..write('volume: $volume, ')
          ..write('snoozeDurationMinutes: $snoozeDurationMinutes, ')
          ..write('maxSnoozeCount: $maxSnoozeCount, ')
          ..write('preReminderMinutes: $preReminderMinutes, ')
          ..write('vibrateEnabled: $vibrateEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PrayersTable prayers = $PrayersTable(this);
  late final $QazaQueueTable qazaQueue = $QazaQueueTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $PrayerTimesTable prayerTimes = $PrayerTimesTable(this);
  late final $AdhanPreferencesTableTable adhanPreferencesTable =
      $AdhanPreferencesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [prayers, qazaQueue, settings, prayerTimes, adhanPreferencesTable];
}

typedef $$PrayersTableCreateCompanionBuilder = PrayersCompanion Function({
  Value<int> id,
  required String prayerName,
  required int date,
  required String status,
  Value<int?> loggedAt,
  required String method,
  Value<bool> isMutable,
  Value<int?> correctionDeadline,
});
typedef $$PrayersTableUpdateCompanionBuilder = PrayersCompanion Function({
  Value<int> id,
  Value<String> prayerName,
  Value<int> date,
  Value<String> status,
  Value<int?> loggedAt,
  Value<String> method,
  Value<bool> isMutable,
  Value<int?> correctionDeadline,
});

class $$PrayersTableFilterComposer
    extends Composer<_$AppDatabase, $PrayersTable> {
  $$PrayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMutable => $composableBuilder(
      column: $table.isMutable, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctionDeadline => $composableBuilder(
      column: $table.correctionDeadline,
      builder: (column) => ColumnFilters(column));
}

class $$PrayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayersTable> {
  $$PrayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMutable => $composableBuilder(
      column: $table.isMutable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctionDeadline => $composableBuilder(
      column: $table.correctionDeadline,
      builder: (column) => ColumnOrderings(column));
}

class $$PrayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayersTable> {
  $$PrayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => column);

  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<bool> get isMutable =>
      $composableBuilder(column: $table.isMutable, builder: (column) => column);

  GeneratedColumn<int> get correctionDeadline => $composableBuilder(
      column: $table.correctionDeadline, builder: (column) => column);
}

class $$PrayersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PrayersTable,
    Prayer,
    $$PrayersTableFilterComposer,
    $$PrayersTableOrderingComposer,
    $$PrayersTableAnnotationComposer,
    $$PrayersTableCreateCompanionBuilder,
    $$PrayersTableUpdateCompanionBuilder,
    (Prayer, BaseReferences<_$AppDatabase, $PrayersTable, Prayer>),
    Prayer,
    PrefetchHooks Function()> {
  $$PrayersTableTableManager(_$AppDatabase db, $PrayersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> prayerName = const Value.absent(),
            Value<int> date = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> loggedAt = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<bool> isMutable = const Value.absent(),
            Value<int?> correctionDeadline = const Value.absent(),
          }) =>
              PrayersCompanion(
            id: id,
            prayerName: prayerName,
            date: date,
            status: status,
            loggedAt: loggedAt,
            method: method,
            isMutable: isMutable,
            correctionDeadline: correctionDeadline,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String prayerName,
            required int date,
            required String status,
            Value<int?> loggedAt = const Value.absent(),
            required String method,
            Value<bool> isMutable = const Value.absent(),
            Value<int?> correctionDeadline = const Value.absent(),
          }) =>
              PrayersCompanion.insert(
            id: id,
            prayerName: prayerName,
            date: date,
            status: status,
            loggedAt: loggedAt,
            method: method,
            isMutable: isMutable,
            correctionDeadline: correctionDeadline,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PrayersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PrayersTable,
    Prayer,
    $$PrayersTableFilterComposer,
    $$PrayersTableOrderingComposer,
    $$PrayersTableAnnotationComposer,
    $$PrayersTableCreateCompanionBuilder,
    $$PrayersTableUpdateCompanionBuilder,
    (Prayer, BaseReferences<_$AppDatabase, $PrayersTable, Prayer>),
    Prayer,
    PrefetchHooks Function()>;
typedef $$QazaQueueTableCreateCompanionBuilder = QazaQueueCompanion Function({
  Value<int> id,
  required String prayerName,
  required int missedDate,
  required String status,
  Value<int?> assignedDate,
  Value<int?> completedDate,
});
typedef $$QazaQueueTableUpdateCompanionBuilder = QazaQueueCompanion Function({
  Value<int> id,
  Value<String> prayerName,
  Value<int> missedDate,
  Value<String> status,
  Value<int?> assignedDate,
  Value<int?> completedDate,
});

class $$QazaQueueTableFilterComposer
    extends Composer<_$AppDatabase, $QazaQueueTable> {
  $$QazaQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get missedDate => $composableBuilder(
      column: $table.missedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get assignedDate => $composableBuilder(
      column: $table.assignedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get completedDate => $composableBuilder(
      column: $table.completedDate, builder: (column) => ColumnFilters(column));
}

class $$QazaQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $QazaQueueTable> {
  $$QazaQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get missedDate => $composableBuilder(
      column: $table.missedDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get assignedDate => $composableBuilder(
      column: $table.assignedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get completedDate => $composableBuilder(
      column: $table.completedDate,
      builder: (column) => ColumnOrderings(column));
}

class $$QazaQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $QazaQueueTable> {
  $$QazaQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => column);

  GeneratedColumn<int> get missedDate => $composableBuilder(
      column: $table.missedDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get assignedDate => $composableBuilder(
      column: $table.assignedDate, builder: (column) => column);

  GeneratedColumn<int> get completedDate => $composableBuilder(
      column: $table.completedDate, builder: (column) => column);
}

class $$QazaQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $QazaQueueTable,
    QazaQueueData,
    $$QazaQueueTableFilterComposer,
    $$QazaQueueTableOrderingComposer,
    $$QazaQueueTableAnnotationComposer,
    $$QazaQueueTableCreateCompanionBuilder,
    $$QazaQueueTableUpdateCompanionBuilder,
    (
      QazaQueueData,
      BaseReferences<_$AppDatabase, $QazaQueueTable, QazaQueueData>
    ),
    QazaQueueData,
    PrefetchHooks Function()> {
  $$QazaQueueTableTableManager(_$AppDatabase db, $QazaQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QazaQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QazaQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QazaQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> prayerName = const Value.absent(),
            Value<int> missedDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> assignedDate = const Value.absent(),
            Value<int?> completedDate = const Value.absent(),
          }) =>
              QazaQueueCompanion(
            id: id,
            prayerName: prayerName,
            missedDate: missedDate,
            status: status,
            assignedDate: assignedDate,
            completedDate: completedDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String prayerName,
            required int missedDate,
            required String status,
            Value<int?> assignedDate = const Value.absent(),
            Value<int?> completedDate = const Value.absent(),
          }) =>
              QazaQueueCompanion.insert(
            id: id,
            prayerName: prayerName,
            missedDate: missedDate,
            status: status,
            assignedDate: assignedDate,
            completedDate: completedDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$QazaQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $QazaQueueTable,
    QazaQueueData,
    $$QazaQueueTableFilterComposer,
    $$QazaQueueTableOrderingComposer,
    $$QazaQueueTableAnnotationComposer,
    $$QazaQueueTableCreateCompanionBuilder,
    $$QazaQueueTableUpdateCompanionBuilder,
    (
      QazaQueueData,
      BaseReferences<_$AppDatabase, $QazaQueueTable, QazaQueueData>
    ),
    QazaQueueData,
    PrefetchHooks Function()>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<String?> name,
  Value<String> city,
  Value<String?> country,
  Value<int> calculationMethod,
  Value<String> madhab,
  Value<int> dailyQazaGoal,
  Value<bool> streaksVisible,
  Value<bool> notificationsEnabled,
  Value<bool> exactAlarmPermitted,
  Value<bool> batteryWhitelistConfirmed,
  Value<bool> onboardingComplete,
  Value<bool> locationManualOverride,
  Value<int?> lastGraceModeResetDate,
  Value<String?> firebaseUid,
  Value<String?> email,
  Value<String?> displayName,
  Value<bool> isGuest,
  Value<bool> hasExistingQaza,
  Value<bool> enableAdhanAlerts,
  Value<bool> enableQazaReminders,
  Value<DateTime> createdAt,
  Value<bool> graceModeEnabled,
  Value<String?> prayerTimesCacheSignature,
  Value<bool> prayerGateEnabled,
  Value<bool> systemOverlayEnabled,
  Value<bool> systemOverlayPermissionGranted,
  Value<String?> lastGraceBypassed,
  Value<String> blockedAppPackages,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<String?> name,
  Value<String> city,
  Value<String?> country,
  Value<int> calculationMethod,
  Value<String> madhab,
  Value<int> dailyQazaGoal,
  Value<bool> streaksVisible,
  Value<bool> notificationsEnabled,
  Value<bool> exactAlarmPermitted,
  Value<bool> batteryWhitelistConfirmed,
  Value<bool> onboardingComplete,
  Value<bool> locationManualOverride,
  Value<int?> lastGraceModeResetDate,
  Value<String?> firebaseUid,
  Value<String?> email,
  Value<String?> displayName,
  Value<bool> isGuest,
  Value<bool> hasExistingQaza,
  Value<bool> enableAdhanAlerts,
  Value<bool> enableQazaReminders,
  Value<DateTime> createdAt,
  Value<bool> graceModeEnabled,
  Value<String?> prayerTimesCacheSignature,
  Value<bool> prayerGateEnabled,
  Value<bool> systemOverlayEnabled,
  Value<bool> systemOverlayPermissionGranted,
  Value<String?> lastGraceBypassed,
  Value<String> blockedAppPackages,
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
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get calculationMethod => $composableBuilder(
      column: $table.calculationMethod,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get madhab => $composableBuilder(
      column: $table.madhab, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyQazaGoal => $composableBuilder(
      column: $table.dailyQazaGoal, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get streaksVisible => $composableBuilder(
      column: $table.streaksVisible,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get exactAlarmPermitted => $composableBuilder(
      column: $table.exactAlarmPermitted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get batteryWhitelistConfirmed => $composableBuilder(
      column: $table.batteryWhitelistConfirmed,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingComplete => $composableBuilder(
      column: $table.onboardingComplete,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get locationManualOverride => $composableBuilder(
      column: $table.locationManualOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastGraceModeResetDate => $composableBuilder(
      column: $table.lastGraceModeResetDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firebaseUid => $composableBuilder(
      column: $table.firebaseUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasExistingQaza => $composableBuilder(
      column: $table.hasExistingQaza,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enableAdhanAlerts => $composableBuilder(
      column: $table.enableAdhanAlerts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enableQazaReminders => $composableBuilder(
      column: $table.enableQazaReminders,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get graceModeEnabled => $composableBuilder(
      column: $table.graceModeEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get prayerTimesCacheSignature => $composableBuilder(
      column: $table.prayerTimesCacheSignature,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get prayerGateEnabled => $composableBuilder(
      column: $table.prayerGateEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get systemOverlayEnabled => $composableBuilder(
      column: $table.systemOverlayEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get systemOverlayPermissionGranted => $composableBuilder(
      column: $table.systemOverlayPermissionGranted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastGraceBypassed => $composableBuilder(
      column: $table.lastGraceBypassed,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get blockedAppPackages => $composableBuilder(
      column: $table.blockedAppPackages,
      builder: (column) => ColumnFilters(column));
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
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country => $composableBuilder(
      column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get calculationMethod => $composableBuilder(
      column: $table.calculationMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get madhab => $composableBuilder(
      column: $table.madhab, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyQazaGoal => $composableBuilder(
      column: $table.dailyQazaGoal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get streaksVisible => $composableBuilder(
      column: $table.streaksVisible,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get exactAlarmPermitted => $composableBuilder(
      column: $table.exactAlarmPermitted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get batteryWhitelistConfirmed => $composableBuilder(
      column: $table.batteryWhitelistConfirmed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingComplete => $composableBuilder(
      column: $table.onboardingComplete,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get locationManualOverride => $composableBuilder(
      column: $table.locationManualOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastGraceModeResetDate => $composableBuilder(
      column: $table.lastGraceModeResetDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firebaseUid => $composableBuilder(
      column: $table.firebaseUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGuest => $composableBuilder(
      column: $table.isGuest, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasExistingQaza => $composableBuilder(
      column: $table.hasExistingQaza,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enableAdhanAlerts => $composableBuilder(
      column: $table.enableAdhanAlerts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enableQazaReminders => $composableBuilder(
      column: $table.enableQazaReminders,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get graceModeEnabled => $composableBuilder(
      column: $table.graceModeEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get prayerTimesCacheSignature => $composableBuilder(
      column: $table.prayerTimesCacheSignature,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get prayerGateEnabled => $composableBuilder(
      column: $table.prayerGateEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get systemOverlayEnabled => $composableBuilder(
      column: $table.systemOverlayEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get systemOverlayPermissionGranted =>
      $composableBuilder(
          column: $table.systemOverlayPermissionGranted,
          builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastGraceBypassed => $composableBuilder(
      column: $table.lastGraceBypassed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get blockedAppPackages => $composableBuilder(
      column: $table.blockedAppPackages,
      builder: (column) => ColumnOrderings(column));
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get calculationMethod => $composableBuilder(
      column: $table.calculationMethod, builder: (column) => column);

  GeneratedColumn<String> get madhab =>
      $composableBuilder(column: $table.madhab, builder: (column) => column);

  GeneratedColumn<int> get dailyQazaGoal => $composableBuilder(
      column: $table.dailyQazaGoal, builder: (column) => column);

  GeneratedColumn<bool> get streaksVisible => $composableBuilder(
      column: $table.streaksVisible, builder: (column) => column);

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
      column: $table.notificationsEnabled, builder: (column) => column);

  GeneratedColumn<bool> get exactAlarmPermitted => $composableBuilder(
      column: $table.exactAlarmPermitted, builder: (column) => column);

  GeneratedColumn<bool> get batteryWhitelistConfirmed => $composableBuilder(
      column: $table.batteryWhitelistConfirmed, builder: (column) => column);

  GeneratedColumn<bool> get onboardingComplete => $composableBuilder(
      column: $table.onboardingComplete, builder: (column) => column);

  GeneratedColumn<bool> get locationManualOverride => $composableBuilder(
      column: $table.locationManualOverride, builder: (column) => column);

  GeneratedColumn<int> get lastGraceModeResetDate => $composableBuilder(
      column: $table.lastGraceModeResetDate, builder: (column) => column);

  GeneratedColumn<String> get firebaseUid => $composableBuilder(
      column: $table.firebaseUid, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<bool> get isGuest =>
      $composableBuilder(column: $table.isGuest, builder: (column) => column);

  GeneratedColumn<bool> get hasExistingQaza => $composableBuilder(
      column: $table.hasExistingQaza, builder: (column) => column);

  GeneratedColumn<bool> get enableAdhanAlerts => $composableBuilder(
      column: $table.enableAdhanAlerts, builder: (column) => column);

  GeneratedColumn<bool> get enableQazaReminders => $composableBuilder(
      column: $table.enableQazaReminders, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get graceModeEnabled => $composableBuilder(
      column: $table.graceModeEnabled, builder: (column) => column);

  GeneratedColumn<String> get prayerTimesCacheSignature => $composableBuilder(
      column: $table.prayerTimesCacheSignature, builder: (column) => column);

  GeneratedColumn<bool> get prayerGateEnabled => $composableBuilder(
      column: $table.prayerGateEnabled, builder: (column) => column);

  GeneratedColumn<bool> get systemOverlayEnabled => $composableBuilder(
      column: $table.systemOverlayEnabled, builder: (column) => column);

  GeneratedColumn<bool> get systemOverlayPermissionGranted =>
      $composableBuilder(
          column: $table.systemOverlayPermissionGranted,
          builder: (column) => column);

  GeneratedColumn<String> get lastGraceBypassed => $composableBuilder(
      column: $table.lastGraceBypassed, builder: (column) => column);

  GeneratedColumn<String> get blockedAppPackages => $composableBuilder(
      column: $table.blockedAppPackages, builder: (column) => column);
}

class $$SettingsTableTableManager extends RootTableManager<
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
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String> city = const Value.absent(),
            Value<String?> country = const Value.absent(),
            Value<int> calculationMethod = const Value.absent(),
            Value<String> madhab = const Value.absent(),
            Value<int> dailyQazaGoal = const Value.absent(),
            Value<bool> streaksVisible = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> exactAlarmPermitted = const Value.absent(),
            Value<bool> batteryWhitelistConfirmed = const Value.absent(),
            Value<bool> onboardingComplete = const Value.absent(),
            Value<bool> locationManualOverride = const Value.absent(),
            Value<int?> lastGraceModeResetDate = const Value.absent(),
            Value<String?> firebaseUid = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<bool> hasExistingQaza = const Value.absent(),
            Value<bool> enableAdhanAlerts = const Value.absent(),
            Value<bool> enableQazaReminders = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> graceModeEnabled = const Value.absent(),
            Value<String?> prayerTimesCacheSignature = const Value.absent(),
            Value<bool> prayerGateEnabled = const Value.absent(),
            Value<bool> systemOverlayEnabled = const Value.absent(),
            Value<bool> systemOverlayPermissionGranted = const Value.absent(),
            Value<String?> lastGraceBypassed = const Value.absent(),
            Value<String> blockedAppPackages = const Value.absent(),
          }) =>
              SettingsCompanion(
            id: id,
            name: name,
            city: city,
            country: country,
            calculationMethod: calculationMethod,
            madhab: madhab,
            dailyQazaGoal: dailyQazaGoal,
            streaksVisible: streaksVisible,
            notificationsEnabled: notificationsEnabled,
            exactAlarmPermitted: exactAlarmPermitted,
            batteryWhitelistConfirmed: batteryWhitelistConfirmed,
            onboardingComplete: onboardingComplete,
            locationManualOverride: locationManualOverride,
            lastGraceModeResetDate: lastGraceModeResetDate,
            firebaseUid: firebaseUid,
            email: email,
            displayName: displayName,
            isGuest: isGuest,
            hasExistingQaza: hasExistingQaza,
            enableAdhanAlerts: enableAdhanAlerts,
            enableQazaReminders: enableQazaReminders,
            createdAt: createdAt,
            graceModeEnabled: graceModeEnabled,
            prayerTimesCacheSignature: prayerTimesCacheSignature,
            prayerGateEnabled: prayerGateEnabled,
            systemOverlayEnabled: systemOverlayEnabled,
            systemOverlayPermissionGranted: systemOverlayPermissionGranted,
            lastGraceBypassed: lastGraceBypassed,
            blockedAppPackages: blockedAppPackages,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String> city = const Value.absent(),
            Value<String?> country = const Value.absent(),
            Value<int> calculationMethod = const Value.absent(),
            Value<String> madhab = const Value.absent(),
            Value<int> dailyQazaGoal = const Value.absent(),
            Value<bool> streaksVisible = const Value.absent(),
            Value<bool> notificationsEnabled = const Value.absent(),
            Value<bool> exactAlarmPermitted = const Value.absent(),
            Value<bool> batteryWhitelistConfirmed = const Value.absent(),
            Value<bool> onboardingComplete = const Value.absent(),
            Value<bool> locationManualOverride = const Value.absent(),
            Value<int?> lastGraceModeResetDate = const Value.absent(),
            Value<String?> firebaseUid = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> displayName = const Value.absent(),
            Value<bool> isGuest = const Value.absent(),
            Value<bool> hasExistingQaza = const Value.absent(),
            Value<bool> enableAdhanAlerts = const Value.absent(),
            Value<bool> enableQazaReminders = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> graceModeEnabled = const Value.absent(),
            Value<String?> prayerTimesCacheSignature = const Value.absent(),
            Value<bool> prayerGateEnabled = const Value.absent(),
            Value<bool> systemOverlayEnabled = const Value.absent(),
            Value<bool> systemOverlayPermissionGranted = const Value.absent(),
            Value<String?> lastGraceBypassed = const Value.absent(),
            Value<String> blockedAppPackages = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            id: id,
            name: name,
            city: city,
            country: country,
            calculationMethod: calculationMethod,
            madhab: madhab,
            dailyQazaGoal: dailyQazaGoal,
            streaksVisible: streaksVisible,
            notificationsEnabled: notificationsEnabled,
            exactAlarmPermitted: exactAlarmPermitted,
            batteryWhitelistConfirmed: batteryWhitelistConfirmed,
            onboardingComplete: onboardingComplete,
            locationManualOverride: locationManualOverride,
            lastGraceModeResetDate: lastGraceModeResetDate,
            firebaseUid: firebaseUid,
            email: email,
            displayName: displayName,
            isGuest: isGuest,
            hasExistingQaza: hasExistingQaza,
            enableAdhanAlerts: enableAdhanAlerts,
            enableQazaReminders: enableQazaReminders,
            createdAt: createdAt,
            graceModeEnabled: graceModeEnabled,
            prayerTimesCacheSignature: prayerTimesCacheSignature,
            prayerGateEnabled: prayerGateEnabled,
            systemOverlayEnabled: systemOverlayEnabled,
            systemOverlayPermissionGranted: systemOverlayPermissionGranted,
            lastGraceBypassed: lastGraceBypassed,
            blockedAppPackages: blockedAppPackages,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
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
    PrefetchHooks Function()>;
typedef $$PrayerTimesTableCreateCompanionBuilder = PrayerTimesCompanion
    Function({
  Value<int> date,
  required int fajr,
  required int dhuhr,
  required int asr,
  required int maghrib,
  required int isha,
  required int fetchedAt,
});
typedef $$PrayerTimesTableUpdateCompanionBuilder = PrayerTimesCompanion
    Function({
  Value<int> date,
  Value<int> fajr,
  Value<int> dhuhr,
  Value<int> asr,
  Value<int> maghrib,
  Value<int> isha,
  Value<int> fetchedAt,
});

class $$PrayerTimesTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerTimesTable> {
  $$PrayerTimesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fajr => $composableBuilder(
      column: $table.fajr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dhuhr => $composableBuilder(
      column: $table.dhuhr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get asr => $composableBuilder(
      column: $table.asr, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maghrib => $composableBuilder(
      column: $table.maghrib, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isha => $composableBuilder(
      column: $table.isha, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$PrayerTimesTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerTimesTable> {
  $$PrayerTimesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fajr => $composableBuilder(
      column: $table.fajr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dhuhr => $composableBuilder(
      column: $table.dhuhr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get asr => $composableBuilder(
      column: $table.asr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maghrib => $composableBuilder(
      column: $table.maghrib, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isha => $composableBuilder(
      column: $table.isha, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
      column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$PrayerTimesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerTimesTable> {
  $$PrayerTimesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get fajr =>
      $composableBuilder(column: $table.fajr, builder: (column) => column);

  GeneratedColumn<int> get dhuhr =>
      $composableBuilder(column: $table.dhuhr, builder: (column) => column);

  GeneratedColumn<int> get asr =>
      $composableBuilder(column: $table.asr, builder: (column) => column);

  GeneratedColumn<int> get maghrib =>
      $composableBuilder(column: $table.maghrib, builder: (column) => column);

  GeneratedColumn<int> get isha =>
      $composableBuilder(column: $table.isha, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$PrayerTimesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PrayerTimesTable,
    PrayerTime,
    $$PrayerTimesTableFilterComposer,
    $$PrayerTimesTableOrderingComposer,
    $$PrayerTimesTableAnnotationComposer,
    $$PrayerTimesTableCreateCompanionBuilder,
    $$PrayerTimesTableUpdateCompanionBuilder,
    (PrayerTime, BaseReferences<_$AppDatabase, $PrayerTimesTable, PrayerTime>),
    PrayerTime,
    PrefetchHooks Function()> {
  $$PrayerTimesTableTableManager(_$AppDatabase db, $PrayerTimesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerTimesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerTimesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerTimesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> date = const Value.absent(),
            Value<int> fajr = const Value.absent(),
            Value<int> dhuhr = const Value.absent(),
            Value<int> asr = const Value.absent(),
            Value<int> maghrib = const Value.absent(),
            Value<int> isha = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
          }) =>
              PrayerTimesCompanion(
            date: date,
            fajr: fajr,
            dhuhr: dhuhr,
            asr: asr,
            maghrib: maghrib,
            isha: isha,
            fetchedAt: fetchedAt,
          ),
          createCompanionCallback: ({
            Value<int> date = const Value.absent(),
            required int fajr,
            required int dhuhr,
            required int asr,
            required int maghrib,
            required int isha,
            required int fetchedAt,
          }) =>
              PrayerTimesCompanion.insert(
            date: date,
            fajr: fajr,
            dhuhr: dhuhr,
            asr: asr,
            maghrib: maghrib,
            isha: isha,
            fetchedAt: fetchedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PrayerTimesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PrayerTimesTable,
    PrayerTime,
    $$PrayerTimesTableFilterComposer,
    $$PrayerTimesTableOrderingComposer,
    $$PrayerTimesTableAnnotationComposer,
    $$PrayerTimesTableCreateCompanionBuilder,
    $$PrayerTimesTableUpdateCompanionBuilder,
    (PrayerTime, BaseReferences<_$AppDatabase, $PrayerTimesTable, PrayerTime>),
    PrayerTime,
    PrefetchHooks Function()>;
typedef $$AdhanPreferencesTableTableCreateCompanionBuilder
    = AdhanPreferencesTableCompanion Function({
  required String prayerName,
  Value<bool> adhanEnabled,
  Value<String> audioVariant,
  Value<double> volume,
  Value<int> snoozeDurationMinutes,
  Value<int> maxSnoozeCount,
  Value<int> preReminderMinutes,
  Value<bool> vibrateEnabled,
  Value<int> rowid,
});
typedef $$AdhanPreferencesTableTableUpdateCompanionBuilder
    = AdhanPreferencesTableCompanion Function({
  Value<String> prayerName,
  Value<bool> adhanEnabled,
  Value<String> audioVariant,
  Value<double> volume,
  Value<int> snoozeDurationMinutes,
  Value<int> maxSnoozeCount,
  Value<int> preReminderMinutes,
  Value<bool> vibrateEnabled,
  Value<int> rowid,
});

class $$AdhanPreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $AdhanPreferencesTableTable> {
  $$AdhanPreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get adhanEnabled => $composableBuilder(
      column: $table.adhanEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioVariant => $composableBuilder(
      column: $table.audioVariant, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get volume => $composableBuilder(
      column: $table.volume, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get snoozeDurationMinutes => $composableBuilder(
      column: $table.snoozeDurationMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxSnoozeCount => $composableBuilder(
      column: $table.maxSnoozeCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get preReminderMinutes => $composableBuilder(
      column: $table.preReminderMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get vibrateEnabled => $composableBuilder(
      column: $table.vibrateEnabled,
      builder: (column) => ColumnFilters(column));
}

class $$AdhanPreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AdhanPreferencesTableTable> {
  $$AdhanPreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get adhanEnabled => $composableBuilder(
      column: $table.adhanEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioVariant => $composableBuilder(
      column: $table.audioVariant,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get volume => $composableBuilder(
      column: $table.volume, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get snoozeDurationMinutes => $composableBuilder(
      column: $table.snoozeDurationMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxSnoozeCount => $composableBuilder(
      column: $table.maxSnoozeCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get preReminderMinutes => $composableBuilder(
      column: $table.preReminderMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get vibrateEnabled => $composableBuilder(
      column: $table.vibrateEnabled,
      builder: (column) => ColumnOrderings(column));
}

class $$AdhanPreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdhanPreferencesTableTable> {
  $$AdhanPreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get prayerName => $composableBuilder(
      column: $table.prayerName, builder: (column) => column);

  GeneratedColumn<bool> get adhanEnabled => $composableBuilder(
      column: $table.adhanEnabled, builder: (column) => column);

  GeneratedColumn<String> get audioVariant => $composableBuilder(
      column: $table.audioVariant, builder: (column) => column);

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<int> get snoozeDurationMinutes => $composableBuilder(
      column: $table.snoozeDurationMinutes, builder: (column) => column);

  GeneratedColumn<int> get maxSnoozeCount => $composableBuilder(
      column: $table.maxSnoozeCount, builder: (column) => column);

  GeneratedColumn<int> get preReminderMinutes => $composableBuilder(
      column: $table.preReminderMinutes, builder: (column) => column);

  GeneratedColumn<bool> get vibrateEnabled => $composableBuilder(
      column: $table.vibrateEnabled, builder: (column) => column);
}

class $$AdhanPreferencesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AdhanPreferencesTableTable,
    AdhanPreferenceRow,
    $$AdhanPreferencesTableTableFilterComposer,
    $$AdhanPreferencesTableTableOrderingComposer,
    $$AdhanPreferencesTableTableAnnotationComposer,
    $$AdhanPreferencesTableTableCreateCompanionBuilder,
    $$AdhanPreferencesTableTableUpdateCompanionBuilder,
    (
      AdhanPreferenceRow,
      BaseReferences<_$AppDatabase, $AdhanPreferencesTableTable,
          AdhanPreferenceRow>
    ),
    AdhanPreferenceRow,
    PrefetchHooks Function()> {
  $$AdhanPreferencesTableTableTableManager(
      _$AppDatabase db, $AdhanPreferencesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdhanPreferencesTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$AdhanPreferencesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdhanPreferencesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> prayerName = const Value.absent(),
            Value<bool> adhanEnabled = const Value.absent(),
            Value<String> audioVariant = const Value.absent(),
            Value<double> volume = const Value.absent(),
            Value<int> snoozeDurationMinutes = const Value.absent(),
            Value<int> maxSnoozeCount = const Value.absent(),
            Value<int> preReminderMinutes = const Value.absent(),
            Value<bool> vibrateEnabled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AdhanPreferencesTableCompanion(
            prayerName: prayerName,
            adhanEnabled: adhanEnabled,
            audioVariant: audioVariant,
            volume: volume,
            snoozeDurationMinutes: snoozeDurationMinutes,
            maxSnoozeCount: maxSnoozeCount,
            preReminderMinutes: preReminderMinutes,
            vibrateEnabled: vibrateEnabled,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String prayerName,
            Value<bool> adhanEnabled = const Value.absent(),
            Value<String> audioVariant = const Value.absent(),
            Value<double> volume = const Value.absent(),
            Value<int> snoozeDurationMinutes = const Value.absent(),
            Value<int> maxSnoozeCount = const Value.absent(),
            Value<int> preReminderMinutes = const Value.absent(),
            Value<bool> vibrateEnabled = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AdhanPreferencesTableCompanion.insert(
            prayerName: prayerName,
            adhanEnabled: adhanEnabled,
            audioVariant: audioVariant,
            volume: volume,
            snoozeDurationMinutes: snoozeDurationMinutes,
            maxSnoozeCount: maxSnoozeCount,
            preReminderMinutes: preReminderMinutes,
            vibrateEnabled: vibrateEnabled,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AdhanPreferencesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $AdhanPreferencesTableTable,
        AdhanPreferenceRow,
        $$AdhanPreferencesTableTableFilterComposer,
        $$AdhanPreferencesTableTableOrderingComposer,
        $$AdhanPreferencesTableTableAnnotationComposer,
        $$AdhanPreferencesTableTableCreateCompanionBuilder,
        $$AdhanPreferencesTableTableUpdateCompanionBuilder,
        (
          AdhanPreferenceRow,
          BaseReferences<_$AppDatabase, $AdhanPreferencesTableTable,
              AdhanPreferenceRow>
        ),
        AdhanPreferenceRow,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PrayersTableTableManager get prayers =>
      $$PrayersTableTableManager(_db, _db.prayers);
  $$QazaQueueTableTableManager get qazaQueue =>
      $$QazaQueueTableTableManager(_db, _db.qazaQueue);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$PrayerTimesTableTableManager get prayerTimes =>
      $$PrayerTimesTableTableManager(_db, _db.prayerTimes);
  $$AdhanPreferencesTableTableTableManager get adhanPreferencesTable =>
      $$AdhanPreferencesTableTableTableManager(_db, _db.adhanPreferencesTable);
}
