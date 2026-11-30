// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedEmployeesTable extends CachedEmployees
    with TableInfo<$CachedEmployeesTable, CachedEmployee> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedEmployeesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationIdMeta =
      const VerificationMeta('organizationId');
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
      'organization_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationCodeMeta =
      const VerificationMeta('organizationCode');
  @override
  late final GeneratedColumn<String> organizationCode = GeneratedColumn<String>(
      'organization_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationNameMeta =
      const VerificationMeta('organizationName');
  @override
  late final GeneratedColumn<String> organizationName = GeneratedColumn<String>(
      'organization_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationTimezoneMeta =
      const VerificationMeta('organizationTimezone');
  @override
  late final GeneratedColumn<String> organizationTimezone =
      GeneratedColumn<String>('organization_timezone', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('Africa/Addis_Ababa'));
  static const VerificationMeta _employeeNumberMeta =
      const VerificationMeta('employeeNumber');
  @override
  late final GeneratedColumn<String> employeeNumber = GeneratedColumn<String>(
      'employee_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fullNameMeta =
      const VerificationMeta('fullName');
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
      'full_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchIdMeta =
      const VerificationMeta('branchId');
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
      'branch_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchCodeMeta =
      const VerificationMeta('branchCode');
  @override
  late final GeneratedColumn<String> branchCode = GeneratedColumn<String>(
      'branch_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchNameMeta =
      const VerificationMeta('branchName');
  @override
  late final GeneratedColumn<String> branchName = GeneratedColumn<String>(
      'branch_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workScheduleIdMeta =
      const VerificationMeta('workScheduleId');
  @override
  late final GeneratedColumn<String> workScheduleId = GeneratedColumn<String>(
      'work_schedule_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _workScheduleNameMeta =
      const VerificationMeta('workScheduleName');
  @override
  late final GeneratedColumn<String> workScheduleName = GeneratedColumn<String>(
      'work_schedule_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        organizationId,
        organizationCode,
        organizationName,
        organizationTimezone,
        employeeNumber,
        fullName,
        branchId,
        branchCode,
        branchName,
        workScheduleId,
        workScheduleName,
        status,
        cachedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_employees';
  @override
  VerificationContext validateIntegrity(Insertable<CachedEmployee> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
          _organizationIdMeta,
          organizationId.isAcceptableOrUnknown(
              data['organization_id']!, _organizationIdMeta));
    } else if (isInserting) {
      context.missing(_organizationIdMeta);
    }
    if (data.containsKey('organization_code')) {
      context.handle(
          _organizationCodeMeta,
          organizationCode.isAcceptableOrUnknown(
              data['organization_code']!, _organizationCodeMeta));
    } else if (isInserting) {
      context.missing(_organizationCodeMeta);
    }
    if (data.containsKey('organization_name')) {
      context.handle(
          _organizationNameMeta,
          organizationName.isAcceptableOrUnknown(
              data['organization_name']!, _organizationNameMeta));
    } else if (isInserting) {
      context.missing(_organizationNameMeta);
    }
    if (data.containsKey('organization_timezone')) {
      context.handle(
          _organizationTimezoneMeta,
          organizationTimezone.isAcceptableOrUnknown(
              data['organization_timezone']!, _organizationTimezoneMeta));
    }
    if (data.containsKey('employee_number')) {
      context.handle(
          _employeeNumberMeta,
          employeeNumber.isAcceptableOrUnknown(
              data['employee_number']!, _employeeNumberMeta));
    } else if (isInserting) {
      context.missing(_employeeNumberMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(_fullNameMeta,
          fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta));
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(_branchIdMeta,
          branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta));
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('branch_code')) {
      context.handle(
          _branchCodeMeta,
          branchCode.isAcceptableOrUnknown(
              data['branch_code']!, _branchCodeMeta));
    } else if (isInserting) {
      context.missing(_branchCodeMeta);
    }
    if (data.containsKey('branch_name')) {
      context.handle(
          _branchNameMeta,
          branchName.isAcceptableOrUnknown(
              data['branch_name']!, _branchNameMeta));
    } else if (isInserting) {
      context.missing(_branchNameMeta);
    }
    if (data.containsKey('work_schedule_id')) {
      context.handle(
          _workScheduleIdMeta,
          workScheduleId.isAcceptableOrUnknown(
              data['work_schedule_id']!, _workScheduleIdMeta));
    } else if (isInserting) {
      context.missing(_workScheduleIdMeta);
    }
    if (data.containsKey('work_schedule_name')) {
      context.handle(
          _workScheduleNameMeta,
          workScheduleName.isAcceptableOrUnknown(
              data['work_schedule_name']!, _workScheduleNameMeta));
    } else if (isInserting) {
      context.missing(_workScheduleNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedEmployee map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedEmployee(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      organizationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_id'])!,
      organizationCode: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_code'])!,
      organizationName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_name'])!,
      organizationTimezone: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}organization_timezone'])!,
      employeeNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}employee_number'])!,
      fullName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}full_name'])!,
      branchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_id'])!,
      branchCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_code'])!,
      branchName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_name'])!,
      workScheduleId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}work_schedule_id'])!,
      workScheduleName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}work_schedule_name'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedEmployeesTable createAlias(String alias) {
    return $CachedEmployeesTable(attachedDatabase, alias);
  }
}

class CachedEmployee extends DataClass implements Insertable<CachedEmployee> {
  final String id;
  final String organizationId;
  final String organizationCode;
  final String organizationName;
  final String organizationTimezone;
  final String employeeNumber;
  final String fullName;
  final String branchId;
  final String branchCode;
  final String branchName;
  final String workScheduleId;
  final String workScheduleName;
  final String status;
  final DateTime cachedAt;
  const CachedEmployee(
      {required this.id,
      required this.organizationId,
      required this.organizationCode,
      required this.organizationName,
      required this.organizationTimezone,
      required this.employeeNumber,
      required this.fullName,
      required this.branchId,
      required this.branchCode,
      required this.branchName,
      required this.workScheduleId,
      required this.workScheduleName,
      required this.status,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['organization_code'] = Variable<String>(organizationCode);
    map['organization_name'] = Variable<String>(organizationName);
    map['organization_timezone'] = Variable<String>(organizationTimezone);
    map['employee_number'] = Variable<String>(employeeNumber);
    map['full_name'] = Variable<String>(fullName);
    map['branch_id'] = Variable<String>(branchId);
    map['branch_code'] = Variable<String>(branchCode);
    map['branch_name'] = Variable<String>(branchName);
    map['work_schedule_id'] = Variable<String>(workScheduleId);
    map['work_schedule_name'] = Variable<String>(workScheduleName);
    map['status'] = Variable<String>(status);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedEmployeesCompanion toCompanion(bool nullToAbsent) {
    return CachedEmployeesCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      organizationCode: Value(organizationCode),
      organizationName: Value(organizationName),
      organizationTimezone: Value(organizationTimezone),
      employeeNumber: Value(employeeNumber),
      fullName: Value(fullName),
      branchId: Value(branchId),
      branchCode: Value(branchCode),
      branchName: Value(branchName),
      workScheduleId: Value(workScheduleId),
      workScheduleName: Value(workScheduleName),
      status: Value(status),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedEmployee.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedEmployee(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      organizationCode: serializer.fromJson<String>(json['organizationCode']),
      organizationName: serializer.fromJson<String>(json['organizationName']),
      organizationTimezone:
          serializer.fromJson<String>(json['organizationTimezone']),
      employeeNumber: serializer.fromJson<String>(json['employeeNumber']),
      fullName: serializer.fromJson<String>(json['fullName']),
      branchId: serializer.fromJson<String>(json['branchId']),
      branchCode: serializer.fromJson<String>(json['branchCode']),
      branchName: serializer.fromJson<String>(json['branchName']),
      workScheduleId: serializer.fromJson<String>(json['workScheduleId']),
      workScheduleName: serializer.fromJson<String>(json['workScheduleName']),
      status: serializer.fromJson<String>(json['status']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'organizationCode': serializer.toJson<String>(organizationCode),
      'organizationName': serializer.toJson<String>(organizationName),
      'organizationTimezone': serializer.toJson<String>(organizationTimezone),
      'employeeNumber': serializer.toJson<String>(employeeNumber),
      'fullName': serializer.toJson<String>(fullName),
      'branchId': serializer.toJson<String>(branchId),
      'branchCode': serializer.toJson<String>(branchCode),
      'branchName': serializer.toJson<String>(branchName),
      'workScheduleId': serializer.toJson<String>(workScheduleId),
      'workScheduleName': serializer.toJson<String>(workScheduleName),
      'status': serializer.toJson<String>(status),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedEmployee copyWith(
          {String? id,
          String? organizationId,
          String? organizationCode,
          String? organizationName,
          String? organizationTimezone,
          String? employeeNumber,
          String? fullName,
          String? branchId,
          String? branchCode,
          String? branchName,
          String? workScheduleId,
          String? workScheduleName,
          String? status,
          DateTime? cachedAt}) =>
      CachedEmployee(
        id: id ?? this.id,
        organizationId: organizationId ?? this.organizationId,
        organizationCode: organizationCode ?? this.organizationCode,
        organizationName: organizationName ?? this.organizationName,
        organizationTimezone: organizationTimezone ?? this.organizationTimezone,
        employeeNumber: employeeNumber ?? this.employeeNumber,
        fullName: fullName ?? this.fullName,
        branchId: branchId ?? this.branchId,
        branchCode: branchCode ?? this.branchCode,
        branchName: branchName ?? this.branchName,
        workScheduleId: workScheduleId ?? this.workScheduleId,
        workScheduleName: workScheduleName ?? this.workScheduleName,
        status: status ?? this.status,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  CachedEmployee copyWithCompanion(CachedEmployeesCompanion data) {
    return CachedEmployee(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      organizationCode: data.organizationCode.present
          ? data.organizationCode.value
          : this.organizationCode,
      organizationName: data.organizationName.present
          ? data.organizationName.value
          : this.organizationName,
      organizationTimezone: data.organizationTimezone.present
          ? data.organizationTimezone.value
          : this.organizationTimezone,
      employeeNumber: data.employeeNumber.present
          ? data.employeeNumber.value
          : this.employeeNumber,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      branchCode:
          data.branchCode.present ? data.branchCode.value : this.branchCode,
      branchName:
          data.branchName.present ? data.branchName.value : this.branchName,
      workScheduleId: data.workScheduleId.present
          ? data.workScheduleId.value
          : this.workScheduleId,
      workScheduleName: data.workScheduleName.present
          ? data.workScheduleName.value
          : this.workScheduleName,
      status: data.status.present ? data.status.value : this.status,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedEmployee(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('organizationCode: $organizationCode, ')
          ..write('organizationName: $organizationName, ')
          ..write('organizationTimezone: $organizationTimezone, ')
          ..write('employeeNumber: $employeeNumber, ')
          ..write('fullName: $fullName, ')
          ..write('branchId: $branchId, ')
          ..write('branchCode: $branchCode, ')
          ..write('branchName: $branchName, ')
          ..write('workScheduleId: $workScheduleId, ')
          ..write('workScheduleName: $workScheduleName, ')
          ..write('status: $status, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      organizationId,
      organizationCode,
      organizationName,
      organizationTimezone,
      employeeNumber,
      fullName,
      branchId,
      branchCode,
      branchName,
      workScheduleId,
      workScheduleName,
      status,
      cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedEmployee &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.organizationCode == this.organizationCode &&
          other.organizationName == this.organizationName &&
          other.organizationTimezone == this.organizationTimezone &&
          other.employeeNumber == this.employeeNumber &&
          other.fullName == this.fullName &&
          other.branchId == this.branchId &&
          other.branchCode == this.branchCode &&
          other.branchName == this.branchName &&
          other.workScheduleId == this.workScheduleId &&
          other.workScheduleName == this.workScheduleName &&
          other.status == this.status &&
          other.cachedAt == this.cachedAt);
}

class CachedEmployeesCompanion extends UpdateCompanion<CachedEmployee> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> organizationCode;
  final Value<String> organizationName;
  final Value<String> organizationTimezone;
  final Value<String> employeeNumber;
  final Value<String> fullName;
  final Value<String> branchId;
  final Value<String> branchCode;
  final Value<String> branchName;
  final Value<String> workScheduleId;
  final Value<String> workScheduleName;
  final Value<String> status;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedEmployeesCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.organizationCode = const Value.absent(),
    this.organizationName = const Value.absent(),
    this.organizationTimezone = const Value.absent(),
    this.employeeNumber = const Value.absent(),
    this.fullName = const Value.absent(),
    this.branchId = const Value.absent(),
    this.branchCode = const Value.absent(),
    this.branchName = const Value.absent(),
    this.workScheduleId = const Value.absent(),
    this.workScheduleName = const Value.absent(),
    this.status = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedEmployeesCompanion.insert({
    required String id,
    required String organizationId,
    required String organizationCode,
    required String organizationName,
    this.organizationTimezone = const Value.absent(),
    required String employeeNumber,
    required String fullName,
    required String branchId,
    required String branchCode,
    required String branchName,
    required String workScheduleId,
    required String workScheduleName,
    required String status,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        organizationId = Value(organizationId),
        organizationCode = Value(organizationCode),
        organizationName = Value(organizationName),
        employeeNumber = Value(employeeNumber),
        fullName = Value(fullName),
        branchId = Value(branchId),
        branchCode = Value(branchCode),
        branchName = Value(branchName),
        workScheduleId = Value(workScheduleId),
        workScheduleName = Value(workScheduleName),
        status = Value(status),
        cachedAt = Value(cachedAt);
  static Insertable<CachedEmployee> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? organizationCode,
    Expression<String>? organizationName,
    Expression<String>? organizationTimezone,
    Expression<String>? employeeNumber,
    Expression<String>? fullName,
    Expression<String>? branchId,
    Expression<String>? branchCode,
    Expression<String>? branchName,
    Expression<String>? workScheduleId,
    Expression<String>? workScheduleName,
    Expression<String>? status,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (organizationCode != null) 'organization_code': organizationCode,
      if (organizationName != null) 'organization_name': organizationName,
      if (organizationTimezone != null)
        'organization_timezone': organizationTimezone,
      if (employeeNumber != null) 'employee_number': employeeNumber,
      if (fullName != null) 'full_name': fullName,
      if (branchId != null) 'branch_id': branchId,
      if (branchCode != null) 'branch_code': branchCode,
      if (branchName != null) 'branch_name': branchName,
      if (workScheduleId != null) 'work_schedule_id': workScheduleId,
      if (workScheduleName != null) 'work_schedule_name': workScheduleName,
      if (status != null) 'status': status,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedEmployeesCompanion copyWith(
      {Value<String>? id,
      Value<String>? organizationId,
      Value<String>? organizationCode,
      Value<String>? organizationName,
      Value<String>? organizationTimezone,
      Value<String>? employeeNumber,
      Value<String>? fullName,
      Value<String>? branchId,
      Value<String>? branchCode,
      Value<String>? branchName,
      Value<String>? workScheduleId,
      Value<String>? workScheduleName,
      Value<String>? status,
      Value<DateTime>? cachedAt,
      Value<int>? rowid}) {
    return CachedEmployeesCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationCode: organizationCode ?? this.organizationCode,
      organizationName: organizationName ?? this.organizationName,
      organizationTimezone: organizationTimezone ?? this.organizationTimezone,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      fullName: fullName ?? this.fullName,
      branchId: branchId ?? this.branchId,
      branchCode: branchCode ?? this.branchCode,
      branchName: branchName ?? this.branchName,
      workScheduleId: workScheduleId ?? this.workScheduleId,
      workScheduleName: workScheduleName ?? this.workScheduleName,
      status: status ?? this.status,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (organizationCode.present) {
      map['organization_code'] = Variable<String>(organizationCode.value);
    }
    if (organizationName.present) {
      map['organization_name'] = Variable<String>(organizationName.value);
    }
    if (organizationTimezone.present) {
      map['organization_timezone'] =
          Variable<String>(organizationTimezone.value);
    }
    if (employeeNumber.present) {
      map['employee_number'] = Variable<String>(employeeNumber.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (branchCode.present) {
      map['branch_code'] = Variable<String>(branchCode.value);
    }
    if (branchName.present) {
      map['branch_name'] = Variable<String>(branchName.value);
    }
    if (workScheduleId.present) {
      map['work_schedule_id'] = Variable<String>(workScheduleId.value);
    }
    if (workScheduleName.present) {
      map['work_schedule_name'] = Variable<String>(workScheduleName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedEmployeesCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('organizationCode: $organizationCode, ')
          ..write('organizationName: $organizationName, ')
          ..write('organizationTimezone: $organizationTimezone, ')
          ..write('employeeNumber: $employeeNumber, ')
          ..write('fullName: $fullName, ')
          ..write('branchId: $branchId, ')
          ..write('branchCode: $branchCode, ')
          ..write('branchName: $branchName, ')
          ..write('workScheduleId: $workScheduleId, ')
          ..write('workScheduleName: $workScheduleName, ')
          ..write('status: $status, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedBranchPoliciesTable extends CachedBranchPolicies
    with TableInfo<$CachedBranchPoliciesTable, CachedBranchPolicy> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedBranchPoliciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationIdMeta =
      const VerificationMeta('organizationId');
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
      'organization_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _branchIdMeta =
      const VerificationMeta('branchId');
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
      'branch_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchCodeMeta =
      const VerificationMeta('branchCode');
  @override
  late final GeneratedColumn<String> branchCode = GeneratedColumn<String>(
      'branch_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchNameMeta =
      const VerificationMeta('branchName');
  @override
  late final GeneratedColumn<String> branchName = GeneratedColumn<String>(
      'branch_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _radiusMMeta =
      const VerificationMeta('radiusM');
  @override
  late final GeneratedColumn<int> radiusM = GeneratedColumn<int>(
      'radius_m', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _maxAccuracyMMeta =
      const VerificationMeta('maxAccuracyM');
  @override
  late final GeneratedColumn<double> maxAccuracyM = GeneratedColumn<double>(
      'max_accuracy_m', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _requireSelfieMeta =
      const VerificationMeta('requireSelfie');
  @override
  late final GeneratedColumn<bool> requireSelfie = GeneratedColumn<bool>(
      'require_selfie', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("require_selfie" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _effectiveFromMeta =
      const VerificationMeta('effectiveFrom');
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
      'effective_from', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _effectiveUntilMeta =
      const VerificationMeta('effectiveUntil');
  @override
  late final GeneratedColumn<String> effectiveUntil = GeneratedColumn<String>(
      'effective_until', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _policyHashMeta =
      const VerificationMeta('policyHash');
  @override
  late final GeneratedColumn<String> policyHash = GeneratedColumn<String>(
      'policy_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        organizationId,
        branchId,
        branchCode,
        branchName,
        version,
        latitude,
        longitude,
        radiusM,
        maxAccuracyM,
        requireSelfie,
        effectiveFrom,
        effectiveUntil,
        policyHash,
        cachedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_branch_policies';
  @override
  VerificationContext validateIntegrity(Insertable<CachedBranchPolicy> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
          _organizationIdMeta,
          organizationId.isAcceptableOrUnknown(
              data['organization_id']!, _organizationIdMeta));
    }
    if (data.containsKey('branch_id')) {
      context.handle(_branchIdMeta,
          branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta));
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('branch_code')) {
      context.handle(
          _branchCodeMeta,
          branchCode.isAcceptableOrUnknown(
              data['branch_code']!, _branchCodeMeta));
    } else if (isInserting) {
      context.missing(_branchCodeMeta);
    }
    if (data.containsKey('branch_name')) {
      context.handle(
          _branchNameMeta,
          branchName.isAcceptableOrUnknown(
              data['branch_name']!, _branchNameMeta));
    } else if (isInserting) {
      context.missing(_branchNameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('radius_m')) {
      context.handle(_radiusMMeta,
          radiusM.isAcceptableOrUnknown(data['radius_m']!, _radiusMMeta));
    } else if (isInserting) {
      context.missing(_radiusMMeta);
    }
    if (data.containsKey('max_accuracy_m')) {
      context.handle(
          _maxAccuracyMMeta,
          maxAccuracyM.isAcceptableOrUnknown(
              data['max_accuracy_m']!, _maxAccuracyMMeta));
    } else if (isInserting) {
      context.missing(_maxAccuracyMMeta);
    }
    if (data.containsKey('require_selfie')) {
      context.handle(
          _requireSelfieMeta,
          requireSelfie.isAcceptableOrUnknown(
              data['require_selfie']!, _requireSelfieMeta));
    }
    if (data.containsKey('effective_from')) {
      context.handle(
          _effectiveFromMeta,
          effectiveFrom.isAcceptableOrUnknown(
              data['effective_from']!, _effectiveFromMeta));
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('effective_until')) {
      context.handle(
          _effectiveUntilMeta,
          effectiveUntil.isAcceptableOrUnknown(
              data['effective_until']!, _effectiveUntilMeta));
    }
    if (data.containsKey('policy_hash')) {
      context.handle(
          _policyHashMeta,
          policyHash.isAcceptableOrUnknown(
              data['policy_hash']!, _policyHashMeta));
    } else if (isInserting) {
      context.missing(_policyHashMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedBranchPolicy map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedBranchPolicy(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      organizationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_id'])!,
      branchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_id'])!,
      branchCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_code'])!,
      branchName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_name'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      radiusM: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}radius_m'])!,
      maxAccuracyM: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}max_accuracy_m'])!,
      requireSelfie: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}require_selfie'])!,
      effectiveFrom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_from'])!,
      effectiveUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_until']),
      policyHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}policy_hash'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedBranchPoliciesTable createAlias(String alias) {
    return $CachedBranchPoliciesTable(attachedDatabase, alias);
  }
}

class CachedBranchPolicy extends DataClass
    implements Insertable<CachedBranchPolicy> {
  final String id;
  final String organizationId;
  final String branchId;
  final String branchCode;
  final String branchName;
  final int version;
  final double latitude;
  final double longitude;
  final int radiusM;
  final double maxAccuracyM;
  final bool requireSelfie;
  final String effectiveFrom;
  final String? effectiveUntil;
  final String policyHash;
  final DateTime cachedAt;
  const CachedBranchPolicy(
      {required this.id,
      required this.organizationId,
      required this.branchId,
      required this.branchCode,
      required this.branchName,
      required this.version,
      required this.latitude,
      required this.longitude,
      required this.radiusM,
      required this.maxAccuracyM,
      required this.requireSelfie,
      required this.effectiveFrom,
      this.effectiveUntil,
      required this.policyHash,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organization_id'] = Variable<String>(organizationId);
    map['branch_id'] = Variable<String>(branchId);
    map['branch_code'] = Variable<String>(branchCode);
    map['branch_name'] = Variable<String>(branchName);
    map['version'] = Variable<int>(version);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['radius_m'] = Variable<int>(radiusM);
    map['max_accuracy_m'] = Variable<double>(maxAccuracyM);
    map['require_selfie'] = Variable<bool>(requireSelfie);
    map['effective_from'] = Variable<String>(effectiveFrom);
    if (!nullToAbsent || effectiveUntil != null) {
      map['effective_until'] = Variable<String>(effectiveUntil);
    }
    map['policy_hash'] = Variable<String>(policyHash);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedBranchPoliciesCompanion toCompanion(bool nullToAbsent) {
    return CachedBranchPoliciesCompanion(
      id: Value(id),
      organizationId: Value(organizationId),
      branchId: Value(branchId),
      branchCode: Value(branchCode),
      branchName: Value(branchName),
      version: Value(version),
      latitude: Value(latitude),
      longitude: Value(longitude),
      radiusM: Value(radiusM),
      maxAccuracyM: Value(maxAccuracyM),
      requireSelfie: Value(requireSelfie),
      effectiveFrom: Value(effectiveFrom),
      effectiveUntil: effectiveUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveUntil),
      policyHash: Value(policyHash),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedBranchPolicy.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedBranchPolicy(
      id: serializer.fromJson<String>(json['id']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      branchCode: serializer.fromJson<String>(json['branchCode']),
      branchName: serializer.fromJson<String>(json['branchName']),
      version: serializer.fromJson<int>(json['version']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      radiusM: serializer.fromJson<int>(json['radiusM']),
      maxAccuracyM: serializer.fromJson<double>(json['maxAccuracyM']),
      requireSelfie: serializer.fromJson<bool>(json['requireSelfie']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      effectiveUntil: serializer.fromJson<String?>(json['effectiveUntil']),
      policyHash: serializer.fromJson<String>(json['policyHash']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organizationId': serializer.toJson<String>(organizationId),
      'branchId': serializer.toJson<String>(branchId),
      'branchCode': serializer.toJson<String>(branchCode),
      'branchName': serializer.toJson<String>(branchName),
      'version': serializer.toJson<int>(version),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'radiusM': serializer.toJson<int>(radiusM),
      'maxAccuracyM': serializer.toJson<double>(maxAccuracyM),
      'requireSelfie': serializer.toJson<bool>(requireSelfie),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'effectiveUntil': serializer.toJson<String?>(effectiveUntil),
      'policyHash': serializer.toJson<String>(policyHash),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedBranchPolicy copyWith(
          {String? id,
          String? organizationId,
          String? branchId,
          String? branchCode,
          String? branchName,
          int? version,
          double? latitude,
          double? longitude,
          int? radiusM,
          double? maxAccuracyM,
          bool? requireSelfie,
          String? effectiveFrom,
          Value<String?> effectiveUntil = const Value.absent(),
          String? policyHash,
          DateTime? cachedAt}) =>
      CachedBranchPolicy(
        id: id ?? this.id,
        organizationId: organizationId ?? this.organizationId,
        branchId: branchId ?? this.branchId,
        branchCode: branchCode ?? this.branchCode,
        branchName: branchName ?? this.branchName,
        version: version ?? this.version,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        radiusM: radiusM ?? this.radiusM,
        maxAccuracyM: maxAccuracyM ?? this.maxAccuracyM,
        requireSelfie: requireSelfie ?? this.requireSelfie,
        effectiveFrom: effectiveFrom ?? this.effectiveFrom,
        effectiveUntil:
            effectiveUntil.present ? effectiveUntil.value : this.effectiveUntil,
        policyHash: policyHash ?? this.policyHash,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  CachedBranchPolicy copyWithCompanion(CachedBranchPoliciesCompanion data) {
    return CachedBranchPolicy(
      id: data.id.present ? data.id.value : this.id,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      branchCode:
          data.branchCode.present ? data.branchCode.value : this.branchCode,
      branchName:
          data.branchName.present ? data.branchName.value : this.branchName,
      version: data.version.present ? data.version.value : this.version,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      radiusM: data.radiusM.present ? data.radiusM.value : this.radiusM,
      maxAccuracyM: data.maxAccuracyM.present
          ? data.maxAccuracyM.value
          : this.maxAccuracyM,
      requireSelfie: data.requireSelfie.present
          ? data.requireSelfie.value
          : this.requireSelfie,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      effectiveUntil: data.effectiveUntil.present
          ? data.effectiveUntil.value
          : this.effectiveUntil,
      policyHash:
          data.policyHash.present ? data.policyHash.value : this.policyHash,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedBranchPolicy(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('branchId: $branchId, ')
          ..write('branchCode: $branchCode, ')
          ..write('branchName: $branchName, ')
          ..write('version: $version, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusM: $radiusM, ')
          ..write('maxAccuracyM: $maxAccuracyM, ')
          ..write('requireSelfie: $requireSelfie, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveUntil: $effectiveUntil, ')
          ..write('policyHash: $policyHash, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      organizationId,
      branchId,
      branchCode,
      branchName,
      version,
      latitude,
      longitude,
      radiusM,
      maxAccuracyM,
      requireSelfie,
      effectiveFrom,
      effectiveUntil,
      policyHash,
      cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedBranchPolicy &&
          other.id == this.id &&
          other.organizationId == this.organizationId &&
          other.branchId == this.branchId &&
          other.branchCode == this.branchCode &&
          other.branchName == this.branchName &&
          other.version == this.version &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.radiusM == this.radiusM &&
          other.maxAccuracyM == this.maxAccuracyM &&
          other.requireSelfie == this.requireSelfie &&
          other.effectiveFrom == this.effectiveFrom &&
          other.effectiveUntil == this.effectiveUntil &&
          other.policyHash == this.policyHash &&
          other.cachedAt == this.cachedAt);
}

class CachedBranchPoliciesCompanion
    extends UpdateCompanion<CachedBranchPolicy> {
  final Value<String> id;
  final Value<String> organizationId;
  final Value<String> branchId;
  final Value<String> branchCode;
  final Value<String> branchName;
  final Value<int> version;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int> radiusM;
  final Value<double> maxAccuracyM;
  final Value<bool> requireSelfie;
  final Value<String> effectiveFrom;
  final Value<String?> effectiveUntil;
  final Value<String> policyHash;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedBranchPoliciesCompanion({
    this.id = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.branchCode = const Value.absent(),
    this.branchName = const Value.absent(),
    this.version = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radiusM = const Value.absent(),
    this.maxAccuracyM = const Value.absent(),
    this.requireSelfie = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.effectiveUntil = const Value.absent(),
    this.policyHash = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedBranchPoliciesCompanion.insert({
    required String id,
    this.organizationId = const Value.absent(),
    required String branchId,
    required String branchCode,
    required String branchName,
    required int version,
    required double latitude,
    required double longitude,
    required int radiusM,
    required double maxAccuracyM,
    this.requireSelfie = const Value.absent(),
    required String effectiveFrom,
    this.effectiveUntil = const Value.absent(),
    required String policyHash,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        branchId = Value(branchId),
        branchCode = Value(branchCode),
        branchName = Value(branchName),
        version = Value(version),
        latitude = Value(latitude),
        longitude = Value(longitude),
        radiusM = Value(radiusM),
        maxAccuracyM = Value(maxAccuracyM),
        effectiveFrom = Value(effectiveFrom),
        policyHash = Value(policyHash),
        cachedAt = Value(cachedAt);
  static Insertable<CachedBranchPolicy> custom({
    Expression<String>? id,
    Expression<String>? organizationId,
    Expression<String>? branchId,
    Expression<String>? branchCode,
    Expression<String>? branchName,
    Expression<int>? version,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? radiusM,
    Expression<double>? maxAccuracyM,
    Expression<bool>? requireSelfie,
    Expression<String>? effectiveFrom,
    Expression<String>? effectiveUntil,
    Expression<String>? policyHash,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organizationId != null) 'organization_id': organizationId,
      if (branchId != null) 'branch_id': branchId,
      if (branchCode != null) 'branch_code': branchCode,
      if (branchName != null) 'branch_name': branchName,
      if (version != null) 'version': version,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radiusM != null) 'radius_m': radiusM,
      if (maxAccuracyM != null) 'max_accuracy_m': maxAccuracyM,
      if (requireSelfie != null) 'require_selfie': requireSelfie,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveUntil != null) 'effective_until': effectiveUntil,
      if (policyHash != null) 'policy_hash': policyHash,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedBranchPoliciesCompanion copyWith(
      {Value<String>? id,
      Value<String>? organizationId,
      Value<String>? branchId,
      Value<String>? branchCode,
      Value<String>? branchName,
      Value<int>? version,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<int>? radiusM,
      Value<double>? maxAccuracyM,
      Value<bool>? requireSelfie,
      Value<String>? effectiveFrom,
      Value<String?>? effectiveUntil,
      Value<String>? policyHash,
      Value<DateTime>? cachedAt,
      Value<int>? rowid}) {
    return CachedBranchPoliciesCompanion(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      branchId: branchId ?? this.branchId,
      branchCode: branchCode ?? this.branchCode,
      branchName: branchName ?? this.branchName,
      version: version ?? this.version,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusM: radiusM ?? this.radiusM,
      maxAccuracyM: maxAccuracyM ?? this.maxAccuracyM,
      requireSelfie: requireSelfie ?? this.requireSelfie,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil: effectiveUntil ?? this.effectiveUntil,
      policyHash: policyHash ?? this.policyHash,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (branchCode.present) {
      map['branch_code'] = Variable<String>(branchCode.value);
    }
    if (branchName.present) {
      map['branch_name'] = Variable<String>(branchName.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (radiusM.present) {
      map['radius_m'] = Variable<int>(radiusM.value);
    }
    if (maxAccuracyM.present) {
      map['max_accuracy_m'] = Variable<double>(maxAccuracyM.value);
    }
    if (requireSelfie.present) {
      map['require_selfie'] = Variable<bool>(requireSelfie.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (effectiveUntil.present) {
      map['effective_until'] = Variable<String>(effectiveUntil.value);
    }
    if (policyHash.present) {
      map['policy_hash'] = Variable<String>(policyHash.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedBranchPoliciesCompanion(')
          ..write('id: $id, ')
          ..write('organizationId: $organizationId, ')
          ..write('branchId: $branchId, ')
          ..write('branchCode: $branchCode, ')
          ..write('branchName: $branchName, ')
          ..write('version: $version, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radiusM: $radiusM, ')
          ..write('maxAccuracyM: $maxAccuracyM, ')
          ..write('requireSelfie: $requireSelfie, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveUntil: $effectiveUntil, ')
          ..write('policyHash: $policyHash, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedScheduleVersionsTable extends CachedScheduleVersions
    with TableInfo<$CachedScheduleVersionsTable, CachedScheduleVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedScheduleVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scheduleIdMeta =
      const VerificationMeta('scheduleId');
  @override
  late final GeneratedColumn<String> scheduleId = GeneratedColumn<String>(
      'schedule_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scheduleNameMeta =
      const VerificationMeta('scheduleName');
  @override
  late final GeneratedColumn<String> scheduleName = GeneratedColumn<String>(
      'schedule_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lateGraceMinutesMeta =
      const VerificationMeta('lateGraceMinutes');
  @override
  late final GeneratedColumn<int> lateGraceMinutes = GeneratedColumn<int>(
      'late_grace_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _earlyLeaveGraceMinutesMeta =
      const VerificationMeta('earlyLeaveGraceMinutes');
  @override
  late final GeneratedColumn<int> earlyLeaveGraceMinutes = GeneratedColumn<int>(
      'early_leave_grace_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _effectiveFromMeta =
      const VerificationMeta('effectiveFrom');
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
      'effective_from', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _effectiveUntilMeta =
      const VerificationMeta('effectiveUntil');
  @override
  late final GeneratedColumn<String> effectiveUntil = GeneratedColumn<String>(
      'effective_until', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _daysJsonMeta =
      const VerificationMeta('daysJson');
  @override
  late final GeneratedColumn<String> daysJson = GeneratedColumn<String>(
      'days_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        scheduleId,
        scheduleName,
        version,
        lateGraceMinutes,
        earlyLeaveGraceMinutes,
        effectiveFrom,
        effectiveUntil,
        daysJson,
        cachedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_schedule_versions';
  @override
  VerificationContext validateIntegrity(
      Insertable<CachedScheduleVersion> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
          _scheduleIdMeta,
          scheduleId.isAcceptableOrUnknown(
              data['schedule_id']!, _scheduleIdMeta));
    } else if (isInserting) {
      context.missing(_scheduleIdMeta);
    }
    if (data.containsKey('schedule_name')) {
      context.handle(
          _scheduleNameMeta,
          scheduleName.isAcceptableOrUnknown(
              data['schedule_name']!, _scheduleNameMeta));
    } else if (isInserting) {
      context.missing(_scheduleNameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('late_grace_minutes')) {
      context.handle(
          _lateGraceMinutesMeta,
          lateGraceMinutes.isAcceptableOrUnknown(
              data['late_grace_minutes']!, _lateGraceMinutesMeta));
    } else if (isInserting) {
      context.missing(_lateGraceMinutesMeta);
    }
    if (data.containsKey('early_leave_grace_minutes')) {
      context.handle(
          _earlyLeaveGraceMinutesMeta,
          earlyLeaveGraceMinutes.isAcceptableOrUnknown(
              data['early_leave_grace_minutes']!, _earlyLeaveGraceMinutesMeta));
    } else if (isInserting) {
      context.missing(_earlyLeaveGraceMinutesMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
          _effectiveFromMeta,
          effectiveFrom.isAcceptableOrUnknown(
              data['effective_from']!, _effectiveFromMeta));
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('effective_until')) {
      context.handle(
          _effectiveUntilMeta,
          effectiveUntil.isAcceptableOrUnknown(
              data['effective_until']!, _effectiveUntilMeta));
    }
    if (data.containsKey('days_json')) {
      context.handle(_daysJsonMeta,
          daysJson.isAcceptableOrUnknown(data['days_json']!, _daysJsonMeta));
    } else if (isInserting) {
      context.missing(_daysJsonMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedScheduleVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedScheduleVersion(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      scheduleId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}schedule_id'])!,
      scheduleName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}schedule_name'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      lateGraceMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}late_grace_minutes'])!,
      earlyLeaveGraceMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}early_leave_grace_minutes'])!,
      effectiveFrom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_from'])!,
      effectiveUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}effective_until']),
      daysJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}days_json'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedScheduleVersionsTable createAlias(String alias) {
    return $CachedScheduleVersionsTable(attachedDatabase, alias);
  }
}

class CachedScheduleVersion extends DataClass
    implements Insertable<CachedScheduleVersion> {
  final String id;
  final String scheduleId;
  final String scheduleName;
  final int version;
  final int lateGraceMinutes;
  final int earlyLeaveGraceMinutes;
  final String effectiveFrom;
  final String? effectiveUntil;
  final String daysJson;
  final DateTime cachedAt;
  const CachedScheduleVersion(
      {required this.id,
      required this.scheduleId,
      required this.scheduleName,
      required this.version,
      required this.lateGraceMinutes,
      required this.earlyLeaveGraceMinutes,
      required this.effectiveFrom,
      this.effectiveUntil,
      required this.daysJson,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['schedule_id'] = Variable<String>(scheduleId);
    map['schedule_name'] = Variable<String>(scheduleName);
    map['version'] = Variable<int>(version);
    map['late_grace_minutes'] = Variable<int>(lateGraceMinutes);
    map['early_leave_grace_minutes'] = Variable<int>(earlyLeaveGraceMinutes);
    map['effective_from'] = Variable<String>(effectiveFrom);
    if (!nullToAbsent || effectiveUntil != null) {
      map['effective_until'] = Variable<String>(effectiveUntil);
    }
    map['days_json'] = Variable<String>(daysJson);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedScheduleVersionsCompanion toCompanion(bool nullToAbsent) {
    return CachedScheduleVersionsCompanion(
      id: Value(id),
      scheduleId: Value(scheduleId),
      scheduleName: Value(scheduleName),
      version: Value(version),
      lateGraceMinutes: Value(lateGraceMinutes),
      earlyLeaveGraceMinutes: Value(earlyLeaveGraceMinutes),
      effectiveFrom: Value(effectiveFrom),
      effectiveUntil: effectiveUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveUntil),
      daysJson: Value(daysJson),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedScheduleVersion.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedScheduleVersion(
      id: serializer.fromJson<String>(json['id']),
      scheduleId: serializer.fromJson<String>(json['scheduleId']),
      scheduleName: serializer.fromJson<String>(json['scheduleName']),
      version: serializer.fromJson<int>(json['version']),
      lateGraceMinutes: serializer.fromJson<int>(json['lateGraceMinutes']),
      earlyLeaveGraceMinutes:
          serializer.fromJson<int>(json['earlyLeaveGraceMinutes']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      effectiveUntil: serializer.fromJson<String?>(json['effectiveUntil']),
      daysJson: serializer.fromJson<String>(json['daysJson']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scheduleId': serializer.toJson<String>(scheduleId),
      'scheduleName': serializer.toJson<String>(scheduleName),
      'version': serializer.toJson<int>(version),
      'lateGraceMinutes': serializer.toJson<int>(lateGraceMinutes),
      'earlyLeaveGraceMinutes': serializer.toJson<int>(earlyLeaveGraceMinutes),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'effectiveUntil': serializer.toJson<String?>(effectiveUntil),
      'daysJson': serializer.toJson<String>(daysJson),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedScheduleVersion copyWith(
          {String? id,
          String? scheduleId,
          String? scheduleName,
          int? version,
          int? lateGraceMinutes,
          int? earlyLeaveGraceMinutes,
          String? effectiveFrom,
          Value<String?> effectiveUntil = const Value.absent(),
          String? daysJson,
          DateTime? cachedAt}) =>
      CachedScheduleVersion(
        id: id ?? this.id,
        scheduleId: scheduleId ?? this.scheduleId,
        scheduleName: scheduleName ?? this.scheduleName,
        version: version ?? this.version,
        lateGraceMinutes: lateGraceMinutes ?? this.lateGraceMinutes,
        earlyLeaveGraceMinutes:
            earlyLeaveGraceMinutes ?? this.earlyLeaveGraceMinutes,
        effectiveFrom: effectiveFrom ?? this.effectiveFrom,
        effectiveUntil:
            effectiveUntil.present ? effectiveUntil.value : this.effectiveUntil,
        daysJson: daysJson ?? this.daysJson,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  CachedScheduleVersion copyWithCompanion(
      CachedScheduleVersionsCompanion data) {
    return CachedScheduleVersion(
      id: data.id.present ? data.id.value : this.id,
      scheduleId:
          data.scheduleId.present ? data.scheduleId.value : this.scheduleId,
      scheduleName: data.scheduleName.present
          ? data.scheduleName.value
          : this.scheduleName,
      version: data.version.present ? data.version.value : this.version,
      lateGraceMinutes: data.lateGraceMinutes.present
          ? data.lateGraceMinutes.value
          : this.lateGraceMinutes,
      earlyLeaveGraceMinutes: data.earlyLeaveGraceMinutes.present
          ? data.earlyLeaveGraceMinutes.value
          : this.earlyLeaveGraceMinutes,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      effectiveUntil: data.effectiveUntil.present
          ? data.effectiveUntil.value
          : this.effectiveUntil,
      daysJson: data.daysJson.present ? data.daysJson.value : this.daysJson,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedScheduleVersion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('scheduleName: $scheduleName, ')
          ..write('version: $version, ')
          ..write('lateGraceMinutes: $lateGraceMinutes, ')
          ..write('earlyLeaveGraceMinutes: $earlyLeaveGraceMinutes, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveUntil: $effectiveUntil, ')
          ..write('daysJson: $daysJson, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      scheduleId,
      scheduleName,
      version,
      lateGraceMinutes,
      earlyLeaveGraceMinutes,
      effectiveFrom,
      effectiveUntil,
      daysJson,
      cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedScheduleVersion &&
          other.id == this.id &&
          other.scheduleId == this.scheduleId &&
          other.scheduleName == this.scheduleName &&
          other.version == this.version &&
          other.lateGraceMinutes == this.lateGraceMinutes &&
          other.earlyLeaveGraceMinutes == this.earlyLeaveGraceMinutes &&
          other.effectiveFrom == this.effectiveFrom &&
          other.effectiveUntil == this.effectiveUntil &&
          other.daysJson == this.daysJson &&
          other.cachedAt == this.cachedAt);
}

class CachedScheduleVersionsCompanion
    extends UpdateCompanion<CachedScheduleVersion> {
  final Value<String> id;
  final Value<String> scheduleId;
  final Value<String> scheduleName;
  final Value<int> version;
  final Value<int> lateGraceMinutes;
  final Value<int> earlyLeaveGraceMinutes;
  final Value<String> effectiveFrom;
  final Value<String?> effectiveUntil;
  final Value<String> daysJson;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedScheduleVersionsCompanion({
    this.id = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.scheduleName = const Value.absent(),
    this.version = const Value.absent(),
    this.lateGraceMinutes = const Value.absent(),
    this.earlyLeaveGraceMinutes = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.effectiveUntil = const Value.absent(),
    this.daysJson = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedScheduleVersionsCompanion.insert({
    required String id,
    required String scheduleId,
    required String scheduleName,
    required int version,
    required int lateGraceMinutes,
    required int earlyLeaveGraceMinutes,
    required String effectiveFrom,
    this.effectiveUntil = const Value.absent(),
    required String daysJson,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        scheduleId = Value(scheduleId),
        scheduleName = Value(scheduleName),
        version = Value(version),
        lateGraceMinutes = Value(lateGraceMinutes),
        earlyLeaveGraceMinutes = Value(earlyLeaveGraceMinutes),
        effectiveFrom = Value(effectiveFrom),
        daysJson = Value(daysJson),
        cachedAt = Value(cachedAt);
  static Insertable<CachedScheduleVersion> custom({
    Expression<String>? id,
    Expression<String>? scheduleId,
    Expression<String>? scheduleName,
    Expression<int>? version,
    Expression<int>? lateGraceMinutes,
    Expression<int>? earlyLeaveGraceMinutes,
    Expression<String>? effectiveFrom,
    Expression<String>? effectiveUntil,
    Expression<String>? daysJson,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (scheduleName != null) 'schedule_name': scheduleName,
      if (version != null) 'version': version,
      if (lateGraceMinutes != null) 'late_grace_minutes': lateGraceMinutes,
      if (earlyLeaveGraceMinutes != null)
        'early_leave_grace_minutes': earlyLeaveGraceMinutes,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveUntil != null) 'effective_until': effectiveUntil,
      if (daysJson != null) 'days_json': daysJson,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedScheduleVersionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? scheduleId,
      Value<String>? scheduleName,
      Value<int>? version,
      Value<int>? lateGraceMinutes,
      Value<int>? earlyLeaveGraceMinutes,
      Value<String>? effectiveFrom,
      Value<String?>? effectiveUntil,
      Value<String>? daysJson,
      Value<DateTime>? cachedAt,
      Value<int>? rowid}) {
    return CachedScheduleVersionsCompanion(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      scheduleName: scheduleName ?? this.scheduleName,
      version: version ?? this.version,
      lateGraceMinutes: lateGraceMinutes ?? this.lateGraceMinutes,
      earlyLeaveGraceMinutes:
          earlyLeaveGraceMinutes ?? this.earlyLeaveGraceMinutes,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil: effectiveUntil ?? this.effectiveUntil,
      daysJson: daysJson ?? this.daysJson,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<String>(scheduleId.value);
    }
    if (scheduleName.present) {
      map['schedule_name'] = Variable<String>(scheduleName.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (lateGraceMinutes.present) {
      map['late_grace_minutes'] = Variable<int>(lateGraceMinutes.value);
    }
    if (earlyLeaveGraceMinutes.present) {
      map['early_leave_grace_minutes'] =
          Variable<int>(earlyLeaveGraceMinutes.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (effectiveUntil.present) {
      map['effective_until'] = Variable<String>(effectiveUntil.value);
    }
    if (daysJson.present) {
      map['days_json'] = Variable<String>(daysJson.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedScheduleVersionsCompanion(')
          ..write('id: $id, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('scheduleName: $scheduleName, ')
          ..write('version: $version, ')
          ..write('lateGraceMinutes: $lateGraceMinutes, ')
          ..write('earlyLeaveGraceMinutes: $earlyLeaveGraceMinutes, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveUntil: $effectiveUntil, ')
          ..write('daysJson: $daysJson, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceEventTableTable extends AttendanceEventTable
    with TableInfo<$AttendanceEventTableTable, AttendanceEventTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceEventTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientEventIdMeta =
      const VerificationMeta('clientEventId');
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
      'client_event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceIdMeta =
      const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
      'device_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deviceSequenceMeta =
      const VerificationMeta('deviceSequence');
  @override
  late final GeneratedColumn<int> deviceSequence = GeneratedColumn<int>(
      'device_sequence', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _organizationIdMeta =
      const VerificationMeta('organizationId');
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
      'organization_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _employeeIdMeta =
      const VerificationMeta('employeeId');
  @override
  late final GeneratedColumn<String> employeeId = GeneratedColumn<String>(
      'employee_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _eventTypeMeta =
      const VerificationMeta('eventType');
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
      'event_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurredAtMeta =
      const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
      'occurred_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accuracyMMeta =
      const VerificationMeta('accuracyM');
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
      'accuracy_m', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _locationTimestampMeta =
      const VerificationMeta('locationTimestamp');
  @override
  late final GeneratedColumn<DateTime> locationTimestamp =
      GeneratedColumn<DateTime>('location_timestamp', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _locationPlatformMeta =
      const VerificationMeta('locationPlatform');
  @override
  late final GeneratedColumn<String> locationPlatform = GeneratedColumn<String>(
      'location_platform', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _mockLocationStatusMeta =
      const VerificationMeta('mockLocationStatus');
  @override
  late final GeneratedColumn<String> mockLocationStatus =
      GeneratedColumn<String>('mock_location_status', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _geofenceOutcomeMeta =
      const VerificationMeta('geofenceOutcome');
  @override
  late final GeneratedColumn<String> geofenceOutcome = GeneratedColumn<String>(
      'geofence_outcome', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>('verification_status', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _requiresEvidenceMeta =
      const VerificationMeta('requiresEvidence');
  @override
  late final GeneratedColumn<bool> requiresEvidence = GeneratedColumn<bool>(
      'requires_evidence', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("requires_evidence" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _policyVersionIdMeta =
      const VerificationMeta('policyVersionId');
  @override
  late final GeneratedColumn<String> policyVersionId = GeneratedColumn<String>(
      'policy_version_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contextTokenJtiMeta =
      const VerificationMeta('contextTokenJti');
  @override
  late final GeneratedColumn<String> contextTokenJti = GeneratedColumn<String>(
      'context_token_jti', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _localStatusMeta =
      const VerificationMeta('localStatus');
  @override
  late final GeneratedColumn<String> localStatus = GeneratedColumn<String>(
      'local_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _serverEventIdMeta =
      const VerificationMeta('serverEventId');
  @override
  late final GeneratedColumn<String> serverEventId = GeneratedColumn<String>(
      'server_event_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
      'next_retry_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>('last_attempt_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncErrorMeta =
      const VerificationMeta('lastSyncError');
  @override
  late final GeneratedColumn<String> lastSyncError = GeneratedColumn<String>(
      'last_sync_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        clientEventId,
        deviceId,
        deviceSequence,
        organizationId,
        employeeId,
        eventType,
        occurredAt,
        latitude,
        longitude,
        accuracyM,
        locationTimestamp,
        locationPlatform,
        mockLocationStatus,
        geofenceOutcome,
        verificationStatus,
        requiresEvidence,
        policyVersionId,
        contextTokenJti,
        localStatus,
        serverEventId,
        retryCount,
        nextRetryAt,
        lastAttemptAt,
        lastSyncError,
        lastError,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_events';
  @override
  VerificationContext validateIntegrity(
      Insertable<AttendanceEventTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_event_id')) {
      context.handle(
          _clientEventIdMeta,
          clientEventId.isAcceptableOrUnknown(
              data['client_event_id']!, _clientEventIdMeta));
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta,
          deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_sequence')) {
      context.handle(
          _deviceSequenceMeta,
          deviceSequence.isAcceptableOrUnknown(
              data['device_sequence']!, _deviceSequenceMeta));
    } else if (isInserting) {
      context.missing(_deviceSequenceMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
          _organizationIdMeta,
          organizationId.isAcceptableOrUnknown(
              data['organization_id']!, _organizationIdMeta));
    }
    if (data.containsKey('employee_id')) {
      context.handle(
          _employeeIdMeta,
          employeeId.isAcceptableOrUnknown(
              data['employee_id']!, _employeeIdMeta));
    } else if (isInserting) {
      context.missing(_employeeIdMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(_eventTypeMeta,
          eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta));
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta,
          occurredAt.isAcceptableOrUnknown(
              data['occurred_at']!, _occurredAtMeta));
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(_accuracyMMeta,
          accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta));
    }
    if (data.containsKey('location_timestamp')) {
      context.handle(
          _locationTimestampMeta,
          locationTimestamp.isAcceptableOrUnknown(
              data['location_timestamp']!, _locationTimestampMeta));
    }
    if (data.containsKey('location_platform')) {
      context.handle(
          _locationPlatformMeta,
          locationPlatform.isAcceptableOrUnknown(
              data['location_platform']!, _locationPlatformMeta));
    }
    if (data.containsKey('mock_location_status')) {
      context.handle(
          _mockLocationStatusMeta,
          mockLocationStatus.isAcceptableOrUnknown(
              data['mock_location_status']!, _mockLocationStatusMeta));
    }
    if (data.containsKey('geofence_outcome')) {
      context.handle(
          _geofenceOutcomeMeta,
          geofenceOutcome.isAcceptableOrUnknown(
              data['geofence_outcome']!, _geofenceOutcomeMeta));
    }
    if (data.containsKey('verification_status')) {
      context.handle(
          _verificationStatusMeta,
          verificationStatus.isAcceptableOrUnknown(
              data['verification_status']!, _verificationStatusMeta));
    }
    if (data.containsKey('requires_evidence')) {
      context.handle(
          _requiresEvidenceMeta,
          requiresEvidence.isAcceptableOrUnknown(
              data['requires_evidence']!, _requiresEvidenceMeta));
    }
    if (data.containsKey('policy_version_id')) {
      context.handle(
          _policyVersionIdMeta,
          policyVersionId.isAcceptableOrUnknown(
              data['policy_version_id']!, _policyVersionIdMeta));
    } else if (isInserting) {
      context.missing(_policyVersionIdMeta);
    }
    if (data.containsKey('context_token_jti')) {
      context.handle(
          _contextTokenJtiMeta,
          contextTokenJti.isAcceptableOrUnknown(
              data['context_token_jti']!, _contextTokenJtiMeta));
    }
    if (data.containsKey('local_status')) {
      context.handle(
          _localStatusMeta,
          localStatus.isAcceptableOrUnknown(
              data['local_status']!, _localStatusMeta));
    }
    if (data.containsKey('server_event_id')) {
      context.handle(
          _serverEventIdMeta,
          serverEventId.isAcceptableOrUnknown(
              data['server_event_id']!, _serverEventIdMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('last_sync_error')) {
      context.handle(
          _lastSyncErrorMeta,
          lastSyncError.isAcceptableOrUnknown(
              data['last_sync_error']!, _lastSyncErrorMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientEventId};
  @override
  AttendanceEventTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceEventTableData(
      clientEventId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_event_id'])!,
      deviceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      deviceSequence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}device_sequence'])!,
      organizationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_id'])!,
      employeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_id'])!,
      eventType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_type'])!,
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}occurred_at'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      accuracyM: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy_m']),
      locationTimestamp: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}location_timestamp']),
      locationPlatform: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}location_platform']),
      mockLocationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}mock_location_status']),
      geofenceOutcome: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}geofence_outcome']),
      verificationStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}verification_status']),
      requiresEvidence: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}requires_evidence'])!,
      policyVersionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}policy_version_id'])!,
      contextTokenJti: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}context_token_jti']),
      localStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_status'])!,
      serverEventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}server_event_id']),
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      nextRetryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_retry_at']),
      lastAttemptAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_at']),
      lastSyncError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_sync_error']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AttendanceEventTableTable createAlias(String alias) {
    return $AttendanceEventTableTable(attachedDatabase, alias);
  }
}

class AttendanceEventTableData extends DataClass
    implements Insertable<AttendanceEventTableData> {
  final String clientEventId;
  final String deviceId;
  final int deviceSequence;
  final String organizationId;
  final String employeeId;
  final String eventType;
  final DateTime occurredAt;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;
  final DateTime? locationTimestamp;
  final String? locationPlatform;
  final String? mockLocationStatus;
  final String? geofenceOutcome;
  final String? verificationStatus;
  final bool requiresEvidence;
  final String policyVersionId;
  final String? contextTokenJti;
  final String localStatus;
  final String? serverEventId;
  final int retryCount;
  final DateTime? nextRetryAt;
  final DateTime? lastAttemptAt;
  final String? lastSyncError;
  final String? lastError;
  final DateTime createdAt;
  const AttendanceEventTableData(
      {required this.clientEventId,
      required this.deviceId,
      required this.deviceSequence,
      required this.organizationId,
      required this.employeeId,
      required this.eventType,
      required this.occurredAt,
      this.latitude,
      this.longitude,
      this.accuracyM,
      this.locationTimestamp,
      this.locationPlatform,
      this.mockLocationStatus,
      this.geofenceOutcome,
      this.verificationStatus,
      required this.requiresEvidence,
      required this.policyVersionId,
      this.contextTokenJti,
      required this.localStatus,
      this.serverEventId,
      required this.retryCount,
      this.nextRetryAt,
      this.lastAttemptAt,
      this.lastSyncError,
      this.lastError,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_event_id'] = Variable<String>(clientEventId);
    map['device_id'] = Variable<String>(deviceId);
    map['device_sequence'] = Variable<int>(deviceSequence);
    map['organization_id'] = Variable<String>(organizationId);
    map['employee_id'] = Variable<String>(employeeId);
    map['event_type'] = Variable<String>(eventType);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyM != null) {
      map['accuracy_m'] = Variable<double>(accuracyM);
    }
    if (!nullToAbsent || locationTimestamp != null) {
      map['location_timestamp'] = Variable<DateTime>(locationTimestamp);
    }
    if (!nullToAbsent || locationPlatform != null) {
      map['location_platform'] = Variable<String>(locationPlatform);
    }
    if (!nullToAbsent || mockLocationStatus != null) {
      map['mock_location_status'] = Variable<String>(mockLocationStatus);
    }
    if (!nullToAbsent || geofenceOutcome != null) {
      map['geofence_outcome'] = Variable<String>(geofenceOutcome);
    }
    if (!nullToAbsent || verificationStatus != null) {
      map['verification_status'] = Variable<String>(verificationStatus);
    }
    map['requires_evidence'] = Variable<bool>(requiresEvidence);
    map['policy_version_id'] = Variable<String>(policyVersionId);
    if (!nullToAbsent || contextTokenJti != null) {
      map['context_token_jti'] = Variable<String>(contextTokenJti);
    }
    map['local_status'] = Variable<String>(localStatus);
    if (!nullToAbsent || serverEventId != null) {
      map['server_event_id'] = Variable<String>(serverEventId);
    }
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastSyncError != null) {
      map['last_sync_error'] = Variable<String>(lastSyncError);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttendanceEventTableCompanion toCompanion(bool nullToAbsent) {
    return AttendanceEventTableCompanion(
      clientEventId: Value(clientEventId),
      deviceId: Value(deviceId),
      deviceSequence: Value(deviceSequence),
      organizationId: Value(organizationId),
      employeeId: Value(employeeId),
      eventType: Value(eventType),
      occurredAt: Value(occurredAt),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyM: accuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyM),
      locationTimestamp: locationTimestamp == null && nullToAbsent
          ? const Value.absent()
          : Value(locationTimestamp),
      locationPlatform: locationPlatform == null && nullToAbsent
          ? const Value.absent()
          : Value(locationPlatform),
      mockLocationStatus: mockLocationStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(mockLocationStatus),
      geofenceOutcome: geofenceOutcome == null && nullToAbsent
          ? const Value.absent()
          : Value(geofenceOutcome),
      verificationStatus: verificationStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(verificationStatus),
      requiresEvidence: Value(requiresEvidence),
      policyVersionId: Value(policyVersionId),
      contextTokenJti: contextTokenJti == null && nullToAbsent
          ? const Value.absent()
          : Value(contextTokenJti),
      localStatus: Value(localStatus),
      serverEventId: serverEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverEventId),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastSyncError: lastSyncError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncError),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory AttendanceEventTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceEventTableData(
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceSequence: serializer.fromJson<int>(json['deviceSequence']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      employeeId: serializer.fromJson<String>(json['employeeId']),
      eventType: serializer.fromJson<String>(json['eventType']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyM: serializer.fromJson<double?>(json['accuracyM']),
      locationTimestamp:
          serializer.fromJson<DateTime?>(json['locationTimestamp']),
      locationPlatform: serializer.fromJson<String?>(json['locationPlatform']),
      mockLocationStatus:
          serializer.fromJson<String?>(json['mockLocationStatus']),
      geofenceOutcome: serializer.fromJson<String?>(json['geofenceOutcome']),
      verificationStatus:
          serializer.fromJson<String?>(json['verificationStatus']),
      requiresEvidence: serializer.fromJson<bool>(json['requiresEvidence']),
      policyVersionId: serializer.fromJson<String>(json['policyVersionId']),
      contextTokenJti: serializer.fromJson<String?>(json['contextTokenJti']),
      localStatus: serializer.fromJson<String>(json['localStatus']),
      serverEventId: serializer.fromJson<String?>(json['serverEventId']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastSyncError: serializer.fromJson<String?>(json['lastSyncError']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientEventId': serializer.toJson<String>(clientEventId),
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceSequence': serializer.toJson<int>(deviceSequence),
      'organizationId': serializer.toJson<String>(organizationId),
      'employeeId': serializer.toJson<String>(employeeId),
      'eventType': serializer.toJson<String>(eventType),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyM': serializer.toJson<double?>(accuracyM),
      'locationTimestamp': serializer.toJson<DateTime?>(locationTimestamp),
      'locationPlatform': serializer.toJson<String?>(locationPlatform),
      'mockLocationStatus': serializer.toJson<String?>(mockLocationStatus),
      'geofenceOutcome': serializer.toJson<String?>(geofenceOutcome),
      'verificationStatus': serializer.toJson<String?>(verificationStatus),
      'requiresEvidence': serializer.toJson<bool>(requiresEvidence),
      'policyVersionId': serializer.toJson<String>(policyVersionId),
      'contextTokenJti': serializer.toJson<String?>(contextTokenJti),
      'localStatus': serializer.toJson<String>(localStatus),
      'serverEventId': serializer.toJson<String?>(serverEventId),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastSyncError': serializer.toJson<String?>(lastSyncError),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttendanceEventTableData copyWith(
          {String? clientEventId,
          String? deviceId,
          int? deviceSequence,
          String? organizationId,
          String? employeeId,
          String? eventType,
          DateTime? occurredAt,
          Value<double?> latitude = const Value.absent(),
          Value<double?> longitude = const Value.absent(),
          Value<double?> accuracyM = const Value.absent(),
          Value<DateTime?> locationTimestamp = const Value.absent(),
          Value<String?> locationPlatform = const Value.absent(),
          Value<String?> mockLocationStatus = const Value.absent(),
          Value<String?> geofenceOutcome = const Value.absent(),
          Value<String?> verificationStatus = const Value.absent(),
          bool? requiresEvidence,
          String? policyVersionId,
          Value<String?> contextTokenJti = const Value.absent(),
          String? localStatus,
          Value<String?> serverEventId = const Value.absent(),
          int? retryCount,
          Value<DateTime?> nextRetryAt = const Value.absent(),
          Value<DateTime?> lastAttemptAt = const Value.absent(),
          Value<String?> lastSyncError = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          DateTime? createdAt}) =>
      AttendanceEventTableData(
        clientEventId: clientEventId ?? this.clientEventId,
        deviceId: deviceId ?? this.deviceId,
        deviceSequence: deviceSequence ?? this.deviceSequence,
        organizationId: organizationId ?? this.organizationId,
        employeeId: employeeId ?? this.employeeId,
        eventType: eventType ?? this.eventType,
        occurredAt: occurredAt ?? this.occurredAt,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        accuracyM: accuracyM.present ? accuracyM.value : this.accuracyM,
        locationTimestamp: locationTimestamp.present
            ? locationTimestamp.value
            : this.locationTimestamp,
        locationPlatform: locationPlatform.present
            ? locationPlatform.value
            : this.locationPlatform,
        mockLocationStatus: mockLocationStatus.present
            ? mockLocationStatus.value
            : this.mockLocationStatus,
        geofenceOutcome: geofenceOutcome.present
            ? geofenceOutcome.value
            : this.geofenceOutcome,
        verificationStatus: verificationStatus.present
            ? verificationStatus.value
            : this.verificationStatus,
        requiresEvidence: requiresEvidence ?? this.requiresEvidence,
        policyVersionId: policyVersionId ?? this.policyVersionId,
        contextTokenJti: contextTokenJti.present
            ? contextTokenJti.value
            : this.contextTokenJti,
        localStatus: localStatus ?? this.localStatus,
        serverEventId:
            serverEventId.present ? serverEventId.value : this.serverEventId,
        retryCount: retryCount ?? this.retryCount,
        nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        lastSyncError:
            lastSyncError.present ? lastSyncError.value : this.lastSyncError,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAt: createdAt ?? this.createdAt,
      );
  AttendanceEventTableData copyWithCompanion(
      AttendanceEventTableCompanion data) {
    return AttendanceEventTableData(
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceSequence: data.deviceSequence.present
          ? data.deviceSequence.value
          : this.deviceSequence,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      employeeId:
          data.employeeId.present ? data.employeeId.value : this.employeeId,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      locationTimestamp: data.locationTimestamp.present
          ? data.locationTimestamp.value
          : this.locationTimestamp,
      locationPlatform: data.locationPlatform.present
          ? data.locationPlatform.value
          : this.locationPlatform,
      mockLocationStatus: data.mockLocationStatus.present
          ? data.mockLocationStatus.value
          : this.mockLocationStatus,
      geofenceOutcome: data.geofenceOutcome.present
          ? data.geofenceOutcome.value
          : this.geofenceOutcome,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      requiresEvidence: data.requiresEvidence.present
          ? data.requiresEvidence.value
          : this.requiresEvidence,
      policyVersionId: data.policyVersionId.present
          ? data.policyVersionId.value
          : this.policyVersionId,
      contextTokenJti: data.contextTokenJti.present
          ? data.contextTokenJti.value
          : this.contextTokenJti,
      localStatus:
          data.localStatus.present ? data.localStatus.value : this.localStatus,
      serverEventId: data.serverEventId.present
          ? data.serverEventId.value
          : this.serverEventId,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastSyncError: data.lastSyncError.present
          ? data.lastSyncError.value
          : this.lastSyncError,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceEventTableData(')
          ..write('clientEventId: $clientEventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceSequence: $deviceSequence, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('eventType: $eventType, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('locationTimestamp: $locationTimestamp, ')
          ..write('locationPlatform: $locationPlatform, ')
          ..write('mockLocationStatus: $mockLocationStatus, ')
          ..write('geofenceOutcome: $geofenceOutcome, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('requiresEvidence: $requiresEvidence, ')
          ..write('policyVersionId: $policyVersionId, ')
          ..write('contextTokenJti: $contextTokenJti, ')
          ..write('localStatus: $localStatus, ')
          ..write('serverEventId: $serverEventId, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastSyncError: $lastSyncError, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        clientEventId,
        deviceId,
        deviceSequence,
        organizationId,
        employeeId,
        eventType,
        occurredAt,
        latitude,
        longitude,
        accuracyM,
        locationTimestamp,
        locationPlatform,
        mockLocationStatus,
        geofenceOutcome,
        verificationStatus,
        requiresEvidence,
        policyVersionId,
        contextTokenJti,
        localStatus,
        serverEventId,
        retryCount,
        nextRetryAt,
        lastAttemptAt,
        lastSyncError,
        lastError,
        createdAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceEventTableData &&
          other.clientEventId == this.clientEventId &&
          other.deviceId == this.deviceId &&
          other.deviceSequence == this.deviceSequence &&
          other.organizationId == this.organizationId &&
          other.employeeId == this.employeeId &&
          other.eventType == this.eventType &&
          other.occurredAt == this.occurredAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.locationTimestamp == this.locationTimestamp &&
          other.locationPlatform == this.locationPlatform &&
          other.mockLocationStatus == this.mockLocationStatus &&
          other.geofenceOutcome == this.geofenceOutcome &&
          other.verificationStatus == this.verificationStatus &&
          other.requiresEvidence == this.requiresEvidence &&
          other.policyVersionId == this.policyVersionId &&
          other.contextTokenJti == this.contextTokenJti &&
          other.localStatus == this.localStatus &&
          other.serverEventId == this.serverEventId &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastSyncError == this.lastSyncError &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class AttendanceEventTableCompanion
    extends UpdateCompanion<AttendanceEventTableData> {
  final Value<String> clientEventId;
  final Value<String> deviceId;
  final Value<int> deviceSequence;
  final Value<String> organizationId;
  final Value<String> employeeId;
  final Value<String> eventType;
  final Value<DateTime> occurredAt;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyM;
  final Value<DateTime?> locationTimestamp;
  final Value<String?> locationPlatform;
  final Value<String?> mockLocationStatus;
  final Value<String?> geofenceOutcome;
  final Value<String?> verificationStatus;
  final Value<bool> requiresEvidence;
  final Value<String> policyVersionId;
  final Value<String?> contextTokenJti;
  final Value<String> localStatus;
  final Value<String?> serverEventId;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastSyncError;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttendanceEventTableCompanion({
    this.clientEventId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceSequence = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.employeeId = const Value.absent(),
    this.eventType = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.locationTimestamp = const Value.absent(),
    this.locationPlatform = const Value.absent(),
    this.mockLocationStatus = const Value.absent(),
    this.geofenceOutcome = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.requiresEvidence = const Value.absent(),
    this.policyVersionId = const Value.absent(),
    this.contextTokenJti = const Value.absent(),
    this.localStatus = const Value.absent(),
    this.serverEventId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastSyncError = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceEventTableCompanion.insert({
    required String clientEventId,
    required String deviceId,
    required int deviceSequence,
    this.organizationId = const Value.absent(),
    required String employeeId,
    required String eventType,
    required DateTime occurredAt,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.locationTimestamp = const Value.absent(),
    this.locationPlatform = const Value.absent(),
    this.mockLocationStatus = const Value.absent(),
    this.geofenceOutcome = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.requiresEvidence = const Value.absent(),
    required String policyVersionId,
    this.contextTokenJti = const Value.absent(),
    this.localStatus = const Value.absent(),
    this.serverEventId = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastSyncError = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : clientEventId = Value(clientEventId),
        deviceId = Value(deviceId),
        deviceSequence = Value(deviceSequence),
        employeeId = Value(employeeId),
        eventType = Value(eventType),
        occurredAt = Value(occurredAt),
        policyVersionId = Value(policyVersionId),
        createdAt = Value(createdAt);
  static Insertable<AttendanceEventTableData> custom({
    Expression<String>? clientEventId,
    Expression<String>? deviceId,
    Expression<int>? deviceSequence,
    Expression<String>? organizationId,
    Expression<String>? employeeId,
    Expression<String>? eventType,
    Expression<DateTime>? occurredAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<DateTime>? locationTimestamp,
    Expression<String>? locationPlatform,
    Expression<String>? mockLocationStatus,
    Expression<String>? geofenceOutcome,
    Expression<String>? verificationStatus,
    Expression<bool>? requiresEvidence,
    Expression<String>? policyVersionId,
    Expression<String>? contextTokenJti,
    Expression<String>? localStatus,
    Expression<String>? serverEventId,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? lastSyncError,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceSequence != null) 'device_sequence': deviceSequence,
      if (organizationId != null) 'organization_id': organizationId,
      if (employeeId != null) 'employee_id': employeeId,
      if (eventType != null) 'event_type': eventType,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (locationTimestamp != null) 'location_timestamp': locationTimestamp,
      if (locationPlatform != null) 'location_platform': locationPlatform,
      if (mockLocationStatus != null)
        'mock_location_status': mockLocationStatus,
      if (geofenceOutcome != null) 'geofence_outcome': geofenceOutcome,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (requiresEvidence != null) 'requires_evidence': requiresEvidence,
      if (policyVersionId != null) 'policy_version_id': policyVersionId,
      if (contextTokenJti != null) 'context_token_jti': contextTokenJti,
      if (localStatus != null) 'local_status': localStatus,
      if (serverEventId != null) 'server_event_id': serverEventId,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastSyncError != null) 'last_sync_error': lastSyncError,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceEventTableCompanion copyWith(
      {Value<String>? clientEventId,
      Value<String>? deviceId,
      Value<int>? deviceSequence,
      Value<String>? organizationId,
      Value<String>? employeeId,
      Value<String>? eventType,
      Value<DateTime>? occurredAt,
      Value<double?>? latitude,
      Value<double?>? longitude,
      Value<double?>? accuracyM,
      Value<DateTime?>? locationTimestamp,
      Value<String?>? locationPlatform,
      Value<String?>? mockLocationStatus,
      Value<String?>? geofenceOutcome,
      Value<String?>? verificationStatus,
      Value<bool>? requiresEvidence,
      Value<String>? policyVersionId,
      Value<String?>? contextTokenJti,
      Value<String>? localStatus,
      Value<String?>? serverEventId,
      Value<int>? retryCount,
      Value<DateTime?>? nextRetryAt,
      Value<DateTime?>? lastAttemptAt,
      Value<String?>? lastSyncError,
      Value<String?>? lastError,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return AttendanceEventTableCompanion(
      clientEventId: clientEventId ?? this.clientEventId,
      deviceId: deviceId ?? this.deviceId,
      deviceSequence: deviceSequence ?? this.deviceSequence,
      organizationId: organizationId ?? this.organizationId,
      employeeId: employeeId ?? this.employeeId,
      eventType: eventType ?? this.eventType,
      occurredAt: occurredAt ?? this.occurredAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      locationTimestamp: locationTimestamp ?? this.locationTimestamp,
      locationPlatform: locationPlatform ?? this.locationPlatform,
      mockLocationStatus: mockLocationStatus ?? this.mockLocationStatus,
      geofenceOutcome: geofenceOutcome ?? this.geofenceOutcome,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      requiresEvidence: requiresEvidence ?? this.requiresEvidence,
      policyVersionId: policyVersionId ?? this.policyVersionId,
      contextTokenJti: contextTokenJti ?? this.contextTokenJti,
      localStatus: localStatus ?? this.localStatus,
      serverEventId: serverEventId ?? this.serverEventId,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastSyncError: lastSyncError ?? this.lastSyncError,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceSequence.present) {
      map['device_sequence'] = Variable<int>(deviceSequence.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (employeeId.present) {
      map['employee_id'] = Variable<String>(employeeId.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (locationTimestamp.present) {
      map['location_timestamp'] = Variable<DateTime>(locationTimestamp.value);
    }
    if (locationPlatform.present) {
      map['location_platform'] = Variable<String>(locationPlatform.value);
    }
    if (mockLocationStatus.present) {
      map['mock_location_status'] = Variable<String>(mockLocationStatus.value);
    }
    if (geofenceOutcome.present) {
      map['geofence_outcome'] = Variable<String>(geofenceOutcome.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (requiresEvidence.present) {
      map['requires_evidence'] = Variable<bool>(requiresEvidence.value);
    }
    if (policyVersionId.present) {
      map['policy_version_id'] = Variable<String>(policyVersionId.value);
    }
    if (contextTokenJti.present) {
      map['context_token_jti'] = Variable<String>(contextTokenJti.value);
    }
    if (localStatus.present) {
      map['local_status'] = Variable<String>(localStatus.value);
    }
    if (serverEventId.present) {
      map['server_event_id'] = Variable<String>(serverEventId.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastSyncError.present) {
      map['last_sync_error'] = Variable<String>(lastSyncError.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceEventTableCompanion(')
          ..write('clientEventId: $clientEventId, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceSequence: $deviceSequence, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('eventType: $eventType, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('locationTimestamp: $locationTimestamp, ')
          ..write('locationPlatform: $locationPlatform, ')
          ..write('mockLocationStatus: $mockLocationStatus, ')
          ..write('geofenceOutcome: $geofenceOutcome, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('requiresEvidence: $requiresEvidence, ')
          ..write('policyVersionId: $policyVersionId, ')
          ..write('contextTokenJti: $contextTokenJti, ')
          ..write('localStatus: $localStatus, ')
          ..write('serverEventId: $serverEventId, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastSyncError: $lastSyncError, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAttendanceContextsTable extends CachedAttendanceContexts
    with TableInfo<$CachedAttendanceContextsTable, CachedAttendanceContext> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAttendanceContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _jtiMeta = const VerificationMeta('jti');
  @override
  late final GeneratedColumn<String> jti = GeneratedColumn<String>(
      'jti', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationIdMeta =
      const VerificationMeta('organizationId');
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
      'organization_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _employeeIdMeta =
      const VerificationMeta('employeeId');
  @override
  late final GeneratedColumn<String> employeeId = GeneratedColumn<String>(
      'employee_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _branchIdMeta =
      const VerificationMeta('branchId');
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
      'branch_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _policyVersionIdMeta =
      const VerificationMeta('policyVersionId');
  @override
  late final GeneratedColumn<String> policyVersionId = GeneratedColumn<String>(
      'policy_version_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scheduleVersionIdMeta =
      const VerificationMeta('scheduleVersionId');
  @override
  late final GeneratedColumn<String> scheduleVersionId =
      GeneratedColumn<String>('schedule_version_id', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta =
      const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
      'expires_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _serverTimeOffsetMsMeta =
      const VerificationMeta('serverTimeOffsetMs');
  @override
  late final GeneratedColumn<int> serverTimeOffsetMs = GeneratedColumn<int>(
      'server_time_offset_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _cachedAtMeta =
      const VerificationMeta('cachedAt');
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
      'cached_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        jti,
        organizationId,
        employeeId,
        branchId,
        policyVersionId,
        scheduleVersionId,
        expiresAt,
        serverTimeOffsetMs,
        cachedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_attendance_contexts';
  @override
  VerificationContext validateIntegrity(
      Insertable<CachedAttendanceContext> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('jti')) {
      context.handle(
          _jtiMeta, jti.isAcceptableOrUnknown(data['jti']!, _jtiMeta));
    } else if (isInserting) {
      context.missing(_jtiMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
          _organizationIdMeta,
          organizationId.isAcceptableOrUnknown(
              data['organization_id']!, _organizationIdMeta));
    }
    if (data.containsKey('employee_id')) {
      context.handle(
          _employeeIdMeta,
          employeeId.isAcceptableOrUnknown(
              data['employee_id']!, _employeeIdMeta));
    } else if (isInserting) {
      context.missing(_employeeIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(_branchIdMeta,
          branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta));
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('policy_version_id')) {
      context.handle(
          _policyVersionIdMeta,
          policyVersionId.isAcceptableOrUnknown(
              data['policy_version_id']!, _policyVersionIdMeta));
    } else if (isInserting) {
      context.missing(_policyVersionIdMeta);
    }
    if (data.containsKey('schedule_version_id')) {
      context.handle(
          _scheduleVersionIdMeta,
          scheduleVersionId.isAcceptableOrUnknown(
              data['schedule_version_id']!, _scheduleVersionIdMeta));
    } else if (isInserting) {
      context.missing(_scheduleVersionIdMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta,
          expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('server_time_offset_ms')) {
      context.handle(
          _serverTimeOffsetMsMeta,
          serverTimeOffsetMs.isAcceptableOrUnknown(
              data['server_time_offset_ms']!, _serverTimeOffsetMsMeta));
    }
    if (data.containsKey('cached_at')) {
      context.handle(_cachedAtMeta,
          cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta));
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {jti};
  @override
  CachedAttendanceContext map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAttendanceContext(
      jti: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}jti'])!,
      organizationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_id'])!,
      employeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_id'])!,
      branchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}branch_id'])!,
      policyVersionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}policy_version_id'])!,
      scheduleVersionId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}schedule_version_id'])!,
      expiresAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expires_at'])!,
      serverTimeOffsetMs: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}server_time_offset_ms'])!,
      cachedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cached_at'])!,
    );
  }

  @override
  $CachedAttendanceContextsTable createAlias(String alias) {
    return $CachedAttendanceContextsTable(attachedDatabase, alias);
  }
}

class CachedAttendanceContext extends DataClass
    implements Insertable<CachedAttendanceContext> {
  final String jti;
  final String organizationId;
  final String employeeId;
  final String branchId;
  final String policyVersionId;
  final String scheduleVersionId;
  final DateTime expiresAt;
  final int serverTimeOffsetMs;
  final DateTime cachedAt;
  const CachedAttendanceContext(
      {required this.jti,
      required this.organizationId,
      required this.employeeId,
      required this.branchId,
      required this.policyVersionId,
      required this.scheduleVersionId,
      required this.expiresAt,
      required this.serverTimeOffsetMs,
      required this.cachedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['jti'] = Variable<String>(jti);
    map['organization_id'] = Variable<String>(organizationId);
    map['employee_id'] = Variable<String>(employeeId);
    map['branch_id'] = Variable<String>(branchId);
    map['policy_version_id'] = Variable<String>(policyVersionId);
    map['schedule_version_id'] = Variable<String>(scheduleVersionId);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['server_time_offset_ms'] = Variable<int>(serverTimeOffsetMs);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedAttendanceContextsCompanion toCompanion(bool nullToAbsent) {
    return CachedAttendanceContextsCompanion(
      jti: Value(jti),
      organizationId: Value(organizationId),
      employeeId: Value(employeeId),
      branchId: Value(branchId),
      policyVersionId: Value(policyVersionId),
      scheduleVersionId: Value(scheduleVersionId),
      expiresAt: Value(expiresAt),
      serverTimeOffsetMs: Value(serverTimeOffsetMs),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedAttendanceContext.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAttendanceContext(
      jti: serializer.fromJson<String>(json['jti']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      employeeId: serializer.fromJson<String>(json['employeeId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      policyVersionId: serializer.fromJson<String>(json['policyVersionId']),
      scheduleVersionId: serializer.fromJson<String>(json['scheduleVersionId']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      serverTimeOffsetMs: serializer.fromJson<int>(json['serverTimeOffsetMs']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'jti': serializer.toJson<String>(jti),
      'organizationId': serializer.toJson<String>(organizationId),
      'employeeId': serializer.toJson<String>(employeeId),
      'branchId': serializer.toJson<String>(branchId),
      'policyVersionId': serializer.toJson<String>(policyVersionId),
      'scheduleVersionId': serializer.toJson<String>(scheduleVersionId),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'serverTimeOffsetMs': serializer.toJson<int>(serverTimeOffsetMs),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedAttendanceContext copyWith(
          {String? jti,
          String? organizationId,
          String? employeeId,
          String? branchId,
          String? policyVersionId,
          String? scheduleVersionId,
          DateTime? expiresAt,
          int? serverTimeOffsetMs,
          DateTime? cachedAt}) =>
      CachedAttendanceContext(
        jti: jti ?? this.jti,
        organizationId: organizationId ?? this.organizationId,
        employeeId: employeeId ?? this.employeeId,
        branchId: branchId ?? this.branchId,
        policyVersionId: policyVersionId ?? this.policyVersionId,
        scheduleVersionId: scheduleVersionId ?? this.scheduleVersionId,
        expiresAt: expiresAt ?? this.expiresAt,
        serverTimeOffsetMs: serverTimeOffsetMs ?? this.serverTimeOffsetMs,
        cachedAt: cachedAt ?? this.cachedAt,
      );
  CachedAttendanceContext copyWithCompanion(
      CachedAttendanceContextsCompanion data) {
    return CachedAttendanceContext(
      jti: data.jti.present ? data.jti.value : this.jti,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      employeeId:
          data.employeeId.present ? data.employeeId.value : this.employeeId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      policyVersionId: data.policyVersionId.present
          ? data.policyVersionId.value
          : this.policyVersionId,
      scheduleVersionId: data.scheduleVersionId.present
          ? data.scheduleVersionId.value
          : this.scheduleVersionId,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      serverTimeOffsetMs: data.serverTimeOffsetMs.present
          ? data.serverTimeOffsetMs.value
          : this.serverTimeOffsetMs,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAttendanceContext(')
          ..write('jti: $jti, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('branchId: $branchId, ')
          ..write('policyVersionId: $policyVersionId, ')
          ..write('scheduleVersionId: $scheduleVersionId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('serverTimeOffsetMs: $serverTimeOffsetMs, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      jti,
      organizationId,
      employeeId,
      branchId,
      policyVersionId,
      scheduleVersionId,
      expiresAt,
      serverTimeOffsetMs,
      cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAttendanceContext &&
          other.jti == this.jti &&
          other.organizationId == this.organizationId &&
          other.employeeId == this.employeeId &&
          other.branchId == this.branchId &&
          other.policyVersionId == this.policyVersionId &&
          other.scheduleVersionId == this.scheduleVersionId &&
          other.expiresAt == this.expiresAt &&
          other.serverTimeOffsetMs == this.serverTimeOffsetMs &&
          other.cachedAt == this.cachedAt);
}

class CachedAttendanceContextsCompanion
    extends UpdateCompanion<CachedAttendanceContext> {
  final Value<String> jti;
  final Value<String> organizationId;
  final Value<String> employeeId;
  final Value<String> branchId;
  final Value<String> policyVersionId;
  final Value<String> scheduleVersionId;
  final Value<DateTime> expiresAt;
  final Value<int> serverTimeOffsetMs;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedAttendanceContextsCompanion({
    this.jti = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.employeeId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.policyVersionId = const Value.absent(),
    this.scheduleVersionId = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.serverTimeOffsetMs = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAttendanceContextsCompanion.insert({
    required String jti,
    this.organizationId = const Value.absent(),
    required String employeeId,
    required String branchId,
    required String policyVersionId,
    required String scheduleVersionId,
    required DateTime expiresAt,
    this.serverTimeOffsetMs = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  })  : jti = Value(jti),
        employeeId = Value(employeeId),
        branchId = Value(branchId),
        policyVersionId = Value(policyVersionId),
        scheduleVersionId = Value(scheduleVersionId),
        expiresAt = Value(expiresAt),
        cachedAt = Value(cachedAt);
  static Insertable<CachedAttendanceContext> custom({
    Expression<String>? jti,
    Expression<String>? organizationId,
    Expression<String>? employeeId,
    Expression<String>? branchId,
    Expression<String>? policyVersionId,
    Expression<String>? scheduleVersionId,
    Expression<DateTime>? expiresAt,
    Expression<int>? serverTimeOffsetMs,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (jti != null) 'jti': jti,
      if (organizationId != null) 'organization_id': organizationId,
      if (employeeId != null) 'employee_id': employeeId,
      if (branchId != null) 'branch_id': branchId,
      if (policyVersionId != null) 'policy_version_id': policyVersionId,
      if (scheduleVersionId != null) 'schedule_version_id': scheduleVersionId,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (serverTimeOffsetMs != null)
        'server_time_offset_ms': serverTimeOffsetMs,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAttendanceContextsCompanion copyWith(
      {Value<String>? jti,
      Value<String>? organizationId,
      Value<String>? employeeId,
      Value<String>? branchId,
      Value<String>? policyVersionId,
      Value<String>? scheduleVersionId,
      Value<DateTime>? expiresAt,
      Value<int>? serverTimeOffsetMs,
      Value<DateTime>? cachedAt,
      Value<int>? rowid}) {
    return CachedAttendanceContextsCompanion(
      jti: jti ?? this.jti,
      organizationId: organizationId ?? this.organizationId,
      employeeId: employeeId ?? this.employeeId,
      branchId: branchId ?? this.branchId,
      policyVersionId: policyVersionId ?? this.policyVersionId,
      scheduleVersionId: scheduleVersionId ?? this.scheduleVersionId,
      expiresAt: expiresAt ?? this.expiresAt,
      serverTimeOffsetMs: serverTimeOffsetMs ?? this.serverTimeOffsetMs,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (jti.present) {
      map['jti'] = Variable<String>(jti.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (employeeId.present) {
      map['employee_id'] = Variable<String>(employeeId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (policyVersionId.present) {
      map['policy_version_id'] = Variable<String>(policyVersionId.value);
    }
    if (scheduleVersionId.present) {
      map['schedule_version_id'] = Variable<String>(scheduleVersionId.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (serverTimeOffsetMs.present) {
      map['server_time_offset_ms'] = Variable<int>(serverTimeOffsetMs.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAttendanceContextsCompanion(')
          ..write('jti: $jti, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('branchId: $branchId, ')
          ..write('policyVersionId: $policyVersionId, ')
          ..write('scheduleVersionId: $scheduleVersionId, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('serverTimeOffsetMs: $serverTimeOffsetMs, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceMetadataTableTable extends DeviceMetadataTable
    with TableInfo<$DeviceMetadataTableTable, DeviceMetadataTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceMetadataTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_metadata';
  @override
  VerificationContext validateIntegrity(
      Insertable<DeviceMetadataTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  DeviceMetadataTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceMetadataTableData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $DeviceMetadataTableTable createAlias(String alias) {
    return $DeviceMetadataTableTable(attachedDatabase, alias);
  }
}

class DeviceMetadataTableData extends DataClass
    implements Insertable<DeviceMetadataTableData> {
  final String key;
  final String value;
  const DeviceMetadataTableData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  DeviceMetadataTableCompanion toCompanion(bool nullToAbsent) {
    return DeviceMetadataTableCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory DeviceMetadataTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceMetadataTableData(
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

  DeviceMetadataTableData copyWith({String? key, String? value}) =>
      DeviceMetadataTableData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  DeviceMetadataTableData copyWithCompanion(DeviceMetadataTableCompanion data) {
    return DeviceMetadataTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceMetadataTableData(')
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
      (other is DeviceMetadataTableData &&
          other.key == this.key &&
          other.value == this.value);
}

class DeviceMetadataTableCompanion
    extends UpdateCompanion<DeviceMetadataTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const DeviceMetadataTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceMetadataTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<DeviceMetadataTableData> custom({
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

  DeviceMetadataTableCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return DeviceMetadataTableCompanion(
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
    return (StringBuffer('DeviceMetadataTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceEvidenceTableTable extends AttendanceEvidenceTable
    with TableInfo<$AttendanceEvidenceTableTable, AttendanceEvidenceTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceEvidenceTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientEventIdMeta =
      const VerificationMeta('clientEventId');
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
      'client_event_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _organizationIdMeta =
      const VerificationMeta('organizationId');
  @override
  late final GeneratedColumn<String> organizationId = GeneratedColumn<String>(
      'organization_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _employeeIdMeta =
      const VerificationMeta('employeeId');
  @override
  late final GeneratedColumn<String> employeeId = GeneratedColumn<String>(
      'employee_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localFilePathMeta =
      const VerificationMeta('localFilePath');
  @override
  late final GeneratedColumn<String> localFilePath = GeneratedColumn<String>(
      'local_file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mimeTypeMeta =
      const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
      'mime_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('image/jpeg'));
  static const VerificationMeta _byteLengthMeta =
      const VerificationMeta('byteLength');
  @override
  late final GeneratedColumn<int> byteLength = GeneratedColumn<int>(
      'byte_length', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sha256HexMeta =
      const VerificationMeta('sha256Hex');
  @override
  late final GeneratedColumn<String> sha256Hex = GeneratedColumn<String>(
      'sha256_hex', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _uploadStatusMeta =
      const VerificationMeta('uploadStatus');
  @override
  late final GeneratedColumn<String> uploadStatus = GeneratedColumn<String>(
      'upload_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  @override
  late final GeneratedColumn<DateTime> nextRetryAt = GeneratedColumn<DateTime>(
      'next_retry_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _capturedAtMeta =
      const VerificationMeta('capturedAt');
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
      'captured_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        clientEventId,
        organizationId,
        employeeId,
        localFilePath,
        mimeType,
        byteLength,
        sha256Hex,
        uploadStatus,
        retryCount,
        nextRetryAt,
        lastError,
        capturedAt,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_evidence';
  @override
  VerificationContext validateIntegrity(
      Insertable<AttendanceEvidenceTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_event_id')) {
      context.handle(
          _clientEventIdMeta,
          clientEventId.isAcceptableOrUnknown(
              data['client_event_id']!, _clientEventIdMeta));
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    if (data.containsKey('organization_id')) {
      context.handle(
          _organizationIdMeta,
          organizationId.isAcceptableOrUnknown(
              data['organization_id']!, _organizationIdMeta));
    }
    if (data.containsKey('employee_id')) {
      context.handle(
          _employeeIdMeta,
          employeeId.isAcceptableOrUnknown(
              data['employee_id']!, _employeeIdMeta));
    } else if (isInserting) {
      context.missing(_employeeIdMeta);
    }
    if (data.containsKey('local_file_path')) {
      context.handle(
          _localFilePathMeta,
          localFilePath.isAcceptableOrUnknown(
              data['local_file_path']!, _localFilePathMeta));
    } else if (isInserting) {
      context.missing(_localFilePathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(_mimeTypeMeta,
          mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta));
    }
    if (data.containsKey('byte_length')) {
      context.handle(
          _byteLengthMeta,
          byteLength.isAcceptableOrUnknown(
              data['byte_length']!, _byteLengthMeta));
    } else if (isInserting) {
      context.missing(_byteLengthMeta);
    }
    if (data.containsKey('sha256_hex')) {
      context.handle(_sha256HexMeta,
          sha256Hex.isAcceptableOrUnknown(data['sha256_hex']!, _sha256HexMeta));
    } else if (isInserting) {
      context.missing(_sha256HexMeta);
    }
    if (data.containsKey('upload_status')) {
      context.handle(
          _uploadStatusMeta,
          uploadStatus.isAcceptableOrUnknown(
              data['upload_status']!, _uploadStatusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('captured_at')) {
      context.handle(
          _capturedAtMeta,
          capturedAt.isAcceptableOrUnknown(
              data['captured_at']!, _capturedAtMeta));
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientEventId};
  @override
  AttendanceEvidenceTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceEvidenceTableData(
      clientEventId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_event_id'])!,
      organizationId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}organization_id'])!,
      employeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_id'])!,
      localFilePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}local_file_path'])!,
      mimeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mime_type'])!,
      byteLength: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}byte_length'])!,
      sha256Hex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sha256_hex'])!,
      uploadStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upload_status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      nextRetryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_retry_at']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      capturedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}captured_at'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AttendanceEvidenceTableTable createAlias(String alias) {
    return $AttendanceEvidenceTableTable(attachedDatabase, alias);
  }
}

class AttendanceEvidenceTableData extends DataClass
    implements Insertable<AttendanceEvidenceTableData> {
  final String clientEventId;
  final String organizationId;
  final String employeeId;
  final String localFilePath;
  final String mimeType;
  final int byteLength;
  final String sha256Hex;
  final String uploadStatus;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastError;
  final DateTime capturedAt;
  final DateTime createdAt;
  const AttendanceEvidenceTableData(
      {required this.clientEventId,
      required this.organizationId,
      required this.employeeId,
      required this.localFilePath,
      required this.mimeType,
      required this.byteLength,
      required this.sha256Hex,
      required this.uploadStatus,
      required this.retryCount,
      this.nextRetryAt,
      this.lastError,
      required this.capturedAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_event_id'] = Variable<String>(clientEventId);
    map['organization_id'] = Variable<String>(organizationId);
    map['employee_id'] = Variable<String>(employeeId);
    map['local_file_path'] = Variable<String>(localFilePath);
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_length'] = Variable<int>(byteLength);
    map['sha256_hex'] = Variable<String>(sha256Hex);
    map['upload_status'] = Variable<String>(uploadStatus);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['captured_at'] = Variable<DateTime>(capturedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttendanceEvidenceTableCompanion toCompanion(bool nullToAbsent) {
    return AttendanceEvidenceTableCompanion(
      clientEventId: Value(clientEventId),
      organizationId: Value(organizationId),
      employeeId: Value(employeeId),
      localFilePath: Value(localFilePath),
      mimeType: Value(mimeType),
      byteLength: Value(byteLength),
      sha256Hex: Value(sha256Hex),
      uploadStatus: Value(uploadStatus),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      capturedAt: Value(capturedAt),
      createdAt: Value(createdAt),
    );
  }

  factory AttendanceEvidenceTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceEvidenceTableData(
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
      organizationId: serializer.fromJson<String>(json['organizationId']),
      employeeId: serializer.fromJson<String>(json['employeeId']),
      localFilePath: serializer.fromJson<String>(json['localFilePath']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteLength: serializer.fromJson<int>(json['byteLength']),
      sha256Hex: serializer.fromJson<String>(json['sha256Hex']),
      uploadStatus: serializer.fromJson<String>(json['uploadStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAt: serializer.fromJson<DateTime?>(json['nextRetryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientEventId': serializer.toJson<String>(clientEventId),
      'organizationId': serializer.toJson<String>(organizationId),
      'employeeId': serializer.toJson<String>(employeeId),
      'localFilePath': serializer.toJson<String>(localFilePath),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteLength': serializer.toJson<int>(byteLength),
      'sha256Hex': serializer.toJson<String>(sha256Hex),
      'uploadStatus': serializer.toJson<String>(uploadStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAt': serializer.toJson<DateTime?>(nextRetryAt),
      'lastError': serializer.toJson<String?>(lastError),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttendanceEvidenceTableData copyWith(
          {String? clientEventId,
          String? organizationId,
          String? employeeId,
          String? localFilePath,
          String? mimeType,
          int? byteLength,
          String? sha256Hex,
          String? uploadStatus,
          int? retryCount,
          Value<DateTime?> nextRetryAt = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          DateTime? capturedAt,
          DateTime? createdAt}) =>
      AttendanceEvidenceTableData(
        clientEventId: clientEventId ?? this.clientEventId,
        organizationId: organizationId ?? this.organizationId,
        employeeId: employeeId ?? this.employeeId,
        localFilePath: localFilePath ?? this.localFilePath,
        mimeType: mimeType ?? this.mimeType,
        byteLength: byteLength ?? this.byteLength,
        sha256Hex: sha256Hex ?? this.sha256Hex,
        uploadStatus: uploadStatus ?? this.uploadStatus,
        retryCount: retryCount ?? this.retryCount,
        nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
        lastError: lastError.present ? lastError.value : this.lastError,
        capturedAt: capturedAt ?? this.capturedAt,
        createdAt: createdAt ?? this.createdAt,
      );
  AttendanceEvidenceTableData copyWithCompanion(
      AttendanceEvidenceTableCompanion data) {
    return AttendanceEvidenceTableData(
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
      organizationId: data.organizationId.present
          ? data.organizationId.value
          : this.organizationId,
      employeeId:
          data.employeeId.present ? data.employeeId.value : this.employeeId,
      localFilePath: data.localFilePath.present
          ? data.localFilePath.value
          : this.localFilePath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteLength:
          data.byteLength.present ? data.byteLength.value : this.byteLength,
      sha256Hex: data.sha256Hex.present ? data.sha256Hex.value : this.sha256Hex,
      uploadStatus: data.uploadStatus.present
          ? data.uploadStatus.value
          : this.uploadStatus,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      capturedAt:
          data.capturedAt.present ? data.capturedAt.value : this.capturedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceEvidenceTableData(')
          ..write('clientEventId: $clientEventId, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteLength: $byteLength, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      clientEventId,
      organizationId,
      employeeId,
      localFilePath,
      mimeType,
      byteLength,
      sha256Hex,
      uploadStatus,
      retryCount,
      nextRetryAt,
      lastError,
      capturedAt,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceEvidenceTableData &&
          other.clientEventId == this.clientEventId &&
          other.organizationId == this.organizationId &&
          other.employeeId == this.employeeId &&
          other.localFilePath == this.localFilePath &&
          other.mimeType == this.mimeType &&
          other.byteLength == this.byteLength &&
          other.sha256Hex == this.sha256Hex &&
          other.uploadStatus == this.uploadStatus &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError &&
          other.capturedAt == this.capturedAt &&
          other.createdAt == this.createdAt);
}

class AttendanceEvidenceTableCompanion
    extends UpdateCompanion<AttendanceEvidenceTableData> {
  final Value<String> clientEventId;
  final Value<String> organizationId;
  final Value<String> employeeId;
  final Value<String> localFilePath;
  final Value<String> mimeType;
  final Value<int> byteLength;
  final Value<String> sha256Hex;
  final Value<String> uploadStatus;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAt;
  final Value<String?> lastError;
  final Value<DateTime> capturedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttendanceEvidenceTableCompanion({
    this.clientEventId = const Value.absent(),
    this.organizationId = const Value.absent(),
    this.employeeId = const Value.absent(),
    this.localFilePath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteLength = const Value.absent(),
    this.sha256Hex = const Value.absent(),
    this.uploadStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceEvidenceTableCompanion.insert({
    required String clientEventId,
    this.organizationId = const Value.absent(),
    required String employeeId,
    required String localFilePath,
    this.mimeType = const Value.absent(),
    required int byteLength,
    required String sha256Hex,
    this.uploadStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime capturedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : clientEventId = Value(clientEventId),
        employeeId = Value(employeeId),
        localFilePath = Value(localFilePath),
        byteLength = Value(byteLength),
        sha256Hex = Value(sha256Hex),
        capturedAt = Value(capturedAt),
        createdAt = Value(createdAt);
  static Insertable<AttendanceEvidenceTableData> custom({
    Expression<String>? clientEventId,
    Expression<String>? organizationId,
    Expression<String>? employeeId,
    Expression<String>? localFilePath,
    Expression<String>? mimeType,
    Expression<int>? byteLength,
    Expression<String>? sha256Hex,
    Expression<String>? uploadStatus,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAt,
    Expression<String>? lastError,
    Expression<DateTime>? capturedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (organizationId != null) 'organization_id': organizationId,
      if (employeeId != null) 'employee_id': employeeId,
      if (localFilePath != null) 'local_file_path': localFilePath,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteLength != null) 'byte_length': byteLength,
      if (sha256Hex != null) 'sha256_hex': sha256Hex,
      if (uploadStatus != null) 'upload_status': uploadStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceEvidenceTableCompanion copyWith(
      {Value<String>? clientEventId,
      Value<String>? organizationId,
      Value<String>? employeeId,
      Value<String>? localFilePath,
      Value<String>? mimeType,
      Value<int>? byteLength,
      Value<String>? sha256Hex,
      Value<String>? uploadStatus,
      Value<int>? retryCount,
      Value<DateTime?>? nextRetryAt,
      Value<String?>? lastError,
      Value<DateTime>? capturedAt,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return AttendanceEvidenceTableCompanion(
      clientEventId: clientEventId ?? this.clientEventId,
      organizationId: organizationId ?? this.organizationId,
      employeeId: employeeId ?? this.employeeId,
      localFilePath: localFilePath ?? this.localFilePath,
      mimeType: mimeType ?? this.mimeType,
      byteLength: byteLength ?? this.byteLength,
      sha256Hex: sha256Hex ?? this.sha256Hex,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
      capturedAt: capturedAt ?? this.capturedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (organizationId.present) {
      map['organization_id'] = Variable<String>(organizationId.value);
    }
    if (employeeId.present) {
      map['employee_id'] = Variable<String>(employeeId.value);
    }
    if (localFilePath.present) {
      map['local_file_path'] = Variable<String>(localFilePath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteLength.present) {
      map['byte_length'] = Variable<int>(byteLength.value);
    }
    if (sha256Hex.present) {
      map['sha256_hex'] = Variable<String>(sha256Hex.value);
    }
    if (uploadStatus.present) {
      map['upload_status'] = Variable<String>(uploadStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<DateTime>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceEvidenceTableCompanion(')
          ..write('clientEventId: $clientEventId, ')
          ..write('organizationId: $organizationId, ')
          ..write('employeeId: $employeeId, ')
          ..write('localFilePath: $localFilePath, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteLength: $byteLength, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('uploadStatus: $uploadStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedEmployeesTable cachedEmployees =
      $CachedEmployeesTable(this);
  late final $CachedBranchPoliciesTable cachedBranchPolicies =
      $CachedBranchPoliciesTable(this);
  late final $CachedScheduleVersionsTable cachedScheduleVersions =
      $CachedScheduleVersionsTable(this);
  late final $AttendanceEventTableTable attendanceEventTable =
      $AttendanceEventTableTable(this);
  late final $CachedAttendanceContextsTable cachedAttendanceContexts =
      $CachedAttendanceContextsTable(this);
  late final $DeviceMetadataTableTable deviceMetadataTable =
      $DeviceMetadataTableTable(this);
  late final $AttendanceEvidenceTableTable attendanceEvidenceTable =
      $AttendanceEvidenceTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        cachedEmployees,
        cachedBranchPolicies,
        cachedScheduleVersions,
        attendanceEventTable,
        cachedAttendanceContexts,
        deviceMetadataTable,
        attendanceEvidenceTable
      ];
}

typedef $$CachedEmployeesTableCreateCompanionBuilder = CachedEmployeesCompanion
    Function({
  required String id,
  required String organizationId,
  required String organizationCode,
  required String organizationName,
  Value<String> organizationTimezone,
  required String employeeNumber,
  required String fullName,
  required String branchId,
  required String branchCode,
  required String branchName,
  required String workScheduleId,
  required String workScheduleName,
  required String status,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$CachedEmployeesTableUpdateCompanionBuilder = CachedEmployeesCompanion
    Function({
  Value<String> id,
  Value<String> organizationId,
  Value<String> organizationCode,
  Value<String> organizationName,
  Value<String> organizationTimezone,
  Value<String> employeeNumber,
  Value<String> fullName,
  Value<String> branchId,
  Value<String> branchCode,
  Value<String> branchName,
  Value<String> workScheduleId,
  Value<String> workScheduleName,
  Value<String> status,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$CachedEmployeesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedEmployeesTable> {
  $$CachedEmployeesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationCode => $composableBuilder(
      column: $table.organizationCode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationName => $composableBuilder(
      column: $table.organizationName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationTimezone => $composableBuilder(
      column: $table.organizationTimezone,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get employeeNumber => $composableBuilder(
      column: $table.employeeNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workScheduleId => $composableBuilder(
      column: $table.workScheduleId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workScheduleName => $composableBuilder(
      column: $table.workScheduleName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedEmployeesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedEmployeesTable> {
  $$CachedEmployeesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationCode => $composableBuilder(
      column: $table.organizationCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationName => $composableBuilder(
      column: $table.organizationName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationTimezone => $composableBuilder(
      column: $table.organizationTimezone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get employeeNumber => $composableBuilder(
      column: $table.employeeNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workScheduleId => $composableBuilder(
      column: $table.workScheduleId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workScheduleName => $composableBuilder(
      column: $table.workScheduleName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedEmployeesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedEmployeesTable> {
  $$CachedEmployeesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
      column: $table.organizationId, builder: (column) => column);

  GeneratedColumn<String> get organizationCode => $composableBuilder(
      column: $table.organizationCode, builder: (column) => column);

  GeneratedColumn<String> get organizationName => $composableBuilder(
      column: $table.organizationName, builder: (column) => column);

  GeneratedColumn<String> get organizationTimezone => $composableBuilder(
      column: $table.organizationTimezone, builder: (column) => column);

  GeneratedColumn<String> get employeeNumber => $composableBuilder(
      column: $table.employeeNumber, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => column);

  GeneratedColumn<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => column);

  GeneratedColumn<String> get workScheduleId => $composableBuilder(
      column: $table.workScheduleId, builder: (column) => column);

  GeneratedColumn<String> get workScheduleName => $composableBuilder(
      column: $table.workScheduleName, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedEmployeesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedEmployeesTable,
    CachedEmployee,
    $$CachedEmployeesTableFilterComposer,
    $$CachedEmployeesTableOrderingComposer,
    $$CachedEmployeesTableAnnotationComposer,
    $$CachedEmployeesTableCreateCompanionBuilder,
    $$CachedEmployeesTableUpdateCompanionBuilder,
    (
      CachedEmployee,
      BaseReferences<_$AppDatabase, $CachedEmployeesTable, CachedEmployee>
    ),
    CachedEmployee,
    PrefetchHooks Function()> {
  $$CachedEmployeesTableTableManager(
      _$AppDatabase db, $CachedEmployeesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedEmployeesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedEmployeesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedEmployeesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> organizationId = const Value.absent(),
            Value<String> organizationCode = const Value.absent(),
            Value<String> organizationName = const Value.absent(),
            Value<String> organizationTimezone = const Value.absent(),
            Value<String> employeeNumber = const Value.absent(),
            Value<String> fullName = const Value.absent(),
            Value<String> branchId = const Value.absent(),
            Value<String> branchCode = const Value.absent(),
            Value<String> branchName = const Value.absent(),
            Value<String> workScheduleId = const Value.absent(),
            Value<String> workScheduleName = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedEmployeesCompanion(
            id: id,
            organizationId: organizationId,
            organizationCode: organizationCode,
            organizationName: organizationName,
            organizationTimezone: organizationTimezone,
            employeeNumber: employeeNumber,
            fullName: fullName,
            branchId: branchId,
            branchCode: branchCode,
            branchName: branchName,
            workScheduleId: workScheduleId,
            workScheduleName: workScheduleName,
            status: status,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String organizationId,
            required String organizationCode,
            required String organizationName,
            Value<String> organizationTimezone = const Value.absent(),
            required String employeeNumber,
            required String fullName,
            required String branchId,
            required String branchCode,
            required String branchName,
            required String workScheduleId,
            required String workScheduleName,
            required String status,
            required DateTime cachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedEmployeesCompanion.insert(
            id: id,
            organizationId: organizationId,
            organizationCode: organizationCode,
            organizationName: organizationName,
            organizationTimezone: organizationTimezone,
            employeeNumber: employeeNumber,
            fullName: fullName,
            branchId: branchId,
            branchCode: branchCode,
            branchName: branchName,
            workScheduleId: workScheduleId,
            workScheduleName: workScheduleName,
            status: status,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedEmployeesTable, CachedEmployee>(table),
                    BaseReferences<_$AppDatabase, $CachedEmployeesTable,
                        CachedEmployee>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedEmployeesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CachedEmployeesTable,
    CachedEmployee,
    $$CachedEmployeesTableFilterComposer,
    $$CachedEmployeesTableOrderingComposer,
    $$CachedEmployeesTableAnnotationComposer,
    $$CachedEmployeesTableCreateCompanionBuilder,
    $$CachedEmployeesTableUpdateCompanionBuilder,
    (
      CachedEmployee,
      BaseReferences<_$AppDatabase, $CachedEmployeesTable, CachedEmployee>
    ),
    CachedEmployee,
    PrefetchHooks Function()>;
typedef $$CachedBranchPoliciesTableCreateCompanionBuilder
    = CachedBranchPoliciesCompanion Function({
  required String id,
  Value<String> organizationId,
  required String branchId,
  required String branchCode,
  required String branchName,
  required int version,
  required double latitude,
  required double longitude,
  required int radiusM,
  required double maxAccuracyM,
  Value<bool> requireSelfie,
  required String effectiveFrom,
  Value<String?> effectiveUntil,
  required String policyHash,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$CachedBranchPoliciesTableUpdateCompanionBuilder
    = CachedBranchPoliciesCompanion Function({
  Value<String> id,
  Value<String> organizationId,
  Value<String> branchId,
  Value<String> branchCode,
  Value<String> branchName,
  Value<int> version,
  Value<double> latitude,
  Value<double> longitude,
  Value<int> radiusM,
  Value<double> maxAccuracyM,
  Value<bool> requireSelfie,
  Value<String> effectiveFrom,
  Value<String?> effectiveUntil,
  Value<String> policyHash,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$CachedBranchPoliciesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedBranchPoliciesTable> {
  $$CachedBranchPoliciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get radiusM => $composableBuilder(
      column: $table.radiusM, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get maxAccuracyM => $composableBuilder(
      column: $table.maxAccuracyM, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get requireSelfie => $composableBuilder(
      column: $table.requireSelfie, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyHash => $composableBuilder(
      column: $table.policyHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedBranchPoliciesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedBranchPoliciesTable> {
  $$CachedBranchPoliciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get radiusM => $composableBuilder(
      column: $table.radiusM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get maxAccuracyM => $composableBuilder(
      column: $table.maxAccuracyM,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get requireSelfie => $composableBuilder(
      column: $table.requireSelfie,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyHash => $composableBuilder(
      column: $table.policyHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedBranchPoliciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedBranchPoliciesTable> {
  $$CachedBranchPoliciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
      column: $table.organizationId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get branchCode => $composableBuilder(
      column: $table.branchCode, builder: (column) => column);

  GeneratedColumn<String> get branchName => $composableBuilder(
      column: $table.branchName, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get radiusM =>
      $composableBuilder(column: $table.radiusM, builder: (column) => column);

  GeneratedColumn<double> get maxAccuracyM => $composableBuilder(
      column: $table.maxAccuracyM, builder: (column) => column);

  GeneratedColumn<bool> get requireSelfie => $composableBuilder(
      column: $table.requireSelfie, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => column);

  GeneratedColumn<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil, builder: (column) => column);

  GeneratedColumn<String> get policyHash => $composableBuilder(
      column: $table.policyHash, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedBranchPoliciesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedBranchPoliciesTable,
    CachedBranchPolicy,
    $$CachedBranchPoliciesTableFilterComposer,
    $$CachedBranchPoliciesTableOrderingComposer,
    $$CachedBranchPoliciesTableAnnotationComposer,
    $$CachedBranchPoliciesTableCreateCompanionBuilder,
    $$CachedBranchPoliciesTableUpdateCompanionBuilder,
    (
      CachedBranchPolicy,
      BaseReferences<_$AppDatabase, $CachedBranchPoliciesTable,
          CachedBranchPolicy>
    ),
    CachedBranchPolicy,
    PrefetchHooks Function()> {
  $$CachedBranchPoliciesTableTableManager(
      _$AppDatabase db, $CachedBranchPoliciesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedBranchPoliciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedBranchPoliciesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedBranchPoliciesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> organizationId = const Value.absent(),
            Value<String> branchId = const Value.absent(),
            Value<String> branchCode = const Value.absent(),
            Value<String> branchName = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<int> radiusM = const Value.absent(),
            Value<double> maxAccuracyM = const Value.absent(),
            Value<bool> requireSelfie = const Value.absent(),
            Value<String> effectiveFrom = const Value.absent(),
            Value<String?> effectiveUntil = const Value.absent(),
            Value<String> policyHash = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedBranchPoliciesCompanion(
            id: id,
            organizationId: organizationId,
            branchId: branchId,
            branchCode: branchCode,
            branchName: branchName,
            version: version,
            latitude: latitude,
            longitude: longitude,
            radiusM: radiusM,
            maxAccuracyM: maxAccuracyM,
            requireSelfie: requireSelfie,
            effectiveFrom: effectiveFrom,
            effectiveUntil: effectiveUntil,
            policyHash: policyHash,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String> organizationId = const Value.absent(),
            required String branchId,
            required String branchCode,
            required String branchName,
            required int version,
            required double latitude,
            required double longitude,
            required int radiusM,
            required double maxAccuracyM,
            Value<bool> requireSelfie = const Value.absent(),
            required String effectiveFrom,
            Value<String?> effectiveUntil = const Value.absent(),
            required String policyHash,
            required DateTime cachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedBranchPoliciesCompanion.insert(
            id: id,
            organizationId: organizationId,
            branchId: branchId,
            branchCode: branchCode,
            branchName: branchName,
            version: version,
            latitude: latitude,
            longitude: longitude,
            radiusM: radiusM,
            maxAccuracyM: maxAccuracyM,
            requireSelfie: requireSelfie,
            effectiveFrom: effectiveFrom,
            effectiveUntil: effectiveUntil,
            policyHash: policyHash,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedBranchPoliciesTable, CachedBranchPolicy>(
                        table),
                    BaseReferences<_$AppDatabase, $CachedBranchPoliciesTable,
                        CachedBranchPolicy>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedBranchPoliciesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $CachedBranchPoliciesTable,
        CachedBranchPolicy,
        $$CachedBranchPoliciesTableFilterComposer,
        $$CachedBranchPoliciesTableOrderingComposer,
        $$CachedBranchPoliciesTableAnnotationComposer,
        $$CachedBranchPoliciesTableCreateCompanionBuilder,
        $$CachedBranchPoliciesTableUpdateCompanionBuilder,
        (
          CachedBranchPolicy,
          BaseReferences<_$AppDatabase, $CachedBranchPoliciesTable,
              CachedBranchPolicy>
        ),
        CachedBranchPolicy,
        PrefetchHooks Function()>;
typedef $$CachedScheduleVersionsTableCreateCompanionBuilder
    = CachedScheduleVersionsCompanion Function({
  required String id,
  required String scheduleId,
  required String scheduleName,
  required int version,
  required int lateGraceMinutes,
  required int earlyLeaveGraceMinutes,
  required String effectiveFrom,
  Value<String?> effectiveUntil,
  required String daysJson,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$CachedScheduleVersionsTableUpdateCompanionBuilder
    = CachedScheduleVersionsCompanion Function({
  Value<String> id,
  Value<String> scheduleId,
  Value<String> scheduleName,
  Value<int> version,
  Value<int> lateGraceMinutes,
  Value<int> earlyLeaveGraceMinutes,
  Value<String> effectiveFrom,
  Value<String?> effectiveUntil,
  Value<String> daysJson,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$CachedScheduleVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedScheduleVersionsTable> {
  $$CachedScheduleVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduleName => $composableBuilder(
      column: $table.scheduleName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lateGraceMinutes => $composableBuilder(
      column: $table.lateGraceMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earlyLeaveGraceMinutes => $composableBuilder(
      column: $table.earlyLeaveGraceMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get daysJson => $composableBuilder(
      column: $table.daysJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedScheduleVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedScheduleVersionsTable> {
  $$CachedScheduleVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduleName => $composableBuilder(
      column: $table.scheduleName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lateGraceMinutes => $composableBuilder(
      column: $table.lateGraceMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earlyLeaveGraceMinutes => $composableBuilder(
      column: $table.earlyLeaveGraceMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get daysJson => $composableBuilder(
      column: $table.daysJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedScheduleVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedScheduleVersionsTable> {
  $$CachedScheduleVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scheduleId => $composableBuilder(
      column: $table.scheduleId, builder: (column) => column);

  GeneratedColumn<String> get scheduleName => $composableBuilder(
      column: $table.scheduleName, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get lateGraceMinutes => $composableBuilder(
      column: $table.lateGraceMinutes, builder: (column) => column);

  GeneratedColumn<int> get earlyLeaveGraceMinutes => $composableBuilder(
      column: $table.earlyLeaveGraceMinutes, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
      column: $table.effectiveFrom, builder: (column) => column);

  GeneratedColumn<String> get effectiveUntil => $composableBuilder(
      column: $table.effectiveUntil, builder: (column) => column);

  GeneratedColumn<String> get daysJson =>
      $composableBuilder(column: $table.daysJson, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedScheduleVersionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedScheduleVersionsTable,
    CachedScheduleVersion,
    $$CachedScheduleVersionsTableFilterComposer,
    $$CachedScheduleVersionsTableOrderingComposer,
    $$CachedScheduleVersionsTableAnnotationComposer,
    $$CachedScheduleVersionsTableCreateCompanionBuilder,
    $$CachedScheduleVersionsTableUpdateCompanionBuilder,
    (
      CachedScheduleVersion,
      BaseReferences<_$AppDatabase, $CachedScheduleVersionsTable,
          CachedScheduleVersion>
    ),
    CachedScheduleVersion,
    PrefetchHooks Function()> {
  $$CachedScheduleVersionsTableTableManager(
      _$AppDatabase db, $CachedScheduleVersionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedScheduleVersionsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedScheduleVersionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedScheduleVersionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> scheduleId = const Value.absent(),
            Value<String> scheduleName = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> lateGraceMinutes = const Value.absent(),
            Value<int> earlyLeaveGraceMinutes = const Value.absent(),
            Value<String> effectiveFrom = const Value.absent(),
            Value<String?> effectiveUntil = const Value.absent(),
            Value<String> daysJson = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedScheduleVersionsCompanion(
            id: id,
            scheduleId: scheduleId,
            scheduleName: scheduleName,
            version: version,
            lateGraceMinutes: lateGraceMinutes,
            earlyLeaveGraceMinutes: earlyLeaveGraceMinutes,
            effectiveFrom: effectiveFrom,
            effectiveUntil: effectiveUntil,
            daysJson: daysJson,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String scheduleId,
            required String scheduleName,
            required int version,
            required int lateGraceMinutes,
            required int earlyLeaveGraceMinutes,
            required String effectiveFrom,
            Value<String?> effectiveUntil = const Value.absent(),
            required String daysJson,
            required DateTime cachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedScheduleVersionsCompanion.insert(
            id: id,
            scheduleId: scheduleId,
            scheduleName: scheduleName,
            version: version,
            lateGraceMinutes: lateGraceMinutes,
            earlyLeaveGraceMinutes: earlyLeaveGraceMinutes,
            effectiveFrom: effectiveFrom,
            effectiveUntil: effectiveUntil,
            daysJson: daysJson,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedScheduleVersionsTable,
                        CachedScheduleVersion>(table),
                    BaseReferences<_$AppDatabase, $CachedScheduleVersionsTable,
                        CachedScheduleVersion>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedScheduleVersionsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $CachedScheduleVersionsTable,
        CachedScheduleVersion,
        $$CachedScheduleVersionsTableFilterComposer,
        $$CachedScheduleVersionsTableOrderingComposer,
        $$CachedScheduleVersionsTableAnnotationComposer,
        $$CachedScheduleVersionsTableCreateCompanionBuilder,
        $$CachedScheduleVersionsTableUpdateCompanionBuilder,
        (
          CachedScheduleVersion,
          BaseReferences<_$AppDatabase, $CachedScheduleVersionsTable,
              CachedScheduleVersion>
        ),
        CachedScheduleVersion,
        PrefetchHooks Function()>;
typedef $$AttendanceEventTableTableCreateCompanionBuilder
    = AttendanceEventTableCompanion Function({
  required String clientEventId,
  required String deviceId,
  required int deviceSequence,
  Value<String> organizationId,
  required String employeeId,
  required String eventType,
  required DateTime occurredAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracyM,
  Value<DateTime?> locationTimestamp,
  Value<String?> locationPlatform,
  Value<String?> mockLocationStatus,
  Value<String?> geofenceOutcome,
  Value<String?> verificationStatus,
  Value<bool> requiresEvidence,
  required String policyVersionId,
  Value<String?> contextTokenJti,
  Value<String> localStatus,
  Value<String?> serverEventId,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastSyncError,
  Value<String?> lastError,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$AttendanceEventTableTableUpdateCompanionBuilder
    = AttendanceEventTableCompanion Function({
  Value<String> clientEventId,
  Value<String> deviceId,
  Value<int> deviceSequence,
  Value<String> organizationId,
  Value<String> employeeId,
  Value<String> eventType,
  Value<DateTime> occurredAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracyM,
  Value<DateTime?> locationTimestamp,
  Value<String?> locationPlatform,
  Value<String?> mockLocationStatus,
  Value<String?> geofenceOutcome,
  Value<String?> verificationStatus,
  Value<bool> requiresEvidence,
  Value<String> policyVersionId,
  Value<String?> contextTokenJti,
  Value<String> localStatus,
  Value<String?> serverEventId,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<DateTime?> lastAttemptAt,
  Value<String?> lastSyncError,
  Value<String?> lastError,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$AttendanceEventTableTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceEventTableTable> {
  $$AttendanceEventTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deviceSequence => $composableBuilder(
      column: $table.deviceSequence,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get locationTimestamp => $composableBuilder(
      column: $table.locationTimestamp,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get locationPlatform => $composableBuilder(
      column: $table.locationPlatform,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mockLocationStatus => $composableBuilder(
      column: $table.mockLocationStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get geofenceOutcome => $composableBuilder(
      column: $table.geofenceOutcome,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get requiresEvidence => $composableBuilder(
      column: $table.requiresEvidence,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contextTokenJti => $composableBuilder(
      column: $table.contextTokenJti,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localStatus => $composableBuilder(
      column: $table.localStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverEventId => $composableBuilder(
      column: $table.serverEventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncError => $composableBuilder(
      column: $table.lastSyncError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AttendanceEventTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceEventTableTable> {
  $$AttendanceEventTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(
      column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deviceSequence => $composableBuilder(
      column: $table.deviceSequence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventType => $composableBuilder(
      column: $table.eventType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracyM => $composableBuilder(
      column: $table.accuracyM, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get locationTimestamp => $composableBuilder(
      column: $table.locationTimestamp,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get locationPlatform => $composableBuilder(
      column: $table.locationPlatform,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mockLocationStatus => $composableBuilder(
      column: $table.mockLocationStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get geofenceOutcome => $composableBuilder(
      column: $table.geofenceOutcome,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get requiresEvidence => $composableBuilder(
      column: $table.requiresEvidence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contextTokenJti => $composableBuilder(
      column: $table.contextTokenJti,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localStatus => $composableBuilder(
      column: $table.localStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverEventId => $composableBuilder(
      column: $table.serverEventId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncError => $composableBuilder(
      column: $table.lastSyncError,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AttendanceEventTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceEventTableTable> {
  $$AttendanceEventTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get deviceSequence => $composableBuilder(
      column: $table.deviceSequence, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
      column: $table.organizationId, builder: (column) => column);

  GeneratedColumn<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<DateTime> get locationTimestamp => $composableBuilder(
      column: $table.locationTimestamp, builder: (column) => column);

  GeneratedColumn<String> get locationPlatform => $composableBuilder(
      column: $table.locationPlatform, builder: (column) => column);

  GeneratedColumn<String> get mockLocationStatus => $composableBuilder(
      column: $table.mockLocationStatus, builder: (column) => column);

  GeneratedColumn<String> get geofenceOutcome => $composableBuilder(
      column: $table.geofenceOutcome, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
      column: $table.verificationStatus, builder: (column) => column);

  GeneratedColumn<bool> get requiresEvidence => $composableBuilder(
      column: $table.requiresEvidence, builder: (column) => column);

  GeneratedColumn<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId, builder: (column) => column);

  GeneratedColumn<String> get contextTokenJti => $composableBuilder(
      column: $table.contextTokenJti, builder: (column) => column);

  GeneratedColumn<String> get localStatus => $composableBuilder(
      column: $table.localStatus, builder: (column) => column);

  GeneratedColumn<String> get serverEventId => $composableBuilder(
      column: $table.serverEventId, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get lastSyncError => $composableBuilder(
      column: $table.lastSyncError, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttendanceEventTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceEventTableTable,
    AttendanceEventTableData,
    $$AttendanceEventTableTableFilterComposer,
    $$AttendanceEventTableTableOrderingComposer,
    $$AttendanceEventTableTableAnnotationComposer,
    $$AttendanceEventTableTableCreateCompanionBuilder,
    $$AttendanceEventTableTableUpdateCompanionBuilder,
    (
      AttendanceEventTableData,
      BaseReferences<_$AppDatabase, $AttendanceEventTableTable,
          AttendanceEventTableData>
    ),
    AttendanceEventTableData,
    PrefetchHooks Function()> {
  $$AttendanceEventTableTableTableManager(
      _$AppDatabase db, $AttendanceEventTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceEventTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceEventTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceEventTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientEventId = const Value.absent(),
            Value<String> deviceId = const Value.absent(),
            Value<int> deviceSequence = const Value.absent(),
            Value<String> organizationId = const Value.absent(),
            Value<String> employeeId = const Value.absent(),
            Value<String> eventType = const Value.absent(),
            Value<DateTime> occurredAt = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<DateTime?> locationTimestamp = const Value.absent(),
            Value<String?> locationPlatform = const Value.absent(),
            Value<String?> mockLocationStatus = const Value.absent(),
            Value<String?> geofenceOutcome = const Value.absent(),
            Value<String?> verificationStatus = const Value.absent(),
            Value<bool> requiresEvidence = const Value.absent(),
            Value<String> policyVersionId = const Value.absent(),
            Value<String?> contextTokenJti = const Value.absent(),
            Value<String> localStatus = const Value.absent(),
            Value<String?> serverEventId = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> lastSyncError = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceEventTableCompanion(
            clientEventId: clientEventId,
            deviceId: deviceId,
            deviceSequence: deviceSequence,
            organizationId: organizationId,
            employeeId: employeeId,
            eventType: eventType,
            occurredAt: occurredAt,
            latitude: latitude,
            longitude: longitude,
            accuracyM: accuracyM,
            locationTimestamp: locationTimestamp,
            locationPlatform: locationPlatform,
            mockLocationStatus: mockLocationStatus,
            geofenceOutcome: geofenceOutcome,
            verificationStatus: verificationStatus,
            requiresEvidence: requiresEvidence,
            policyVersionId: policyVersionId,
            contextTokenJti: contextTokenJti,
            localStatus: localStatus,
            serverEventId: serverEventId,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastAttemptAt: lastAttemptAt,
            lastSyncError: lastSyncError,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientEventId,
            required String deviceId,
            required int deviceSequence,
            Value<String> organizationId = const Value.absent(),
            required String employeeId,
            required String eventType,
            required DateTime occurredAt,
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> accuracyM = const Value.absent(),
            Value<DateTime?> locationTimestamp = const Value.absent(),
            Value<String?> locationPlatform = const Value.absent(),
            Value<String?> mockLocationStatus = const Value.absent(),
            Value<String?> geofenceOutcome = const Value.absent(),
            Value<String?> verificationStatus = const Value.absent(),
            Value<bool> requiresEvidence = const Value.absent(),
            required String policyVersionId,
            Value<String?> contextTokenJti = const Value.absent(),
            Value<String> localStatus = const Value.absent(),
            Value<String?> serverEventId = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<DateTime?> lastAttemptAt = const Value.absent(),
            Value<String?> lastSyncError = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceEventTableCompanion.insert(
            clientEventId: clientEventId,
            deviceId: deviceId,
            deviceSequence: deviceSequence,
            organizationId: organizationId,
            employeeId: employeeId,
            eventType: eventType,
            occurredAt: occurredAt,
            latitude: latitude,
            longitude: longitude,
            accuracyM: accuracyM,
            locationTimestamp: locationTimestamp,
            locationPlatform: locationPlatform,
            mockLocationStatus: mockLocationStatus,
            geofenceOutcome: geofenceOutcome,
            verificationStatus: verificationStatus,
            requiresEvidence: requiresEvidence,
            policyVersionId: policyVersionId,
            contextTokenJti: contextTokenJti,
            localStatus: localStatus,
            serverEventId: serverEventId,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastAttemptAt: lastAttemptAt,
            lastSyncError: lastSyncError,
            lastError: lastError,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AttendanceEventTableTable,
                        AttendanceEventTableData>(table),
                    BaseReferences<_$AppDatabase, $AttendanceEventTableTable,
                        AttendanceEventTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttendanceEventTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $AttendanceEventTableTable,
        AttendanceEventTableData,
        $$AttendanceEventTableTableFilterComposer,
        $$AttendanceEventTableTableOrderingComposer,
        $$AttendanceEventTableTableAnnotationComposer,
        $$AttendanceEventTableTableCreateCompanionBuilder,
        $$AttendanceEventTableTableUpdateCompanionBuilder,
        (
          AttendanceEventTableData,
          BaseReferences<_$AppDatabase, $AttendanceEventTableTable,
              AttendanceEventTableData>
        ),
        AttendanceEventTableData,
        PrefetchHooks Function()>;
typedef $$CachedAttendanceContextsTableCreateCompanionBuilder
    = CachedAttendanceContextsCompanion Function({
  required String jti,
  Value<String> organizationId,
  required String employeeId,
  required String branchId,
  required String policyVersionId,
  required String scheduleVersionId,
  required DateTime expiresAt,
  Value<int> serverTimeOffsetMs,
  required DateTime cachedAt,
  Value<int> rowid,
});
typedef $$CachedAttendanceContextsTableUpdateCompanionBuilder
    = CachedAttendanceContextsCompanion Function({
  Value<String> jti,
  Value<String> organizationId,
  Value<String> employeeId,
  Value<String> branchId,
  Value<String> policyVersionId,
  Value<String> scheduleVersionId,
  Value<DateTime> expiresAt,
  Value<int> serverTimeOffsetMs,
  Value<DateTime> cachedAt,
  Value<int> rowid,
});

class $$CachedAttendanceContextsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAttendanceContextsTable> {
  $$CachedAttendanceContextsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get jti => $composableBuilder(
      column: $table.jti, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduleVersionId => $composableBuilder(
      column: $table.scheduleVersionId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get serverTimeOffsetMs => $composableBuilder(
      column: $table.serverTimeOffsetMs,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnFilters(column));
}

class $$CachedAttendanceContextsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAttendanceContextsTable> {
  $$CachedAttendanceContextsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get jti => $composableBuilder(
      column: $table.jti, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get branchId => $composableBuilder(
      column: $table.branchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduleVersionId => $composableBuilder(
      column: $table.scheduleVersionId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
      column: $table.expiresAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get serverTimeOffsetMs => $composableBuilder(
      column: $table.serverTimeOffsetMs,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
      column: $table.cachedAt, builder: (column) => ColumnOrderings(column));
}

class $$CachedAttendanceContextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAttendanceContextsTable> {
  $$CachedAttendanceContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get jti =>
      $composableBuilder(column: $table.jti, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
      column: $table.organizationId, builder: (column) => column);

  GeneratedColumn<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => column);

  GeneratedColumn<String> get branchId =>
      $composableBuilder(column: $table.branchId, builder: (column) => column);

  GeneratedColumn<String> get policyVersionId => $composableBuilder(
      column: $table.policyVersionId, builder: (column) => column);

  GeneratedColumn<String> get scheduleVersionId => $composableBuilder(
      column: $table.scheduleVersionId, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get serverTimeOffsetMs => $composableBuilder(
      column: $table.serverTimeOffsetMs, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedAttendanceContextsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CachedAttendanceContextsTable,
    CachedAttendanceContext,
    $$CachedAttendanceContextsTableFilterComposer,
    $$CachedAttendanceContextsTableOrderingComposer,
    $$CachedAttendanceContextsTableAnnotationComposer,
    $$CachedAttendanceContextsTableCreateCompanionBuilder,
    $$CachedAttendanceContextsTableUpdateCompanionBuilder,
    (
      CachedAttendanceContext,
      BaseReferences<_$AppDatabase, $CachedAttendanceContextsTable,
          CachedAttendanceContext>
    ),
    CachedAttendanceContext,
    PrefetchHooks Function()> {
  $$CachedAttendanceContextsTableTableManager(
      _$AppDatabase db, $CachedAttendanceContextsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAttendanceContextsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAttendanceContextsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedAttendanceContextsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> jti = const Value.absent(),
            Value<String> organizationId = const Value.absent(),
            Value<String> employeeId = const Value.absent(),
            Value<String> branchId = const Value.absent(),
            Value<String> policyVersionId = const Value.absent(),
            Value<String> scheduleVersionId = const Value.absent(),
            Value<DateTime> expiresAt = const Value.absent(),
            Value<int> serverTimeOffsetMs = const Value.absent(),
            Value<DateTime> cachedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedAttendanceContextsCompanion(
            jti: jti,
            organizationId: organizationId,
            employeeId: employeeId,
            branchId: branchId,
            policyVersionId: policyVersionId,
            scheduleVersionId: scheduleVersionId,
            expiresAt: expiresAt,
            serverTimeOffsetMs: serverTimeOffsetMs,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String jti,
            Value<String> organizationId = const Value.absent(),
            required String employeeId,
            required String branchId,
            required String policyVersionId,
            required String scheduleVersionId,
            required DateTime expiresAt,
            Value<int> serverTimeOffsetMs = const Value.absent(),
            required DateTime cachedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedAttendanceContextsCompanion.insert(
            jti: jti,
            organizationId: organizationId,
            employeeId: employeeId,
            branchId: branchId,
            policyVersionId: policyVersionId,
            scheduleVersionId: scheduleVersionId,
            expiresAt: expiresAt,
            serverTimeOffsetMs: serverTimeOffsetMs,
            cachedAt: cachedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedAttendanceContextsTable,
                        CachedAttendanceContext>(table),
                    BaseReferences<
                        _$AppDatabase,
                        $CachedAttendanceContextsTable,
                        CachedAttendanceContext>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedAttendanceContextsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $CachedAttendanceContextsTable,
        CachedAttendanceContext,
        $$CachedAttendanceContextsTableFilterComposer,
        $$CachedAttendanceContextsTableOrderingComposer,
        $$CachedAttendanceContextsTableAnnotationComposer,
        $$CachedAttendanceContextsTableCreateCompanionBuilder,
        $$CachedAttendanceContextsTableUpdateCompanionBuilder,
        (
          CachedAttendanceContext,
          BaseReferences<_$AppDatabase, $CachedAttendanceContextsTable,
              CachedAttendanceContext>
        ),
        CachedAttendanceContext,
        PrefetchHooks Function()>;
typedef $$DeviceMetadataTableTableCreateCompanionBuilder
    = DeviceMetadataTableCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$DeviceMetadataTableTableUpdateCompanionBuilder
    = DeviceMetadataTableCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$DeviceMetadataTableTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceMetadataTableTable> {
  $$DeviceMetadataTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$DeviceMetadataTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceMetadataTableTable> {
  $$DeviceMetadataTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$DeviceMetadataTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceMetadataTableTable> {
  $$DeviceMetadataTableTableAnnotationComposer({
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

class $$DeviceMetadataTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DeviceMetadataTableTable,
    DeviceMetadataTableData,
    $$DeviceMetadataTableTableFilterComposer,
    $$DeviceMetadataTableTableOrderingComposer,
    $$DeviceMetadataTableTableAnnotationComposer,
    $$DeviceMetadataTableTableCreateCompanionBuilder,
    $$DeviceMetadataTableTableUpdateCompanionBuilder,
    (
      DeviceMetadataTableData,
      BaseReferences<_$AppDatabase, $DeviceMetadataTableTable,
          DeviceMetadataTableData>
    ),
    DeviceMetadataTableData,
    PrefetchHooks Function()> {
  $$DeviceMetadataTableTableTableManager(
      _$AppDatabase db, $DeviceMetadataTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceMetadataTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceMetadataTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceMetadataTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceMetadataTableCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              DeviceMetadataTableCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DeviceMetadataTableTable,
                        DeviceMetadataTableData>(table),
                    BaseReferences<_$AppDatabase, $DeviceMetadataTableTable,
                        DeviceMetadataTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DeviceMetadataTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DeviceMetadataTableTable,
    DeviceMetadataTableData,
    $$DeviceMetadataTableTableFilterComposer,
    $$DeviceMetadataTableTableOrderingComposer,
    $$DeviceMetadataTableTableAnnotationComposer,
    $$DeviceMetadataTableTableCreateCompanionBuilder,
    $$DeviceMetadataTableTableUpdateCompanionBuilder,
    (
      DeviceMetadataTableData,
      BaseReferences<_$AppDatabase, $DeviceMetadataTableTable,
          DeviceMetadataTableData>
    ),
    DeviceMetadataTableData,
    PrefetchHooks Function()>;
typedef $$AttendanceEvidenceTableTableCreateCompanionBuilder
    = AttendanceEvidenceTableCompanion Function({
  required String clientEventId,
  Value<String> organizationId,
  required String employeeId,
  required String localFilePath,
  Value<String> mimeType,
  required int byteLength,
  required String sha256Hex,
  Value<String> uploadStatus,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<String?> lastError,
  required DateTime capturedAt,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$AttendanceEvidenceTableTableUpdateCompanionBuilder
    = AttendanceEvidenceTableCompanion Function({
  Value<String> clientEventId,
  Value<String> organizationId,
  Value<String> employeeId,
  Value<String> localFilePath,
  Value<String> mimeType,
  Value<int> byteLength,
  Value<String> sha256Hex,
  Value<String> uploadStatus,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAt,
  Value<String?> lastError,
  Value<DateTime> capturedAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$AttendanceEvidenceTableTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceEvidenceTableTable> {
  $$AttendanceEvidenceTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localFilePath => $composableBuilder(
      column: $table.localFilePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteLength => $composableBuilder(
      column: $table.byteLength, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256Hex => $composableBuilder(
      column: $table.sha256Hex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AttendanceEvidenceTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceEvidenceTableTable> {
  $$AttendanceEvidenceTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get organizationId => $composableBuilder(
      column: $table.organizationId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localFilePath => $composableBuilder(
      column: $table.localFilePath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteLength => $composableBuilder(
      column: $table.byteLength, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256Hex => $composableBuilder(
      column: $table.sha256Hex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AttendanceEvidenceTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceEvidenceTableTable> {
  $$AttendanceEvidenceTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientEventId => $composableBuilder(
      column: $table.clientEventId, builder: (column) => column);

  GeneratedColumn<String> get organizationId => $composableBuilder(
      column: $table.organizationId, builder: (column) => column);

  GeneratedColumn<String> get employeeId => $composableBuilder(
      column: $table.employeeId, builder: (column) => column);

  GeneratedColumn<String> get localFilePath => $composableBuilder(
      column: $table.localFilePath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteLength => $composableBuilder(
      column: $table.byteLength, builder: (column) => column);

  GeneratedColumn<String> get sha256Hex =>
      $composableBuilder(column: $table.sha256Hex, builder: (column) => column);

  GeneratedColumn<String> get uploadStatus => $composableBuilder(
      column: $table.uploadStatus, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt => $composableBuilder(
      column: $table.capturedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttendanceEvidenceTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceEvidenceTableTable,
    AttendanceEvidenceTableData,
    $$AttendanceEvidenceTableTableFilterComposer,
    $$AttendanceEvidenceTableTableOrderingComposer,
    $$AttendanceEvidenceTableTableAnnotationComposer,
    $$AttendanceEvidenceTableTableCreateCompanionBuilder,
    $$AttendanceEvidenceTableTableUpdateCompanionBuilder,
    (
      AttendanceEvidenceTableData,
      BaseReferences<_$AppDatabase, $AttendanceEvidenceTableTable,
          AttendanceEvidenceTableData>
    ),
    AttendanceEvidenceTableData,
    PrefetchHooks Function()> {
  $$AttendanceEvidenceTableTableTableManager(
      _$AppDatabase db, $AttendanceEvidenceTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceEvidenceTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceEvidenceTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceEvidenceTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientEventId = const Value.absent(),
            Value<String> organizationId = const Value.absent(),
            Value<String> employeeId = const Value.absent(),
            Value<String> localFilePath = const Value.absent(),
            Value<String> mimeType = const Value.absent(),
            Value<int> byteLength = const Value.absent(),
            Value<String> sha256Hex = const Value.absent(),
            Value<String> uploadStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> capturedAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceEvidenceTableCompanion(
            clientEventId: clientEventId,
            organizationId: organizationId,
            employeeId: employeeId,
            localFilePath: localFilePath,
            mimeType: mimeType,
            byteLength: byteLength,
            sha256Hex: sha256Hex,
            uploadStatus: uploadStatus,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
            capturedAt: capturedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientEventId,
            Value<String> organizationId = const Value.absent(),
            required String employeeId,
            required String localFilePath,
            Value<String> mimeType = const Value.absent(),
            required int byteLength,
            required String sha256Hex,
            Value<String> uploadStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<DateTime?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime capturedAt,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceEvidenceTableCompanion.insert(
            clientEventId: clientEventId,
            organizationId: organizationId,
            employeeId: employeeId,
            localFilePath: localFilePath,
            mimeType: mimeType,
            byteLength: byteLength,
            sha256Hex: sha256Hex,
            uploadStatus: uploadStatus,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
            capturedAt: capturedAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AttendanceEvidenceTableTable,
                        AttendanceEvidenceTableData>(table),
                    BaseReferences<_$AppDatabase, $AttendanceEvidenceTableTable,
                        AttendanceEvidenceTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttendanceEvidenceTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $AttendanceEvidenceTableTable,
        AttendanceEvidenceTableData,
        $$AttendanceEvidenceTableTableFilterComposer,
        $$AttendanceEvidenceTableTableOrderingComposer,
        $$AttendanceEvidenceTableTableAnnotationComposer,
        $$AttendanceEvidenceTableTableCreateCompanionBuilder,
        $$AttendanceEvidenceTableTableUpdateCompanionBuilder,
        (
          AttendanceEvidenceTableData,
          BaseReferences<_$AppDatabase, $AttendanceEvidenceTableTable,
              AttendanceEvidenceTableData>
        ),
        AttendanceEvidenceTableData,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedEmployeesTableTableManager get cachedEmployees =>
      $$CachedEmployeesTableTableManager(_db, _db.cachedEmployees);
  $$CachedBranchPoliciesTableTableManager get cachedBranchPolicies =>
      $$CachedBranchPoliciesTableTableManager(_db, _db.cachedBranchPolicies);
  $$CachedScheduleVersionsTableTableManager get cachedScheduleVersions =>
      $$CachedScheduleVersionsTableTableManager(
          _db, _db.cachedScheduleVersions);
  $$AttendanceEventTableTableTableManager get attendanceEventTable =>
      $$AttendanceEventTableTableTableManager(_db, _db.attendanceEventTable);
  $$CachedAttendanceContextsTableTableManager get cachedAttendanceContexts =>
      $$CachedAttendanceContextsTableTableManager(
          _db, _db.cachedAttendanceContexts);
  $$DeviceMetadataTableTableTableManager get deviceMetadataTable =>
      $$DeviceMetadataTableTableTableManager(_db, _db.deviceMetadataTable);
  $$AttendanceEvidenceTableTableTableManager get attendanceEvidenceTable =>
      $$AttendanceEvidenceTableTableTableManager(
          _db, _db.attendanceEvidenceTable);
}
