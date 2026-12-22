// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MeetingsTableTable extends MeetingsTable
    with TableInfo<$MeetingsTableTable, MeetingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _meetingKeyMeta =
      const VerificationMeta('meetingKey');
  @override
  late final GeneratedColumn<int> meetingKey = GeneratedColumn<int>(
      'meeting_key', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _meetingNameMeta =
      const VerificationMeta('meetingName');
  @override
  late final GeneratedColumn<String> meetingName = GeneratedColumn<String>(
      'meeting_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _officialNameMeta =
      const VerificationMeta('officialName');
  @override
  late final GeneratedColumn<String> officialName = GeneratedColumn<String>(
      'official_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _circuitShortNameMeta =
      const VerificationMeta('circuitShortName');
  @override
  late final GeneratedColumn<String> circuitShortName = GeneratedColumn<String>(
      'circuit_short_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _locationMeta =
      const VerificationMeta('location');
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
      'location', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryNameMeta =
      const VerificationMeta('countryName');
  @override
  late final GeneratedColumn<String> countryName = GeneratedColumn<String>(
      'country_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _dateStartUtcMeta =
      const VerificationMeta('dateStartUtc');
  @override
  late final GeneratedColumn<DateTime> dateStartUtc = GeneratedColumn<DateTime>(
      'date_start_utc', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _dateEndUtcMeta =
      const VerificationMeta('dateEndUtc');
  @override
  late final GeneratedColumn<DateTime> dateEndUtc = GeneratedColumn<DateTime>(
      'date_end_utc', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isCancelledMeta =
      const VerificationMeta('isCancelled');
  @override
  late final GeneratedColumn<bool> isCancelled = GeneratedColumn<bool>(
      'is_cancelled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_cancelled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isSeedDataMeta =
      const VerificationMeta('isSeedData');
  @override
  late final GeneratedColumn<bool> isSeedData = GeneratedColumn<bool>(
      'is_seed_data', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_seed_data" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        meetingKey,
        year,
        meetingName,
        officialName,
        circuitShortName,
        location,
        countryName,
        countryCode,
        dateStartUtc,
        dateEndUtc,
        isCancelled,
        isSeedData,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meetings';
  @override
  VerificationContext validateIntegrity(Insertable<MeetingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meeting_key')) {
      context.handle(
          _meetingKeyMeta,
          meetingKey.isAcceptableOrUnknown(
              data['meeting_key']!, _meetingKeyMeta));
    }
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('meeting_name')) {
      context.handle(
          _meetingNameMeta,
          meetingName.isAcceptableOrUnknown(
              data['meeting_name']!, _meetingNameMeta));
    } else if (isInserting) {
      context.missing(_meetingNameMeta);
    }
    if (data.containsKey('official_name')) {
      context.handle(
          _officialNameMeta,
          officialName.isAcceptableOrUnknown(
              data['official_name']!, _officialNameMeta));
    }
    if (data.containsKey('circuit_short_name')) {
      context.handle(
          _circuitShortNameMeta,
          circuitShortName.isAcceptableOrUnknown(
              data['circuit_short_name']!, _circuitShortNameMeta));
    }
    if (data.containsKey('location')) {
      context.handle(_locationMeta,
          location.isAcceptableOrUnknown(data['location']!, _locationMeta));
    }
    if (data.containsKey('country_name')) {
      context.handle(
          _countryNameMeta,
          countryName.isAcceptableOrUnknown(
              data['country_name']!, _countryNameMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('date_start_utc')) {
      context.handle(
          _dateStartUtcMeta,
          dateStartUtc.isAcceptableOrUnknown(
              data['date_start_utc']!, _dateStartUtcMeta));
    }
    if (data.containsKey('date_end_utc')) {
      context.handle(
          _dateEndUtcMeta,
          dateEndUtc.isAcceptableOrUnknown(
              data['date_end_utc']!, _dateEndUtcMeta));
    }
    if (data.containsKey('is_cancelled')) {
      context.handle(
          _isCancelledMeta,
          isCancelled.isAcceptableOrUnknown(
              data['is_cancelled']!, _isCancelledMeta));
    }
    if (data.containsKey('is_seed_data')) {
      context.handle(
          _isSeedDataMeta,
          isSeedData.isAcceptableOrUnknown(
              data['is_seed_data']!, _isSeedDataMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {meetingKey};
  @override
  MeetingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeetingsTableData(
      meetingKey: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meeting_key'])!,
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year'])!,
      meetingName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meeting_name'])!,
      officialName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}official_name'])!,
      circuitShortName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}circuit_short_name'])!,
      location: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location'])!,
      countryName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_name'])!,
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code'])!,
      dateStartUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_start_utc']),
      dateEndUtc: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_end_utc']),
      isCancelled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_cancelled'])!,
      isSeedData: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_seed_data'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $MeetingsTableTable createAlias(String alias) {
    return $MeetingsTableTable(attachedDatabase, alias);
  }
}

class MeetingsTableData extends DataClass
    implements Insertable<MeetingsTableData> {
  final int meetingKey;
  final int year;
  final String meetingName;
  final String officialName;
  final String circuitShortName;
  final String location;
  final String countryName;
  final String countryCode;
  final DateTime? dateStartUtc;
  final DateTime? dateEndUtc;
  final bool isCancelled;
  final bool isSeedData;
  final DateTime updatedAtUtc;
  const MeetingsTableData(
      {required this.meetingKey,
      required this.year,
      required this.meetingName,
      required this.officialName,
      required this.circuitShortName,
      required this.location,
      required this.countryName,
      required this.countryCode,
      this.dateStartUtc,
      this.dateEndUtc,
      required this.isCancelled,
      required this.isSeedData,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meeting_key'] = Variable<int>(meetingKey);
    map['year'] = Variable<int>(year);
    map['meeting_name'] = Variable<String>(meetingName);
    map['official_name'] = Variable<String>(officialName);
    map['circuit_short_name'] = Variable<String>(circuitShortName);
    map['location'] = Variable<String>(location);
    map['country_name'] = Variable<String>(countryName);
    map['country_code'] = Variable<String>(countryCode);
    if (!nullToAbsent || dateStartUtc != null) {
      map['date_start_utc'] = Variable<DateTime>(dateStartUtc);
    }
    if (!nullToAbsent || dateEndUtc != null) {
      map['date_end_utc'] = Variable<DateTime>(dateEndUtc);
    }
    map['is_cancelled'] = Variable<bool>(isCancelled);
    map['is_seed_data'] = Variable<bool>(isSeedData);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  MeetingsTableCompanion toCompanion(bool nullToAbsent) {
    return MeetingsTableCompanion(
      meetingKey: Value(meetingKey),
      year: Value(year),
      meetingName: Value(meetingName),
      officialName: Value(officialName),
      circuitShortName: Value(circuitShortName),
      location: Value(location),
      countryName: Value(countryName),
      countryCode: Value(countryCode),
      dateStartUtc: dateStartUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dateStartUtc),
      dateEndUtc: dateEndUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dateEndUtc),
      isCancelled: Value(isCancelled),
      isSeedData: Value(isSeedData),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory MeetingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeetingsTableData(
      meetingKey: serializer.fromJson<int>(json['meetingKey']),
      year: serializer.fromJson<int>(json['year']),
      meetingName: serializer.fromJson<String>(json['meetingName']),
      officialName: serializer.fromJson<String>(json['officialName']),
      circuitShortName: serializer.fromJson<String>(json['circuitShortName']),
      location: serializer.fromJson<String>(json['location']),
      countryName: serializer.fromJson<String>(json['countryName']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      dateStartUtc: serializer.fromJson<DateTime?>(json['dateStartUtc']),
      dateEndUtc: serializer.fromJson<DateTime?>(json['dateEndUtc']),
      isCancelled: serializer.fromJson<bool>(json['isCancelled']),
      isSeedData: serializer.fromJson<bool>(json['isSeedData']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'meetingKey': serializer.toJson<int>(meetingKey),
      'year': serializer.toJson<int>(year),
      'meetingName': serializer.toJson<String>(meetingName),
      'officialName': serializer.toJson<String>(officialName),
      'circuitShortName': serializer.toJson<String>(circuitShortName),
      'location': serializer.toJson<String>(location),
      'countryName': serializer.toJson<String>(countryName),
      'countryCode': serializer.toJson<String>(countryCode),
      'dateStartUtc': serializer.toJson<DateTime?>(dateStartUtc),
      'dateEndUtc': serializer.toJson<DateTime?>(dateEndUtc),
      'isCancelled': serializer.toJson<bool>(isCancelled),
      'isSeedData': serializer.toJson<bool>(isSeedData),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  MeetingsTableData copyWith(
          {int? meetingKey,
          int? year,
          String? meetingName,
          String? officialName,
          String? circuitShortName,
          String? location,
          String? countryName,
          String? countryCode,
          Value<DateTime?> dateStartUtc = const Value.absent(),
          Value<DateTime?> dateEndUtc = const Value.absent(),
          bool? isCancelled,
          bool? isSeedData,
          DateTime? updatedAtUtc}) =>
      MeetingsTableData(
        meetingKey: meetingKey ?? this.meetingKey,
        year: year ?? this.year,
        meetingName: meetingName ?? this.meetingName,
        officialName: officialName ?? this.officialName,
        circuitShortName: circuitShortName ?? this.circuitShortName,
        location: location ?? this.location,
        countryName: countryName ?? this.countryName,
        countryCode: countryCode ?? this.countryCode,
        dateStartUtc:
            dateStartUtc.present ? dateStartUtc.value : this.dateStartUtc,
        dateEndUtc: dateEndUtc.present ? dateEndUtc.value : this.dateEndUtc,
        isCancelled: isCancelled ?? this.isCancelled,
        isSeedData: isSeedData ?? this.isSeedData,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  MeetingsTableData copyWithCompanion(MeetingsTableCompanion data) {
    return MeetingsTableData(
      meetingKey:
          data.meetingKey.present ? data.meetingKey.value : this.meetingKey,
      year: data.year.present ? data.year.value : this.year,
      meetingName:
          data.meetingName.present ? data.meetingName.value : this.meetingName,
      officialName: data.officialName.present
          ? data.officialName.value
          : this.officialName,
      circuitShortName: data.circuitShortName.present
          ? data.circuitShortName.value
          : this.circuitShortName,
      location: data.location.present ? data.location.value : this.location,
      countryName:
          data.countryName.present ? data.countryName.value : this.countryName,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      dateStartUtc: data.dateStartUtc.present
          ? data.dateStartUtc.value
          : this.dateStartUtc,
      dateEndUtc:
          data.dateEndUtc.present ? data.dateEndUtc.value : this.dateEndUtc,
      isCancelled:
          data.isCancelled.present ? data.isCancelled.value : this.isCancelled,
      isSeedData:
          data.isSeedData.present ? data.isSeedData.value : this.isSeedData,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeetingsTableData(')
          ..write('meetingKey: $meetingKey, ')
          ..write('year: $year, ')
          ..write('meetingName: $meetingName, ')
          ..write('officialName: $officialName, ')
          ..write('circuitShortName: $circuitShortName, ')
          ..write('location: $location, ')
          ..write('countryName: $countryName, ')
          ..write('countryCode: $countryCode, ')
          ..write('dateStartUtc: $dateStartUtc, ')
          ..write('dateEndUtc: $dateEndUtc, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('isSeedData: $isSeedData, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      meetingKey,
      year,
      meetingName,
      officialName,
      circuitShortName,
      location,
      countryName,
      countryCode,
      dateStartUtc,
      dateEndUtc,
      isCancelled,
      isSeedData,
      updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeetingsTableData &&
          other.meetingKey == this.meetingKey &&
          other.year == this.year &&
          other.meetingName == this.meetingName &&
          other.officialName == this.officialName &&
          other.circuitShortName == this.circuitShortName &&
          other.location == this.location &&
          other.countryName == this.countryName &&
          other.countryCode == this.countryCode &&
          other.dateStartUtc == this.dateStartUtc &&
          other.dateEndUtc == this.dateEndUtc &&
          other.isCancelled == this.isCancelled &&
          other.isSeedData == this.isSeedData &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class MeetingsTableCompanion extends UpdateCompanion<MeetingsTableData> {
  final Value<int> meetingKey;
  final Value<int> year;
  final Value<String> meetingName;
  final Value<String> officialName;
  final Value<String> circuitShortName;
  final Value<String> location;
  final Value<String> countryName;
  final Value<String> countryCode;
  final Value<DateTime?> dateStartUtc;
  final Value<DateTime?> dateEndUtc;
  final Value<bool> isCancelled;
  final Value<bool> isSeedData;
  final Value<DateTime> updatedAtUtc;
  const MeetingsTableCompanion({
    this.meetingKey = const Value.absent(),
    this.year = const Value.absent(),
    this.meetingName = const Value.absent(),
    this.officialName = const Value.absent(),
    this.circuitShortName = const Value.absent(),
    this.location = const Value.absent(),
    this.countryName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.dateStartUtc = const Value.absent(),
    this.dateEndUtc = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.isSeedData = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  MeetingsTableCompanion.insert({
    this.meetingKey = const Value.absent(),
    required int year,
    required String meetingName,
    this.officialName = const Value.absent(),
    this.circuitShortName = const Value.absent(),
    this.location = const Value.absent(),
    this.countryName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.dateStartUtc = const Value.absent(),
    this.dateEndUtc = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.isSeedData = const Value.absent(),
    required DateTime updatedAtUtc,
  })  : year = Value(year),
        meetingName = Value(meetingName),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<MeetingsTableData> custom({
    Expression<int>? meetingKey,
    Expression<int>? year,
    Expression<String>? meetingName,
    Expression<String>? officialName,
    Expression<String>? circuitShortName,
    Expression<String>? location,
    Expression<String>? countryName,
    Expression<String>? countryCode,
    Expression<DateTime>? dateStartUtc,
    Expression<DateTime>? dateEndUtc,
    Expression<bool>? isCancelled,
    Expression<bool>? isSeedData,
    Expression<DateTime>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (meetingKey != null) 'meeting_key': meetingKey,
      if (year != null) 'year': year,
      if (meetingName != null) 'meeting_name': meetingName,
      if (officialName != null) 'official_name': officialName,
      if (circuitShortName != null) 'circuit_short_name': circuitShortName,
      if (location != null) 'location': location,
      if (countryName != null) 'country_name': countryName,
      if (countryCode != null) 'country_code': countryCode,
      if (dateStartUtc != null) 'date_start_utc': dateStartUtc,
      if (dateEndUtc != null) 'date_end_utc': dateEndUtc,
      if (isCancelled != null) 'is_cancelled': isCancelled,
      if (isSeedData != null) 'is_seed_data': isSeedData,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  MeetingsTableCompanion copyWith(
      {Value<int>? meetingKey,
      Value<int>? year,
      Value<String>? meetingName,
      Value<String>? officialName,
      Value<String>? circuitShortName,
      Value<String>? location,
      Value<String>? countryName,
      Value<String>? countryCode,
      Value<DateTime?>? dateStartUtc,
      Value<DateTime?>? dateEndUtc,
      Value<bool>? isCancelled,
      Value<bool>? isSeedData,
      Value<DateTime>? updatedAtUtc}) {
    return MeetingsTableCompanion(
      meetingKey: meetingKey ?? this.meetingKey,
      year: year ?? this.year,
      meetingName: meetingName ?? this.meetingName,
      officialName: officialName ?? this.officialName,
      circuitShortName: circuitShortName ?? this.circuitShortName,
      location: location ?? this.location,
      countryName: countryName ?? this.countryName,
      countryCode: countryCode ?? this.countryCode,
      dateStartUtc: dateStartUtc ?? this.dateStartUtc,
      dateEndUtc: dateEndUtc ?? this.dateEndUtc,
      isCancelled: isCancelled ?? this.isCancelled,
      isSeedData: isSeedData ?? this.isSeedData,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (meetingKey.present) {
      map['meeting_key'] = Variable<int>(meetingKey.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (meetingName.present) {
      map['meeting_name'] = Variable<String>(meetingName.value);
    }
    if (officialName.present) {
      map['official_name'] = Variable<String>(officialName.value);
    }
    if (circuitShortName.present) {
      map['circuit_short_name'] = Variable<String>(circuitShortName.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (countryName.present) {
      map['country_name'] = Variable<String>(countryName.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (dateStartUtc.present) {
      map['date_start_utc'] = Variable<DateTime>(dateStartUtc.value);
    }
    if (dateEndUtc.present) {
      map['date_end_utc'] = Variable<DateTime>(dateEndUtc.value);
    }
    if (isCancelled.present) {
      map['is_cancelled'] = Variable<bool>(isCancelled.value);
    }
    if (isSeedData.present) {
      map['is_seed_data'] = Variable<bool>(isSeedData.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingsTableCompanion(')
          ..write('meetingKey: $meetingKey, ')
          ..write('year: $year, ')
          ..write('meetingName: $meetingName, ')
          ..write('officialName: $officialName, ')
          ..write('circuitShortName: $circuitShortName, ')
          ..write('location: $location, ')
          ..write('countryName: $countryName, ')
          ..write('countryCode: $countryCode, ')
          ..write('dateStartUtc: $dateStartUtc, ')
          ..write('dateEndUtc: $dateEndUtc, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('isSeedData: $isSeedData, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $SessionsTableTable extends SessionsTable
    with TableInfo<$SessionsTableTable, SessionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionKeyMeta =
      const VerificationMeta('sessionKey');
  @override
  late final GeneratedColumn<int> sessionKey = GeneratedColumn<int>(
      'session_key', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _meetingKeyMeta =
      const VerificationMeta('meetingKey');
  @override
  late final GeneratedColumn<int> meetingKey = GeneratedColumn<int>(
      'meeting_key', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sessionNameMeta =
      const VerificationMeta('sessionName');
  @override
  late final GeneratedColumn<String> sessionName = GeneratedColumn<String>(
      'session_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sessionTypeMeta =
      const VerificationMeta('sessionType');
  @override
  late final GeneratedColumn<String> sessionType = GeneratedColumn<String>(
      'session_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _locationMeta =
      const VerificationMeta('location');
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
      'location', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryNameMeta =
      const VerificationMeta('countryName');
  @override
  late final GeneratedColumn<String> countryName = GeneratedColumn<String>(
      'country_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _circuitShortNameMeta =
      const VerificationMeta('circuitShortName');
  @override
  late final GeneratedColumn<String> circuitShortName = GeneratedColumn<String>(
      'circuit_short_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _dateStartUtcMeta =
      const VerificationMeta('dateStartUtc');
  @override
  late final GeneratedColumn<DateTime> dateStartUtc = GeneratedColumn<DateTime>(
      'date_start_utc', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _dateEndUtcMeta =
      const VerificationMeta('dateEndUtc');
  @override
  late final GeneratedColumn<DateTime> dateEndUtc = GeneratedColumn<DateTime>(
      'date_end_utc', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isCancelledMeta =
      const VerificationMeta('isCancelled');
  @override
  late final GeneratedColumn<bool> isCancelled = GeneratedColumn<bool>(
      'is_cancelled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_cancelled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isOfficialCompleteMeta =
      const VerificationMeta('isOfficialComplete');
  @override
  late final GeneratedColumn<bool> isOfficialComplete = GeneratedColumn<bool>(
      'is_official_complete', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_official_complete" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isSeedDataMeta =
      const VerificationMeta('isSeedData');
  @override
  late final GeneratedColumn<bool> isSeedData = GeneratedColumn<bool>(
      'is_seed_data', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_seed_data" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        sessionKey,
        meetingKey,
        year,
        sessionName,
        sessionType,
        location,
        countryName,
        countryCode,
        circuitShortName,
        dateStartUtc,
        dateEndUtc,
        isCancelled,
        isOfficialComplete,
        isSeedData,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(Insertable<SessionsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_key')) {
      context.handle(
          _sessionKeyMeta,
          sessionKey.isAcceptableOrUnknown(
              data['session_key']!, _sessionKeyMeta));
    }
    if (data.containsKey('meeting_key')) {
      context.handle(
          _meetingKeyMeta,
          meetingKey.isAcceptableOrUnknown(
              data['meeting_key']!, _meetingKeyMeta));
    } else if (isInserting) {
      context.missing(_meetingKeyMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('session_name')) {
      context.handle(
          _sessionNameMeta,
          sessionName.isAcceptableOrUnknown(
              data['session_name']!, _sessionNameMeta));
    } else if (isInserting) {
      context.missing(_sessionNameMeta);
    }
    if (data.containsKey('session_type')) {
      context.handle(
          _sessionTypeMeta,
          sessionType.isAcceptableOrUnknown(
              data['session_type']!, _sessionTypeMeta));
    }
    if (data.containsKey('location')) {
      context.handle(_locationMeta,
          location.isAcceptableOrUnknown(data['location']!, _locationMeta));
    }
    if (data.containsKey('country_name')) {
      context.handle(
          _countryNameMeta,
          countryName.isAcceptableOrUnknown(
              data['country_name']!, _countryNameMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('circuit_short_name')) {
      context.handle(
          _circuitShortNameMeta,
          circuitShortName.isAcceptableOrUnknown(
              data['circuit_short_name']!, _circuitShortNameMeta));
    }
    if (data.containsKey('date_start_utc')) {
      context.handle(
          _dateStartUtcMeta,
          dateStartUtc.isAcceptableOrUnknown(
              data['date_start_utc']!, _dateStartUtcMeta));
    }
    if (data.containsKey('date_end_utc')) {
      context.handle(
          _dateEndUtcMeta,
          dateEndUtc.isAcceptableOrUnknown(
              data['date_end_utc']!, _dateEndUtcMeta));
    }
    if (data.containsKey('is_cancelled')) {
      context.handle(
          _isCancelledMeta,
          isCancelled.isAcceptableOrUnknown(
              data['is_cancelled']!, _isCancelledMeta));
    }
    if (data.containsKey('is_official_complete')) {
      context.handle(
          _isOfficialCompleteMeta,
          isOfficialComplete.isAcceptableOrUnknown(
              data['is_official_complete']!, _isOfficialCompleteMeta));
    }
    if (data.containsKey('is_seed_data')) {
      context.handle(
          _isSeedDataMeta,
          isSeedData.isAcceptableOrUnknown(
              data['is_seed_data']!, _isSeedDataMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionKey};
  @override
  SessionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionsTableData(
      sessionKey: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_key'])!,
      meetingKey: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meeting_key'])!,
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year'])!,
      sessionName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_name'])!,
      sessionType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}session_type'])!,
      location: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location'])!,
      countryName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_name'])!,
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code'])!,
      circuitShortName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}circuit_short_name'])!,
      dateStartUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}date_start_utc']),
      dateEndUtc: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date_end_utc']),
      isCancelled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_cancelled'])!,
      isOfficialComplete: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_official_complete'])!,
      isSeedData: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_seed_data'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $SessionsTableTable createAlias(String alias) {
    return $SessionsTableTable(attachedDatabase, alias);
  }
}

class SessionsTableData extends DataClass
    implements Insertable<SessionsTableData> {
  final int sessionKey;
  final int meetingKey;
  final int year;
  final String sessionName;
  final String sessionType;
  final String location;
  final String countryName;
  final String countryCode;
  final String circuitShortName;
  final DateTime? dateStartUtc;
  final DateTime? dateEndUtc;
  final bool isCancelled;
  final bool isOfficialComplete;
  final bool isSeedData;
  final DateTime updatedAtUtc;
  const SessionsTableData(
      {required this.sessionKey,
      required this.meetingKey,
      required this.year,
      required this.sessionName,
      required this.sessionType,
      required this.location,
      required this.countryName,
      required this.countryCode,
      required this.circuitShortName,
      this.dateStartUtc,
      this.dateEndUtc,
      required this.isCancelled,
      required this.isOfficialComplete,
      required this.isSeedData,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_key'] = Variable<int>(sessionKey);
    map['meeting_key'] = Variable<int>(meetingKey);
    map['year'] = Variable<int>(year);
    map['session_name'] = Variable<String>(sessionName);
    map['session_type'] = Variable<String>(sessionType);
    map['location'] = Variable<String>(location);
    map['country_name'] = Variable<String>(countryName);
    map['country_code'] = Variable<String>(countryCode);
    map['circuit_short_name'] = Variable<String>(circuitShortName);
    if (!nullToAbsent || dateStartUtc != null) {
      map['date_start_utc'] = Variable<DateTime>(dateStartUtc);
    }
    if (!nullToAbsent || dateEndUtc != null) {
      map['date_end_utc'] = Variable<DateTime>(dateEndUtc);
    }
    map['is_cancelled'] = Variable<bool>(isCancelled);
    map['is_official_complete'] = Variable<bool>(isOfficialComplete);
    map['is_seed_data'] = Variable<bool>(isSeedData);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  SessionsTableCompanion toCompanion(bool nullToAbsent) {
    return SessionsTableCompanion(
      sessionKey: Value(sessionKey),
      meetingKey: Value(meetingKey),
      year: Value(year),
      sessionName: Value(sessionName),
      sessionType: Value(sessionType),
      location: Value(location),
      countryName: Value(countryName),
      countryCode: Value(countryCode),
      circuitShortName: Value(circuitShortName),
      dateStartUtc: dateStartUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dateStartUtc),
      dateEndUtc: dateEndUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(dateEndUtc),
      isCancelled: Value(isCancelled),
      isOfficialComplete: Value(isOfficialComplete),
      isSeedData: Value(isSeedData),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory SessionsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionsTableData(
      sessionKey: serializer.fromJson<int>(json['sessionKey']),
      meetingKey: serializer.fromJson<int>(json['meetingKey']),
      year: serializer.fromJson<int>(json['year']),
      sessionName: serializer.fromJson<String>(json['sessionName']),
      sessionType: serializer.fromJson<String>(json['sessionType']),
      location: serializer.fromJson<String>(json['location']),
      countryName: serializer.fromJson<String>(json['countryName']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      circuitShortName: serializer.fromJson<String>(json['circuitShortName']),
      dateStartUtc: serializer.fromJson<DateTime?>(json['dateStartUtc']),
      dateEndUtc: serializer.fromJson<DateTime?>(json['dateEndUtc']),
      isCancelled: serializer.fromJson<bool>(json['isCancelled']),
      isOfficialComplete: serializer.fromJson<bool>(json['isOfficialComplete']),
      isSeedData: serializer.fromJson<bool>(json['isSeedData']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionKey': serializer.toJson<int>(sessionKey),
      'meetingKey': serializer.toJson<int>(meetingKey),
      'year': serializer.toJson<int>(year),
      'sessionName': serializer.toJson<String>(sessionName),
      'sessionType': serializer.toJson<String>(sessionType),
      'location': serializer.toJson<String>(location),
      'countryName': serializer.toJson<String>(countryName),
      'countryCode': serializer.toJson<String>(countryCode),
      'circuitShortName': serializer.toJson<String>(circuitShortName),
      'dateStartUtc': serializer.toJson<DateTime?>(dateStartUtc),
      'dateEndUtc': serializer.toJson<DateTime?>(dateEndUtc),
      'isCancelled': serializer.toJson<bool>(isCancelled),
      'isOfficialComplete': serializer.toJson<bool>(isOfficialComplete),
      'isSeedData': serializer.toJson<bool>(isSeedData),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  SessionsTableData copyWith(
          {int? sessionKey,
          int? meetingKey,
          int? year,
          String? sessionName,
          String? sessionType,
          String? location,
          String? countryName,
          String? countryCode,
          String? circuitShortName,
          Value<DateTime?> dateStartUtc = const Value.absent(),
          Value<DateTime?> dateEndUtc = const Value.absent(),
          bool? isCancelled,
          bool? isOfficialComplete,
          bool? isSeedData,
          DateTime? updatedAtUtc}) =>
      SessionsTableData(
        sessionKey: sessionKey ?? this.sessionKey,
        meetingKey: meetingKey ?? this.meetingKey,
        year: year ?? this.year,
        sessionName: sessionName ?? this.sessionName,
        sessionType: sessionType ?? this.sessionType,
        location: location ?? this.location,
        countryName: countryName ?? this.countryName,
        countryCode: countryCode ?? this.countryCode,
        circuitShortName: circuitShortName ?? this.circuitShortName,
        dateStartUtc:
            dateStartUtc.present ? dateStartUtc.value : this.dateStartUtc,
        dateEndUtc: dateEndUtc.present ? dateEndUtc.value : this.dateEndUtc,
        isCancelled: isCancelled ?? this.isCancelled,
        isOfficialComplete: isOfficialComplete ?? this.isOfficialComplete,
        isSeedData: isSeedData ?? this.isSeedData,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  SessionsTableData copyWithCompanion(SessionsTableCompanion data) {
    return SessionsTableData(
      sessionKey:
          data.sessionKey.present ? data.sessionKey.value : this.sessionKey,
      meetingKey:
          data.meetingKey.present ? data.meetingKey.value : this.meetingKey,
      year: data.year.present ? data.year.value : this.year,
      sessionName:
          data.sessionName.present ? data.sessionName.value : this.sessionName,
      sessionType:
          data.sessionType.present ? data.sessionType.value : this.sessionType,
      location: data.location.present ? data.location.value : this.location,
      countryName:
          data.countryName.present ? data.countryName.value : this.countryName,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      circuitShortName: data.circuitShortName.present
          ? data.circuitShortName.value
          : this.circuitShortName,
      dateStartUtc: data.dateStartUtc.present
          ? data.dateStartUtc.value
          : this.dateStartUtc,
      dateEndUtc:
          data.dateEndUtc.present ? data.dateEndUtc.value : this.dateEndUtc,
      isCancelled:
          data.isCancelled.present ? data.isCancelled.value : this.isCancelled,
      isOfficialComplete: data.isOfficialComplete.present
          ? data.isOfficialComplete.value
          : this.isOfficialComplete,
      isSeedData:
          data.isSeedData.present ? data.isSeedData.value : this.isSeedData,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionsTableData(')
          ..write('sessionKey: $sessionKey, ')
          ..write('meetingKey: $meetingKey, ')
          ..write('year: $year, ')
          ..write('sessionName: $sessionName, ')
          ..write('sessionType: $sessionType, ')
          ..write('location: $location, ')
          ..write('countryName: $countryName, ')
          ..write('countryCode: $countryCode, ')
          ..write('circuitShortName: $circuitShortName, ')
          ..write('dateStartUtc: $dateStartUtc, ')
          ..write('dateEndUtc: $dateEndUtc, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('isOfficialComplete: $isOfficialComplete, ')
          ..write('isSeedData: $isSeedData, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      sessionKey,
      meetingKey,
      year,
      sessionName,
      sessionType,
      location,
      countryName,
      countryCode,
      circuitShortName,
      dateStartUtc,
      dateEndUtc,
      isCancelled,
      isOfficialComplete,
      isSeedData,
      updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionsTableData &&
          other.sessionKey == this.sessionKey &&
          other.meetingKey == this.meetingKey &&
          other.year == this.year &&
          other.sessionName == this.sessionName &&
          other.sessionType == this.sessionType &&
          other.location == this.location &&
          other.countryName == this.countryName &&
          other.countryCode == this.countryCode &&
          other.circuitShortName == this.circuitShortName &&
          other.dateStartUtc == this.dateStartUtc &&
          other.dateEndUtc == this.dateEndUtc &&
          other.isCancelled == this.isCancelled &&
          other.isOfficialComplete == this.isOfficialComplete &&
          other.isSeedData == this.isSeedData &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class SessionsTableCompanion extends UpdateCompanion<SessionsTableData> {
  final Value<int> sessionKey;
  final Value<int> meetingKey;
  final Value<int> year;
  final Value<String> sessionName;
  final Value<String> sessionType;
  final Value<String> location;
  final Value<String> countryName;
  final Value<String> countryCode;
  final Value<String> circuitShortName;
  final Value<DateTime?> dateStartUtc;
  final Value<DateTime?> dateEndUtc;
  final Value<bool> isCancelled;
  final Value<bool> isOfficialComplete;
  final Value<bool> isSeedData;
  final Value<DateTime> updatedAtUtc;
  const SessionsTableCompanion({
    this.sessionKey = const Value.absent(),
    this.meetingKey = const Value.absent(),
    this.year = const Value.absent(),
    this.sessionName = const Value.absent(),
    this.sessionType = const Value.absent(),
    this.location = const Value.absent(),
    this.countryName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.circuitShortName = const Value.absent(),
    this.dateStartUtc = const Value.absent(),
    this.dateEndUtc = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.isOfficialComplete = const Value.absent(),
    this.isSeedData = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  SessionsTableCompanion.insert({
    this.sessionKey = const Value.absent(),
    required int meetingKey,
    required int year,
    required String sessionName,
    this.sessionType = const Value.absent(),
    this.location = const Value.absent(),
    this.countryName = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.circuitShortName = const Value.absent(),
    this.dateStartUtc = const Value.absent(),
    this.dateEndUtc = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.isOfficialComplete = const Value.absent(),
    this.isSeedData = const Value.absent(),
    required DateTime updatedAtUtc,
  })  : meetingKey = Value(meetingKey),
        year = Value(year),
        sessionName = Value(sessionName),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<SessionsTableData> custom({
    Expression<int>? sessionKey,
    Expression<int>? meetingKey,
    Expression<int>? year,
    Expression<String>? sessionName,
    Expression<String>? sessionType,
    Expression<String>? location,
    Expression<String>? countryName,
    Expression<String>? countryCode,
    Expression<String>? circuitShortName,
    Expression<DateTime>? dateStartUtc,
    Expression<DateTime>? dateEndUtc,
    Expression<bool>? isCancelled,
    Expression<bool>? isOfficialComplete,
    Expression<bool>? isSeedData,
    Expression<DateTime>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (sessionKey != null) 'session_key': sessionKey,
      if (meetingKey != null) 'meeting_key': meetingKey,
      if (year != null) 'year': year,
      if (sessionName != null) 'session_name': sessionName,
      if (sessionType != null) 'session_type': sessionType,
      if (location != null) 'location': location,
      if (countryName != null) 'country_name': countryName,
      if (countryCode != null) 'country_code': countryCode,
      if (circuitShortName != null) 'circuit_short_name': circuitShortName,
      if (dateStartUtc != null) 'date_start_utc': dateStartUtc,
      if (dateEndUtc != null) 'date_end_utc': dateEndUtc,
      if (isCancelled != null) 'is_cancelled': isCancelled,
      if (isOfficialComplete != null)
        'is_official_complete': isOfficialComplete,
      if (isSeedData != null) 'is_seed_data': isSeedData,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  SessionsTableCompanion copyWith(
      {Value<int>? sessionKey,
      Value<int>? meetingKey,
      Value<int>? year,
      Value<String>? sessionName,
      Value<String>? sessionType,
      Value<String>? location,
      Value<String>? countryName,
      Value<String>? countryCode,
      Value<String>? circuitShortName,
      Value<DateTime?>? dateStartUtc,
      Value<DateTime?>? dateEndUtc,
      Value<bool>? isCancelled,
      Value<bool>? isOfficialComplete,
      Value<bool>? isSeedData,
      Value<DateTime>? updatedAtUtc}) {
    return SessionsTableCompanion(
      sessionKey: sessionKey ?? this.sessionKey,
      meetingKey: meetingKey ?? this.meetingKey,
      year: year ?? this.year,
      sessionName: sessionName ?? this.sessionName,
      sessionType: sessionType ?? this.sessionType,
      location: location ?? this.location,
      countryName: countryName ?? this.countryName,
      countryCode: countryCode ?? this.countryCode,
      circuitShortName: circuitShortName ?? this.circuitShortName,
      dateStartUtc: dateStartUtc ?? this.dateStartUtc,
      dateEndUtc: dateEndUtc ?? this.dateEndUtc,
      isCancelled: isCancelled ?? this.isCancelled,
      isOfficialComplete: isOfficialComplete ?? this.isOfficialComplete,
      isSeedData: isSeedData ?? this.isSeedData,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionKey.present) {
      map['session_key'] = Variable<int>(sessionKey.value);
    }
    if (meetingKey.present) {
      map['meeting_key'] = Variable<int>(meetingKey.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (sessionName.present) {
      map['session_name'] = Variable<String>(sessionName.value);
    }
    if (sessionType.present) {
      map['session_type'] = Variable<String>(sessionType.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (countryName.present) {
      map['country_name'] = Variable<String>(countryName.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (circuitShortName.present) {
      map['circuit_short_name'] = Variable<String>(circuitShortName.value);
    }
    if (dateStartUtc.present) {
      map['date_start_utc'] = Variable<DateTime>(dateStartUtc.value);
    }
    if (dateEndUtc.present) {
      map['date_end_utc'] = Variable<DateTime>(dateEndUtc.value);
    }
    if (isCancelled.present) {
      map['is_cancelled'] = Variable<bool>(isCancelled.value);
    }
    if (isOfficialComplete.present) {
      map['is_official_complete'] = Variable<bool>(isOfficialComplete.value);
    }
    if (isSeedData.present) {
      map['is_seed_data'] = Variable<bool>(isSeedData.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsTableCompanion(')
          ..write('sessionKey: $sessionKey, ')
          ..write('meetingKey: $meetingKey, ')
          ..write('year: $year, ')
          ..write('sessionName: $sessionName, ')
          ..write('sessionType: $sessionType, ')
          ..write('location: $location, ')
          ..write('countryName: $countryName, ')
          ..write('countryCode: $countryCode, ')
          ..write('circuitShortName: $circuitShortName, ')
          ..write('dateStartUtc: $dateStartUtc, ')
          ..write('dateEndUtc: $dateEndUtc, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('isOfficialComplete: $isOfficialComplete, ')
          ..write('isSeedData: $isSeedData, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $DriversTableTable extends DriversTable
    with TableInfo<$DriversTableTable, DriversTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DriversTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _driverNumberMeta =
      const VerificationMeta('driverNumber');
  @override
  late final GeneratedColumn<int> driverNumber = GeneratedColumn<int>(
      'driver_number', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _seasonYearMeta =
      const VerificationMeta('seasonYear');
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
      'season_year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _broadcastNameMeta =
      const VerificationMeta('broadcastName');
  @override
  late final GeneratedColumn<String> broadcastName = GeneratedColumn<String>(
      'broadcast_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _fullNameMeta =
      const VerificationMeta('fullName');
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
      'full_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameAcronymMeta =
      const VerificationMeta('nameAcronym');
  @override
  late final GeneratedColumn<String> nameAcronym = GeneratedColumn<String>(
      'name_acronym', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _teamNameMeta =
      const VerificationMeta('teamName');
  @override
  late final GeneratedColumn<String> teamName = GeneratedColumn<String>(
      'team_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _teamColourMeta =
      const VerificationMeta('teamColour');
  @override
  late final GeneratedColumn<String> teamColour = GeneratedColumn<String>(
      'team_colour', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _firstNameMeta =
      const VerificationMeta('firstName');
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
      'first_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lastNameMeta =
      const VerificationMeta('lastName');
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
      'last_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _headshotUrlMeta =
      const VerificationMeta('headshotUrl');
  @override
  late final GeneratedColumn<String> headshotUrl = GeneratedColumn<String>(
      'headshot_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        driverNumber,
        seasonYear,
        broadcastName,
        fullName,
        nameAcronym,
        teamName,
        teamColour,
        firstName,
        lastName,
        headshotUrl,
        countryCode,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drivers';
  @override
  VerificationContext validateIntegrity(Insertable<DriversTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('driver_number')) {
      context.handle(
          _driverNumberMeta,
          driverNumber.isAcceptableOrUnknown(
              data['driver_number']!, _driverNumberMeta));
    }
    if (data.containsKey('season_year')) {
      context.handle(
          _seasonYearMeta,
          seasonYear.isAcceptableOrUnknown(
              data['season_year']!, _seasonYearMeta));
    } else if (isInserting) {
      context.missing(_seasonYearMeta);
    }
    if (data.containsKey('broadcast_name')) {
      context.handle(
          _broadcastNameMeta,
          broadcastName.isAcceptableOrUnknown(
              data['broadcast_name']!, _broadcastNameMeta));
    }
    if (data.containsKey('full_name')) {
      context.handle(_fullNameMeta,
          fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta));
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('name_acronym')) {
      context.handle(
          _nameAcronymMeta,
          nameAcronym.isAcceptableOrUnknown(
              data['name_acronym']!, _nameAcronymMeta));
    }
    if (data.containsKey('team_name')) {
      context.handle(_teamNameMeta,
          teamName.isAcceptableOrUnknown(data['team_name']!, _teamNameMeta));
    }
    if (data.containsKey('team_colour')) {
      context.handle(
          _teamColourMeta,
          teamColour.isAcceptableOrUnknown(
              data['team_colour']!, _teamColourMeta));
    }
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta,
          firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta,
          lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('headshot_url')) {
      context.handle(
          _headshotUrlMeta,
          headshotUrl.isAcceptableOrUnknown(
              data['headshot_url']!, _headshotUrlMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {driverNumber};
  @override
  DriversTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriversTableData(
      driverNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}driver_number'])!,
      seasonYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}season_year'])!,
      broadcastName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}broadcast_name'])!,
      fullName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}full_name'])!,
      nameAcronym: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_acronym'])!,
      teamName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_name'])!,
      teamColour: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_colour'])!,
      firstName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}first_name'])!,
      lastName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_name'])!,
      headshotUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}headshot_url']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $DriversTableTable createAlias(String alias) {
    return $DriversTableTable(attachedDatabase, alias);
  }
}

class DriversTableData extends DataClass
    implements Insertable<DriversTableData> {
  final int driverNumber;
  final int seasonYear;
  final String broadcastName;
  final String fullName;
  final String nameAcronym;
  final String teamName;
  final String teamColour;
  final String firstName;
  final String lastName;
  final String? headshotUrl;
  final String countryCode;
  final DateTime updatedAtUtc;
  const DriversTableData(
      {required this.driverNumber,
      required this.seasonYear,
      required this.broadcastName,
      required this.fullName,
      required this.nameAcronym,
      required this.teamName,
      required this.teamColour,
      required this.firstName,
      required this.lastName,
      this.headshotUrl,
      required this.countryCode,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['driver_number'] = Variable<int>(driverNumber);
    map['season_year'] = Variable<int>(seasonYear);
    map['broadcast_name'] = Variable<String>(broadcastName);
    map['full_name'] = Variable<String>(fullName);
    map['name_acronym'] = Variable<String>(nameAcronym);
    map['team_name'] = Variable<String>(teamName);
    map['team_colour'] = Variable<String>(teamColour);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    if (!nullToAbsent || headshotUrl != null) {
      map['headshot_url'] = Variable<String>(headshotUrl);
    }
    map['country_code'] = Variable<String>(countryCode);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  DriversTableCompanion toCompanion(bool nullToAbsent) {
    return DriversTableCompanion(
      driverNumber: Value(driverNumber),
      seasonYear: Value(seasonYear),
      broadcastName: Value(broadcastName),
      fullName: Value(fullName),
      nameAcronym: Value(nameAcronym),
      teamName: Value(teamName),
      teamColour: Value(teamColour),
      firstName: Value(firstName),
      lastName: Value(lastName),
      headshotUrl: headshotUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(headshotUrl),
      countryCode: Value(countryCode),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory DriversTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriversTableData(
      driverNumber: serializer.fromJson<int>(json['driverNumber']),
      seasonYear: serializer.fromJson<int>(json['seasonYear']),
      broadcastName: serializer.fromJson<String>(json['broadcastName']),
      fullName: serializer.fromJson<String>(json['fullName']),
      nameAcronym: serializer.fromJson<String>(json['nameAcronym']),
      teamName: serializer.fromJson<String>(json['teamName']),
      teamColour: serializer.fromJson<String>(json['teamColour']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      headshotUrl: serializer.fromJson<String?>(json['headshotUrl']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'driverNumber': serializer.toJson<int>(driverNumber),
      'seasonYear': serializer.toJson<int>(seasonYear),
      'broadcastName': serializer.toJson<String>(broadcastName),
      'fullName': serializer.toJson<String>(fullName),
      'nameAcronym': serializer.toJson<String>(nameAcronym),
      'teamName': serializer.toJson<String>(teamName),
      'teamColour': serializer.toJson<String>(teamColour),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'headshotUrl': serializer.toJson<String?>(headshotUrl),
      'countryCode': serializer.toJson<String>(countryCode),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  DriversTableData copyWith(
          {int? driverNumber,
          int? seasonYear,
          String? broadcastName,
          String? fullName,
          String? nameAcronym,
          String? teamName,
          String? teamColour,
          String? firstName,
          String? lastName,
          Value<String?> headshotUrl = const Value.absent(),
          String? countryCode,
          DateTime? updatedAtUtc}) =>
      DriversTableData(
        driverNumber: driverNumber ?? this.driverNumber,
        seasonYear: seasonYear ?? this.seasonYear,
        broadcastName: broadcastName ?? this.broadcastName,
        fullName: fullName ?? this.fullName,
        nameAcronym: nameAcronym ?? this.nameAcronym,
        teamName: teamName ?? this.teamName,
        teamColour: teamColour ?? this.teamColour,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        headshotUrl: headshotUrl.present ? headshotUrl.value : this.headshotUrl,
        countryCode: countryCode ?? this.countryCode,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  DriversTableData copyWithCompanion(DriversTableCompanion data) {
    return DriversTableData(
      driverNumber: data.driverNumber.present
          ? data.driverNumber.value
          : this.driverNumber,
      seasonYear:
          data.seasonYear.present ? data.seasonYear.value : this.seasonYear,
      broadcastName: data.broadcastName.present
          ? data.broadcastName.value
          : this.broadcastName,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      nameAcronym:
          data.nameAcronym.present ? data.nameAcronym.value : this.nameAcronym,
      teamName: data.teamName.present ? data.teamName.value : this.teamName,
      teamColour:
          data.teamColour.present ? data.teamColour.value : this.teamColour,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      headshotUrl:
          data.headshotUrl.present ? data.headshotUrl.value : this.headshotUrl,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriversTableData(')
          ..write('driverNumber: $driverNumber, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('broadcastName: $broadcastName, ')
          ..write('fullName: $fullName, ')
          ..write('nameAcronym: $nameAcronym, ')
          ..write('teamName: $teamName, ')
          ..write('teamColour: $teamColour, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('headshotUrl: $headshotUrl, ')
          ..write('countryCode: $countryCode, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      driverNumber,
      seasonYear,
      broadcastName,
      fullName,
      nameAcronym,
      teamName,
      teamColour,
      firstName,
      lastName,
      headshotUrl,
      countryCode,
      updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriversTableData &&
          other.driverNumber == this.driverNumber &&
          other.seasonYear == this.seasonYear &&
          other.broadcastName == this.broadcastName &&
          other.fullName == this.fullName &&
          other.nameAcronym == this.nameAcronym &&
          other.teamName == this.teamName &&
          other.teamColour == this.teamColour &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.headshotUrl == this.headshotUrl &&
          other.countryCode == this.countryCode &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class DriversTableCompanion extends UpdateCompanion<DriversTableData> {
  final Value<int> driverNumber;
  final Value<int> seasonYear;
  final Value<String> broadcastName;
  final Value<String> fullName;
  final Value<String> nameAcronym;
  final Value<String> teamName;
  final Value<String> teamColour;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<String?> headshotUrl;
  final Value<String> countryCode;
  final Value<DateTime> updatedAtUtc;
  const DriversTableCompanion({
    this.driverNumber = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.broadcastName = const Value.absent(),
    this.fullName = const Value.absent(),
    this.nameAcronym = const Value.absent(),
    this.teamName = const Value.absent(),
    this.teamColour = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.headshotUrl = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  DriversTableCompanion.insert({
    this.driverNumber = const Value.absent(),
    required int seasonYear,
    this.broadcastName = const Value.absent(),
    required String fullName,
    this.nameAcronym = const Value.absent(),
    this.teamName = const Value.absent(),
    this.teamColour = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.headshotUrl = const Value.absent(),
    this.countryCode = const Value.absent(),
    required DateTime updatedAtUtc,
  })  : seasonYear = Value(seasonYear),
        fullName = Value(fullName),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<DriversTableData> custom({
    Expression<int>? driverNumber,
    Expression<int>? seasonYear,
    Expression<String>? broadcastName,
    Expression<String>? fullName,
    Expression<String>? nameAcronym,
    Expression<String>? teamName,
    Expression<String>? teamColour,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? headshotUrl,
    Expression<String>? countryCode,
    Expression<DateTime>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (driverNumber != null) 'driver_number': driverNumber,
      if (seasonYear != null) 'season_year': seasonYear,
      if (broadcastName != null) 'broadcast_name': broadcastName,
      if (fullName != null) 'full_name': fullName,
      if (nameAcronym != null) 'name_acronym': nameAcronym,
      if (teamName != null) 'team_name': teamName,
      if (teamColour != null) 'team_colour': teamColour,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (headshotUrl != null) 'headshot_url': headshotUrl,
      if (countryCode != null) 'country_code': countryCode,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  DriversTableCompanion copyWith(
      {Value<int>? driverNumber,
      Value<int>? seasonYear,
      Value<String>? broadcastName,
      Value<String>? fullName,
      Value<String>? nameAcronym,
      Value<String>? teamName,
      Value<String>? teamColour,
      Value<String>? firstName,
      Value<String>? lastName,
      Value<String?>? headshotUrl,
      Value<String>? countryCode,
      Value<DateTime>? updatedAtUtc}) {
    return DriversTableCompanion(
      driverNumber: driverNumber ?? this.driverNumber,
      seasonYear: seasonYear ?? this.seasonYear,
      broadcastName: broadcastName ?? this.broadcastName,
      fullName: fullName ?? this.fullName,
      nameAcronym: nameAcronym ?? this.nameAcronym,
      teamName: teamName ?? this.teamName,
      teamColour: teamColour ?? this.teamColour,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      headshotUrl: headshotUrl ?? this.headshotUrl,
      countryCode: countryCode ?? this.countryCode,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (driverNumber.present) {
      map['driver_number'] = Variable<int>(driverNumber.value);
    }
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (broadcastName.present) {
      map['broadcast_name'] = Variable<String>(broadcastName.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (nameAcronym.present) {
      map['name_acronym'] = Variable<String>(nameAcronym.value);
    }
    if (teamName.present) {
      map['team_name'] = Variable<String>(teamName.value);
    }
    if (teamColour.present) {
      map['team_colour'] = Variable<String>(teamColour.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (headshotUrl.present) {
      map['headshot_url'] = Variable<String>(headshotUrl.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DriversTableCompanion(')
          ..write('driverNumber: $driverNumber, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('broadcastName: $broadcastName, ')
          ..write('fullName: $fullName, ')
          ..write('nameAcronym: $nameAcronym, ')
          ..write('teamName: $teamName, ')
          ..write('teamColour: $teamColour, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('headshotUrl: $headshotUrl, ')
          ..write('countryCode: $countryCode, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $DriverStandingsTableTable extends DriverStandingsTable
    with TableInfo<$DriverStandingsTableTable, DriverStandingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DriverStandingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seasonYearMeta =
      const VerificationMeta('seasonYear');
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
      'season_year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _permanentNumberMeta =
      const VerificationMeta('permanentNumber');
  @override
  late final GeneratedColumn<String> permanentNumber = GeneratedColumn<String>(
      'permanent_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
      'position', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<String> points = GeneratedColumn<String>(
      'points', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<String> wins = GeneratedColumn<String>(
      'wins', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('0'));
  static const VerificationMeta _driverIdMeta =
      const VerificationMeta('driverId');
  @override
  late final GeneratedColumn<String> driverId = GeneratedColumn<String>(
      'driver_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _givenNameMeta =
      const VerificationMeta('givenName');
  @override
  late final GeneratedColumn<String> givenName = GeneratedColumn<String>(
      'given_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _familyNameMeta =
      const VerificationMeta('familyName');
  @override
  late final GeneratedColumn<String> familyName = GeneratedColumn<String>(
      'family_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _nationalityMeta =
      const VerificationMeta('nationality');
  @override
  late final GeneratedColumn<String> nationality = GeneratedColumn<String>(
      'nationality', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _constructorIdMeta =
      const VerificationMeta('constructorId');
  @override
  late final GeneratedColumn<String> constructorId = GeneratedColumn<String>(
      'constructor_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _constructorNameMeta =
      const VerificationMeta('constructorName');
  @override
  late final GeneratedColumn<String> constructorName = GeneratedColumn<String>(
      'constructor_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isOfficialMeta =
      const VerificationMeta('isOfficial');
  @override
  late final GeneratedColumn<bool> isOfficial = GeneratedColumn<bool>(
      'is_official', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_official" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        seasonYear,
        permanentNumber,
        position,
        points,
        wins,
        driverId,
        givenName,
        familyName,
        nationality,
        constructorId,
        constructorName,
        isOfficial,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'driver_standings';
  @override
  VerificationContext validateIntegrity(
      Insertable<DriverStandingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('season_year')) {
      context.handle(
          _seasonYearMeta,
          seasonYear.isAcceptableOrUnknown(
              data['season_year']!, _seasonYearMeta));
    } else if (isInserting) {
      context.missing(_seasonYearMeta);
    }
    if (data.containsKey('permanent_number')) {
      context.handle(
          _permanentNumberMeta,
          permanentNumber.isAcceptableOrUnknown(
              data['permanent_number']!, _permanentNumberMeta));
    } else if (isInserting) {
      context.missing(_permanentNumberMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('wins')) {
      context.handle(
          _winsMeta, wins.isAcceptableOrUnknown(data['wins']!, _winsMeta));
    }
    if (data.containsKey('driver_id')) {
      context.handle(_driverIdMeta,
          driverId.isAcceptableOrUnknown(data['driver_id']!, _driverIdMeta));
    }
    if (data.containsKey('given_name')) {
      context.handle(_givenNameMeta,
          givenName.isAcceptableOrUnknown(data['given_name']!, _givenNameMeta));
    }
    if (data.containsKey('family_name')) {
      context.handle(
          _familyNameMeta,
          familyName.isAcceptableOrUnknown(
              data['family_name']!, _familyNameMeta));
    }
    if (data.containsKey('nationality')) {
      context.handle(
          _nationalityMeta,
          nationality.isAcceptableOrUnknown(
              data['nationality']!, _nationalityMeta));
    }
    if (data.containsKey('constructor_id')) {
      context.handle(
          _constructorIdMeta,
          constructorId.isAcceptableOrUnknown(
              data['constructor_id']!, _constructorIdMeta));
    }
    if (data.containsKey('constructor_name')) {
      context.handle(
          _constructorNameMeta,
          constructorName.isAcceptableOrUnknown(
              data['constructor_name']!, _constructorNameMeta));
    }
    if (data.containsKey('is_official')) {
      context.handle(
          _isOfficialMeta,
          isOfficial.isAcceptableOrUnknown(
              data['is_official']!, _isOfficialMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seasonYear, permanentNumber};
  @override
  DriverStandingsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DriverStandingsTableData(
      seasonYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}season_year'])!,
      permanentNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}permanent_number'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}position'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}points'])!,
      wins: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wins'])!,
      driverId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}driver_id'])!,
      givenName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}given_name'])!,
      familyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}family_name'])!,
      nationality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nationality'])!,
      constructorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}constructor_id'])!,
      constructorName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}constructor_name'])!,
      isOfficial: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_official'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $DriverStandingsTableTable createAlias(String alias) {
    return $DriverStandingsTableTable(attachedDatabase, alias);
  }
}

class DriverStandingsTableData extends DataClass
    implements Insertable<DriverStandingsTableData> {
  final int seasonYear;
  final String permanentNumber;
  final String position;
  final String points;
  final String wins;
  final String driverId;
  final String givenName;
  final String familyName;
  final String nationality;
  final String constructorId;
  final String constructorName;
  final bool isOfficial;
  final DateTime updatedAtUtc;
  const DriverStandingsTableData(
      {required this.seasonYear,
      required this.permanentNumber,
      required this.position,
      required this.points,
      required this.wins,
      required this.driverId,
      required this.givenName,
      required this.familyName,
      required this.nationality,
      required this.constructorId,
      required this.constructorName,
      required this.isOfficial,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['season_year'] = Variable<int>(seasonYear);
    map['permanent_number'] = Variable<String>(permanentNumber);
    map['position'] = Variable<String>(position);
    map['points'] = Variable<String>(points);
    map['wins'] = Variable<String>(wins);
    map['driver_id'] = Variable<String>(driverId);
    map['given_name'] = Variable<String>(givenName);
    map['family_name'] = Variable<String>(familyName);
    map['nationality'] = Variable<String>(nationality);
    map['constructor_id'] = Variable<String>(constructorId);
    map['constructor_name'] = Variable<String>(constructorName);
    map['is_official'] = Variable<bool>(isOfficial);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  DriverStandingsTableCompanion toCompanion(bool nullToAbsent) {
    return DriverStandingsTableCompanion(
      seasonYear: Value(seasonYear),
      permanentNumber: Value(permanentNumber),
      position: Value(position),
      points: Value(points),
      wins: Value(wins),
      driverId: Value(driverId),
      givenName: Value(givenName),
      familyName: Value(familyName),
      nationality: Value(nationality),
      constructorId: Value(constructorId),
      constructorName: Value(constructorName),
      isOfficial: Value(isOfficial),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory DriverStandingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DriverStandingsTableData(
      seasonYear: serializer.fromJson<int>(json['seasonYear']),
      permanentNumber: serializer.fromJson<String>(json['permanentNumber']),
      position: serializer.fromJson<String>(json['position']),
      points: serializer.fromJson<String>(json['points']),
      wins: serializer.fromJson<String>(json['wins']),
      driverId: serializer.fromJson<String>(json['driverId']),
      givenName: serializer.fromJson<String>(json['givenName']),
      familyName: serializer.fromJson<String>(json['familyName']),
      nationality: serializer.fromJson<String>(json['nationality']),
      constructorId: serializer.fromJson<String>(json['constructorId']),
      constructorName: serializer.fromJson<String>(json['constructorName']),
      isOfficial: serializer.fromJson<bool>(json['isOfficial']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seasonYear': serializer.toJson<int>(seasonYear),
      'permanentNumber': serializer.toJson<String>(permanentNumber),
      'position': serializer.toJson<String>(position),
      'points': serializer.toJson<String>(points),
      'wins': serializer.toJson<String>(wins),
      'driverId': serializer.toJson<String>(driverId),
      'givenName': serializer.toJson<String>(givenName),
      'familyName': serializer.toJson<String>(familyName),
      'nationality': serializer.toJson<String>(nationality),
      'constructorId': serializer.toJson<String>(constructorId),
      'constructorName': serializer.toJson<String>(constructorName),
      'isOfficial': serializer.toJson<bool>(isOfficial),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  DriverStandingsTableData copyWith(
          {int? seasonYear,
          String? permanentNumber,
          String? position,
          String? points,
          String? wins,
          String? driverId,
          String? givenName,
          String? familyName,
          String? nationality,
          String? constructorId,
          String? constructorName,
          bool? isOfficial,
          DateTime? updatedAtUtc}) =>
      DriverStandingsTableData(
        seasonYear: seasonYear ?? this.seasonYear,
        permanentNumber: permanentNumber ?? this.permanentNumber,
        position: position ?? this.position,
        points: points ?? this.points,
        wins: wins ?? this.wins,
        driverId: driverId ?? this.driverId,
        givenName: givenName ?? this.givenName,
        familyName: familyName ?? this.familyName,
        nationality: nationality ?? this.nationality,
        constructorId: constructorId ?? this.constructorId,
        constructorName: constructorName ?? this.constructorName,
        isOfficial: isOfficial ?? this.isOfficial,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  DriverStandingsTableData copyWithCompanion(
      DriverStandingsTableCompanion data) {
    return DriverStandingsTableData(
      seasonYear:
          data.seasonYear.present ? data.seasonYear.value : this.seasonYear,
      permanentNumber: data.permanentNumber.present
          ? data.permanentNumber.value
          : this.permanentNumber,
      position: data.position.present ? data.position.value : this.position,
      points: data.points.present ? data.points.value : this.points,
      wins: data.wins.present ? data.wins.value : this.wins,
      driverId: data.driverId.present ? data.driverId.value : this.driverId,
      givenName: data.givenName.present ? data.givenName.value : this.givenName,
      familyName:
          data.familyName.present ? data.familyName.value : this.familyName,
      nationality:
          data.nationality.present ? data.nationality.value : this.nationality,
      constructorId: data.constructorId.present
          ? data.constructorId.value
          : this.constructorId,
      constructorName: data.constructorName.present
          ? data.constructorName.value
          : this.constructorName,
      isOfficial:
          data.isOfficial.present ? data.isOfficial.value : this.isOfficial,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DriverStandingsTableData(')
          ..write('seasonYear: $seasonYear, ')
          ..write('permanentNumber: $permanentNumber, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('wins: $wins, ')
          ..write('driverId: $driverId, ')
          ..write('givenName: $givenName, ')
          ..write('familyName: $familyName, ')
          ..write('nationality: $nationality, ')
          ..write('constructorId: $constructorId, ')
          ..write('constructorName: $constructorName, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      seasonYear,
      permanentNumber,
      position,
      points,
      wins,
      driverId,
      givenName,
      familyName,
      nationality,
      constructorId,
      constructorName,
      isOfficial,
      updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DriverStandingsTableData &&
          other.seasonYear == this.seasonYear &&
          other.permanentNumber == this.permanentNumber &&
          other.position == this.position &&
          other.points == this.points &&
          other.wins == this.wins &&
          other.driverId == this.driverId &&
          other.givenName == this.givenName &&
          other.familyName == this.familyName &&
          other.nationality == this.nationality &&
          other.constructorId == this.constructorId &&
          other.constructorName == this.constructorName &&
          other.isOfficial == this.isOfficial &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class DriverStandingsTableCompanion
    extends UpdateCompanion<DriverStandingsTableData> {
  final Value<int> seasonYear;
  final Value<String> permanentNumber;
  final Value<String> position;
  final Value<String> points;
  final Value<String> wins;
  final Value<String> driverId;
  final Value<String> givenName;
  final Value<String> familyName;
  final Value<String> nationality;
  final Value<String> constructorId;
  final Value<String> constructorName;
  final Value<bool> isOfficial;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const DriverStandingsTableCompanion({
    this.seasonYear = const Value.absent(),
    this.permanentNumber = const Value.absent(),
    this.position = const Value.absent(),
    this.points = const Value.absent(),
    this.wins = const Value.absent(),
    this.driverId = const Value.absent(),
    this.givenName = const Value.absent(),
    this.familyName = const Value.absent(),
    this.nationality = const Value.absent(),
    this.constructorId = const Value.absent(),
    this.constructorName = const Value.absent(),
    this.isOfficial = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DriverStandingsTableCompanion.insert({
    required int seasonYear,
    required String permanentNumber,
    required String position,
    required String points,
    this.wins = const Value.absent(),
    this.driverId = const Value.absent(),
    this.givenName = const Value.absent(),
    this.familyName = const Value.absent(),
    this.nationality = const Value.absent(),
    this.constructorId = const Value.absent(),
    this.constructorName = const Value.absent(),
    this.isOfficial = const Value.absent(),
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  })  : seasonYear = Value(seasonYear),
        permanentNumber = Value(permanentNumber),
        position = Value(position),
        points = Value(points),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<DriverStandingsTableData> custom({
    Expression<int>? seasonYear,
    Expression<String>? permanentNumber,
    Expression<String>? position,
    Expression<String>? points,
    Expression<String>? wins,
    Expression<String>? driverId,
    Expression<String>? givenName,
    Expression<String>? familyName,
    Expression<String>? nationality,
    Expression<String>? constructorId,
    Expression<String>? constructorName,
    Expression<bool>? isOfficial,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seasonYear != null) 'season_year': seasonYear,
      if (permanentNumber != null) 'permanent_number': permanentNumber,
      if (position != null) 'position': position,
      if (points != null) 'points': points,
      if (wins != null) 'wins': wins,
      if (driverId != null) 'driver_id': driverId,
      if (givenName != null) 'given_name': givenName,
      if (familyName != null) 'family_name': familyName,
      if (nationality != null) 'nationality': nationality,
      if (constructorId != null) 'constructor_id': constructorId,
      if (constructorName != null) 'constructor_name': constructorName,
      if (isOfficial != null) 'is_official': isOfficial,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DriverStandingsTableCompanion copyWith(
      {Value<int>? seasonYear,
      Value<String>? permanentNumber,
      Value<String>? position,
      Value<String>? points,
      Value<String>? wins,
      Value<String>? driverId,
      Value<String>? givenName,
      Value<String>? familyName,
      Value<String>? nationality,
      Value<String>? constructorId,
      Value<String>? constructorName,
      Value<bool>? isOfficial,
      Value<DateTime>? updatedAtUtc,
      Value<int>? rowid}) {
    return DriverStandingsTableCompanion(
      seasonYear: seasonYear ?? this.seasonYear,
      permanentNumber: permanentNumber ?? this.permanentNumber,
      position: position ?? this.position,
      points: points ?? this.points,
      wins: wins ?? this.wins,
      driverId: driverId ?? this.driverId,
      givenName: givenName ?? this.givenName,
      familyName: familyName ?? this.familyName,
      nationality: nationality ?? this.nationality,
      constructorId: constructorId ?? this.constructorId,
      constructorName: constructorName ?? this.constructorName,
      isOfficial: isOfficial ?? this.isOfficial,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (permanentNumber.present) {
      map['permanent_number'] = Variable<String>(permanentNumber.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (points.present) {
      map['points'] = Variable<String>(points.value);
    }
    if (wins.present) {
      map['wins'] = Variable<String>(wins.value);
    }
    if (driverId.present) {
      map['driver_id'] = Variable<String>(driverId.value);
    }
    if (givenName.present) {
      map['given_name'] = Variable<String>(givenName.value);
    }
    if (familyName.present) {
      map['family_name'] = Variable<String>(familyName.value);
    }
    if (nationality.present) {
      map['nationality'] = Variable<String>(nationality.value);
    }
    if (constructorId.present) {
      map['constructor_id'] = Variable<String>(constructorId.value);
    }
    if (constructorName.present) {
      map['constructor_name'] = Variable<String>(constructorName.value);
    }
    if (isOfficial.present) {
      map['is_official'] = Variable<bool>(isOfficial.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DriverStandingsTableCompanion(')
          ..write('seasonYear: $seasonYear, ')
          ..write('permanentNumber: $permanentNumber, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('wins: $wins, ')
          ..write('driverId: $driverId, ')
          ..write('givenName: $givenName, ')
          ..write('familyName: $familyName, ')
          ..write('nationality: $nationality, ')
          ..write('constructorId: $constructorId, ')
          ..write('constructorName: $constructorName, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConstructorStandingsTableTable extends ConstructorStandingsTable
    with
        TableInfo<$ConstructorStandingsTableTable,
            ConstructorStandingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConstructorStandingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seasonYearMeta =
      const VerificationMeta('seasonYear');
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
      'season_year', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _constructorIdMeta =
      const VerificationMeta('constructorId');
  @override
  late final GeneratedColumn<String> constructorId = GeneratedColumn<String>(
      'constructor_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
      'position', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<String> points = GeneratedColumn<String>(
      'points', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _winsMeta = const VerificationMeta('wins');
  @override
  late final GeneratedColumn<String> wins = GeneratedColumn<String>(
      'wins', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('0'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nationalityMeta =
      const VerificationMeta('nationality');
  @override
  late final GeneratedColumn<String> nationality = GeneratedColumn<String>(
      'nationality', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isOfficialMeta =
      const VerificationMeta('isOfficial');
  @override
  late final GeneratedColumn<bool> isOfficial = GeneratedColumn<bool>(
      'is_official', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_official" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        seasonYear,
        constructorId,
        position,
        points,
        wins,
        name,
        nationality,
        isOfficial,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'constructor_standings';
  @override
  VerificationContext validateIntegrity(
      Insertable<ConstructorStandingsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('season_year')) {
      context.handle(
          _seasonYearMeta,
          seasonYear.isAcceptableOrUnknown(
              data['season_year']!, _seasonYearMeta));
    } else if (isInserting) {
      context.missing(_seasonYearMeta);
    }
    if (data.containsKey('constructor_id')) {
      context.handle(
          _constructorIdMeta,
          constructorId.isAcceptableOrUnknown(
              data['constructor_id']!, _constructorIdMeta));
    } else if (isInserting) {
      context.missing(_constructorIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('wins')) {
      context.handle(
          _winsMeta, wins.isAcceptableOrUnknown(data['wins']!, _winsMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nationality')) {
      context.handle(
          _nationalityMeta,
          nationality.isAcceptableOrUnknown(
              data['nationality']!, _nationalityMeta));
    }
    if (data.containsKey('is_official')) {
      context.handle(
          _isOfficialMeta,
          isOfficial.isAcceptableOrUnknown(
              data['is_official']!, _isOfficialMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seasonYear, constructorId};
  @override
  ConstructorStandingsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConstructorStandingsTableData(
      seasonYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}season_year'])!,
      constructorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}constructor_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}position'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}points'])!,
      wins: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wins'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      nationality: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nationality'])!,
      isOfficial: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_official'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $ConstructorStandingsTableTable createAlias(String alias) {
    return $ConstructorStandingsTableTable(attachedDatabase, alias);
  }
}

class ConstructorStandingsTableData extends DataClass
    implements Insertable<ConstructorStandingsTableData> {
  final int seasonYear;
  final String constructorId;
  final String position;
  final String points;
  final String wins;
  final String name;
  final String nationality;
  final bool isOfficial;
  final DateTime updatedAtUtc;
  const ConstructorStandingsTableData(
      {required this.seasonYear,
      required this.constructorId,
      required this.position,
      required this.points,
      required this.wins,
      required this.name,
      required this.nationality,
      required this.isOfficial,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['season_year'] = Variable<int>(seasonYear);
    map['constructor_id'] = Variable<String>(constructorId);
    map['position'] = Variable<String>(position);
    map['points'] = Variable<String>(points);
    map['wins'] = Variable<String>(wins);
    map['name'] = Variable<String>(name);
    map['nationality'] = Variable<String>(nationality);
    map['is_official'] = Variable<bool>(isOfficial);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  ConstructorStandingsTableCompanion toCompanion(bool nullToAbsent) {
    return ConstructorStandingsTableCompanion(
      seasonYear: Value(seasonYear),
      constructorId: Value(constructorId),
      position: Value(position),
      points: Value(points),
      wins: Value(wins),
      name: Value(name),
      nationality: Value(nationality),
      isOfficial: Value(isOfficial),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory ConstructorStandingsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConstructorStandingsTableData(
      seasonYear: serializer.fromJson<int>(json['seasonYear']),
      constructorId: serializer.fromJson<String>(json['constructorId']),
      position: serializer.fromJson<String>(json['position']),
      points: serializer.fromJson<String>(json['points']),
      wins: serializer.fromJson<String>(json['wins']),
      name: serializer.fromJson<String>(json['name']),
      nationality: serializer.fromJson<String>(json['nationality']),
      isOfficial: serializer.fromJson<bool>(json['isOfficial']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seasonYear': serializer.toJson<int>(seasonYear),
      'constructorId': serializer.toJson<String>(constructorId),
      'position': serializer.toJson<String>(position),
      'points': serializer.toJson<String>(points),
      'wins': serializer.toJson<String>(wins),
      'name': serializer.toJson<String>(name),
      'nationality': serializer.toJson<String>(nationality),
      'isOfficial': serializer.toJson<bool>(isOfficial),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  ConstructorStandingsTableData copyWith(
          {int? seasonYear,
          String? constructorId,
          String? position,
          String? points,
          String? wins,
          String? name,
          String? nationality,
          bool? isOfficial,
          DateTime? updatedAtUtc}) =>
      ConstructorStandingsTableData(
        seasonYear: seasonYear ?? this.seasonYear,
        constructorId: constructorId ?? this.constructorId,
        position: position ?? this.position,
        points: points ?? this.points,
        wins: wins ?? this.wins,
        name: name ?? this.name,
        nationality: nationality ?? this.nationality,
        isOfficial: isOfficial ?? this.isOfficial,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  ConstructorStandingsTableData copyWithCompanion(
      ConstructorStandingsTableCompanion data) {
    return ConstructorStandingsTableData(
      seasonYear:
          data.seasonYear.present ? data.seasonYear.value : this.seasonYear,
      constructorId: data.constructorId.present
          ? data.constructorId.value
          : this.constructorId,
      position: data.position.present ? data.position.value : this.position,
      points: data.points.present ? data.points.value : this.points,
      wins: data.wins.present ? data.wins.value : this.wins,
      name: data.name.present ? data.name.value : this.name,
      nationality:
          data.nationality.present ? data.nationality.value : this.nationality,
      isOfficial:
          data.isOfficial.present ? data.isOfficial.value : this.isOfficial,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConstructorStandingsTableData(')
          ..write('seasonYear: $seasonYear, ')
          ..write('constructorId: $constructorId, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('wins: $wins, ')
          ..write('name: $name, ')
          ..write('nationality: $nationality, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seasonYear, constructorId, position, points,
      wins, name, nationality, isOfficial, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConstructorStandingsTableData &&
          other.seasonYear == this.seasonYear &&
          other.constructorId == this.constructorId &&
          other.position == this.position &&
          other.points == this.points &&
          other.wins == this.wins &&
          other.name == this.name &&
          other.nationality == this.nationality &&
          other.isOfficial == this.isOfficial &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class ConstructorStandingsTableCompanion
    extends UpdateCompanion<ConstructorStandingsTableData> {
  final Value<int> seasonYear;
  final Value<String> constructorId;
  final Value<String> position;
  final Value<String> points;
  final Value<String> wins;
  final Value<String> name;
  final Value<String> nationality;
  final Value<bool> isOfficial;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const ConstructorStandingsTableCompanion({
    this.seasonYear = const Value.absent(),
    this.constructorId = const Value.absent(),
    this.position = const Value.absent(),
    this.points = const Value.absent(),
    this.wins = const Value.absent(),
    this.name = const Value.absent(),
    this.nationality = const Value.absent(),
    this.isOfficial = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConstructorStandingsTableCompanion.insert({
    required int seasonYear,
    required String constructorId,
    required String position,
    required String points,
    this.wins = const Value.absent(),
    required String name,
    this.nationality = const Value.absent(),
    this.isOfficial = const Value.absent(),
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  })  : seasonYear = Value(seasonYear),
        constructorId = Value(constructorId),
        position = Value(position),
        points = Value(points),
        name = Value(name),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<ConstructorStandingsTableData> custom({
    Expression<int>? seasonYear,
    Expression<String>? constructorId,
    Expression<String>? position,
    Expression<String>? points,
    Expression<String>? wins,
    Expression<String>? name,
    Expression<String>? nationality,
    Expression<bool>? isOfficial,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seasonYear != null) 'season_year': seasonYear,
      if (constructorId != null) 'constructor_id': constructorId,
      if (position != null) 'position': position,
      if (points != null) 'points': points,
      if (wins != null) 'wins': wins,
      if (name != null) 'name': name,
      if (nationality != null) 'nationality': nationality,
      if (isOfficial != null) 'is_official': isOfficial,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConstructorStandingsTableCompanion copyWith(
      {Value<int>? seasonYear,
      Value<String>? constructorId,
      Value<String>? position,
      Value<String>? points,
      Value<String>? wins,
      Value<String>? name,
      Value<String>? nationality,
      Value<bool>? isOfficial,
      Value<DateTime>? updatedAtUtc,
      Value<int>? rowid}) {
    return ConstructorStandingsTableCompanion(
      seasonYear: seasonYear ?? this.seasonYear,
      constructorId: constructorId ?? this.constructorId,
      position: position ?? this.position,
      points: points ?? this.points,
      wins: wins ?? this.wins,
      name: name ?? this.name,
      nationality: nationality ?? this.nationality,
      isOfficial: isOfficial ?? this.isOfficial,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (constructorId.present) {
      map['constructor_id'] = Variable<String>(constructorId.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (points.present) {
      map['points'] = Variable<String>(points.value);
    }
    if (wins.present) {
      map['wins'] = Variable<String>(wins.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nationality.present) {
      map['nationality'] = Variable<String>(nationality.value);
    }
    if (isOfficial.present) {
      map['is_official'] = Variable<bool>(isOfficial.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConstructorStandingsTableCompanion(')
          ..write('seasonYear: $seasonYear, ')
          ..write('constructorId: $constructorId, ')
          ..write('position: $position, ')
          ..write('points: $points, ')
          ..write('wins: $wins, ')
          ..write('name: $name, ')
          ..write('nationality: $nationality, ')
          ..write('isOfficial: $isOfficial, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionSnapshotsTableTable extends SessionSnapshotsTable
    with TableInfo<$SessionSnapshotsTableTable, SessionSnapshotsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionSnapshotsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionKeyMeta =
      const VerificationMeta('sessionKey');
  @override
  late final GeneratedColumn<int> sessionKey = GeneratedColumn<int>(
      'session_key', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dataTypeMeta =
      const VerificationMeta('dataType');
  @override
  late final GeneratedColumn<String> dataType = GeneratedColumn<String>(
      'data_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dataHashMeta =
      const VerificationMeta('dataHash');
  @override
  late final GeneratedColumn<String> dataHash = GeneratedColumn<String>(
      'data_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _capturedAtUtcMeta =
      const VerificationMeta('capturedAtUtc');
  @override
  late final GeneratedColumn<DateTime> capturedAtUtc =
      GeneratedColumn<DateTime>('captured_at_utc', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isLiveSnapshotMeta =
      const VerificationMeta('isLiveSnapshot');
  @override
  late final GeneratedColumn<bool> isLiveSnapshot = GeneratedColumn<bool>(
      'is_live_snapshot', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_live_snapshot" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        sessionKey,
        dataType,
        payloadJson,
        dataHash,
        capturedAtUtc,
        isLiveSnapshot,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_results_snapshots';
  @override
  VerificationContext validateIntegrity(
      Insertable<SessionSnapshotsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_key')) {
      context.handle(
          _sessionKeyMeta,
          sessionKey.isAcceptableOrUnknown(
              data['session_key']!, _sessionKeyMeta));
    } else if (isInserting) {
      context.missing(_sessionKeyMeta);
    }
    if (data.containsKey('data_type')) {
      context.handle(_dataTypeMeta,
          dataType.isAcceptableOrUnknown(data['data_type']!, _dataTypeMeta));
    } else if (isInserting) {
      context.missing(_dataTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('data_hash')) {
      context.handle(_dataHashMeta,
          dataHash.isAcceptableOrUnknown(data['data_hash']!, _dataHashMeta));
    } else if (isInserting) {
      context.missing(_dataHashMeta);
    }
    if (data.containsKey('captured_at_utc')) {
      context.handle(
          _capturedAtUtcMeta,
          capturedAtUtc.isAcceptableOrUnknown(
              data['captured_at_utc']!, _capturedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_capturedAtUtcMeta);
    }
    if (data.containsKey('is_live_snapshot')) {
      context.handle(
          _isLiveSnapshotMeta,
          isLiveSnapshot.isAcceptableOrUnknown(
              data['is_live_snapshot']!, _isLiveSnapshotMeta));
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionKey, dataType};
  @override
  SessionSnapshotsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionSnapshotsTableData(
      sessionKey: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_key'])!,
      dataType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      dataHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data_hash'])!,
      capturedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}captured_at_utc'])!,
      isLiveSnapshot: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_live_snapshot'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $SessionSnapshotsTableTable createAlias(String alias) {
    return $SessionSnapshotsTableTable(attachedDatabase, alias);
  }
}

class SessionSnapshotsTableData extends DataClass
    implements Insertable<SessionSnapshotsTableData> {
  final int sessionKey;
  final String dataType;
  final String payloadJson;
  final String dataHash;
  final DateTime capturedAtUtc;
  final bool isLiveSnapshot;
  final DateTime updatedAtUtc;
  const SessionSnapshotsTableData(
      {required this.sessionKey,
      required this.dataType,
      required this.payloadJson,
      required this.dataHash,
      required this.capturedAtUtc,
      required this.isLiveSnapshot,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_key'] = Variable<int>(sessionKey);
    map['data_type'] = Variable<String>(dataType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['data_hash'] = Variable<String>(dataHash);
    map['captured_at_utc'] = Variable<DateTime>(capturedAtUtc);
    map['is_live_snapshot'] = Variable<bool>(isLiveSnapshot);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  SessionSnapshotsTableCompanion toCompanion(bool nullToAbsent) {
    return SessionSnapshotsTableCompanion(
      sessionKey: Value(sessionKey),
      dataType: Value(dataType),
      payloadJson: Value(payloadJson),
      dataHash: Value(dataHash),
      capturedAtUtc: Value(capturedAtUtc),
      isLiveSnapshot: Value(isLiveSnapshot),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory SessionSnapshotsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionSnapshotsTableData(
      sessionKey: serializer.fromJson<int>(json['sessionKey']),
      dataType: serializer.fromJson<String>(json['dataType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      dataHash: serializer.fromJson<String>(json['dataHash']),
      capturedAtUtc: serializer.fromJson<DateTime>(json['capturedAtUtc']),
      isLiveSnapshot: serializer.fromJson<bool>(json['isLiveSnapshot']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionKey': serializer.toJson<int>(sessionKey),
      'dataType': serializer.toJson<String>(dataType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'dataHash': serializer.toJson<String>(dataHash),
      'capturedAtUtc': serializer.toJson<DateTime>(capturedAtUtc),
      'isLiveSnapshot': serializer.toJson<bool>(isLiveSnapshot),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  SessionSnapshotsTableData copyWith(
          {int? sessionKey,
          String? dataType,
          String? payloadJson,
          String? dataHash,
          DateTime? capturedAtUtc,
          bool? isLiveSnapshot,
          DateTime? updatedAtUtc}) =>
      SessionSnapshotsTableData(
        sessionKey: sessionKey ?? this.sessionKey,
        dataType: dataType ?? this.dataType,
        payloadJson: payloadJson ?? this.payloadJson,
        dataHash: dataHash ?? this.dataHash,
        capturedAtUtc: capturedAtUtc ?? this.capturedAtUtc,
        isLiveSnapshot: isLiveSnapshot ?? this.isLiveSnapshot,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  SessionSnapshotsTableData copyWithCompanion(
      SessionSnapshotsTableCompanion data) {
    return SessionSnapshotsTableData(
      sessionKey:
          data.sessionKey.present ? data.sessionKey.value : this.sessionKey,
      dataType: data.dataType.present ? data.dataType.value : this.dataType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      dataHash: data.dataHash.present ? data.dataHash.value : this.dataHash,
      capturedAtUtc: data.capturedAtUtc.present
          ? data.capturedAtUtc.value
          : this.capturedAtUtc,
      isLiveSnapshot: data.isLiveSnapshot.present
          ? data.isLiveSnapshot.value
          : this.isLiveSnapshot,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionSnapshotsTableData(')
          ..write('sessionKey: $sessionKey, ')
          ..write('dataType: $dataType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('dataHash: $dataHash, ')
          ..write('capturedAtUtc: $capturedAtUtc, ')
          ..write('isLiveSnapshot: $isLiveSnapshot, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionKey, dataType, payloadJson, dataHash,
      capturedAtUtc, isLiveSnapshot, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionSnapshotsTableData &&
          other.sessionKey == this.sessionKey &&
          other.dataType == this.dataType &&
          other.payloadJson == this.payloadJson &&
          other.dataHash == this.dataHash &&
          other.capturedAtUtc == this.capturedAtUtc &&
          other.isLiveSnapshot == this.isLiveSnapshot &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class SessionSnapshotsTableCompanion
    extends UpdateCompanion<SessionSnapshotsTableData> {
  final Value<int> sessionKey;
  final Value<String> dataType;
  final Value<String> payloadJson;
  final Value<String> dataHash;
  final Value<DateTime> capturedAtUtc;
  final Value<bool> isLiveSnapshot;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const SessionSnapshotsTableCompanion({
    this.sessionKey = const Value.absent(),
    this.dataType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.dataHash = const Value.absent(),
    this.capturedAtUtc = const Value.absent(),
    this.isLiveSnapshot = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionSnapshotsTableCompanion.insert({
    required int sessionKey,
    required String dataType,
    required String payloadJson,
    required String dataHash,
    required DateTime capturedAtUtc,
    this.isLiveSnapshot = const Value.absent(),
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  })  : sessionKey = Value(sessionKey),
        dataType = Value(dataType),
        payloadJson = Value(payloadJson),
        dataHash = Value(dataHash),
        capturedAtUtc = Value(capturedAtUtc),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<SessionSnapshotsTableData> custom({
    Expression<int>? sessionKey,
    Expression<String>? dataType,
    Expression<String>? payloadJson,
    Expression<String>? dataHash,
    Expression<DateTime>? capturedAtUtc,
    Expression<bool>? isLiveSnapshot,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionKey != null) 'session_key': sessionKey,
      if (dataType != null) 'data_type': dataType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (dataHash != null) 'data_hash': dataHash,
      if (capturedAtUtc != null) 'captured_at_utc': capturedAtUtc,
      if (isLiveSnapshot != null) 'is_live_snapshot': isLiveSnapshot,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionSnapshotsTableCompanion copyWith(
      {Value<int>? sessionKey,
      Value<String>? dataType,
      Value<String>? payloadJson,
      Value<String>? dataHash,
      Value<DateTime>? capturedAtUtc,
      Value<bool>? isLiveSnapshot,
      Value<DateTime>? updatedAtUtc,
      Value<int>? rowid}) {
    return SessionSnapshotsTableCompanion(
      sessionKey: sessionKey ?? this.sessionKey,
      dataType: dataType ?? this.dataType,
      payloadJson: payloadJson ?? this.payloadJson,
      dataHash: dataHash ?? this.dataHash,
      capturedAtUtc: capturedAtUtc ?? this.capturedAtUtc,
      isLiveSnapshot: isLiveSnapshot ?? this.isLiveSnapshot,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionKey.present) {
      map['session_key'] = Variable<int>(sessionKey.value);
    }
    if (dataType.present) {
      map['data_type'] = Variable<String>(dataType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (dataHash.present) {
      map['data_hash'] = Variable<String>(dataHash.value);
    }
    if (capturedAtUtc.present) {
      map['captured_at_utc'] = Variable<DateTime>(capturedAtUtc.value);
    }
    if (isLiveSnapshot.present) {
      map['is_live_snapshot'] = Variable<bool>(isLiveSnapshot.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionSnapshotsTableCompanion(')
          ..write('sessionKey: $sessionKey, ')
          ..write('dataType: $dataType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('dataHash: $dataHash, ')
          ..write('capturedAtUtc: $capturedAtUtc, ')
          ..write('isLiveSnapshot: $isLiveSnapshot, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NewsArticlesTableTable extends NewsArticlesTable
    with TableInfo<$NewsArticlesTableTable, NewsArticlesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NewsArticlesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
      'body', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('General'));
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
      'author', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtUtcMeta =
      const VerificationMeta('createdAtUtc');
  @override
  late final GeneratedColumn<DateTime> createdAtUtc = GeneratedColumn<DateTime>(
      'created_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        summary,
        body,
        imageUrl,
        category,
        author,
        createdAtUtc,
        updatedAtUtc
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'news_articles';
  @override
  VerificationContext validateIntegrity(
      Insertable<NewsArticlesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
          _bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta,
          author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
          _createdAtUtcMeta,
          createdAtUtc.isAcceptableOrUnknown(
              data['created_at_utc']!, _createdAtUtcMeta));
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NewsArticlesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NewsArticlesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary'])!,
      body: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      author: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}author']),
      createdAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}created_at_utc'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $NewsArticlesTableTable createAlias(String alias) {
    return $NewsArticlesTableTable(attachedDatabase, alias);
  }
}

class NewsArticlesTableData extends DataClass
    implements Insertable<NewsArticlesTableData> {
  final String id;
  final String title;
  final String summary;
  final String body;
  final String? imageUrl;
  final String category;
  final String? author;
  final DateTime createdAtUtc;
  final DateTime updatedAtUtc;
  const NewsArticlesTableData(
      {required this.id,
      required this.title,
      required this.summary,
      required this.body,
      this.imageUrl,
      required this.category,
      this.author,
      required this.createdAtUtc,
      required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['summary'] = Variable<String>(summary);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  NewsArticlesTableCompanion toCompanion(bool nullToAbsent) {
    return NewsArticlesTableCompanion(
      id: Value(id),
      title: Value(title),
      summary: Value(summary),
      body: Value(body),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      category: Value(category),
      author:
          author == null && nullToAbsent ? const Value.absent() : Value(author),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory NewsArticlesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NewsArticlesTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      summary: serializer.fromJson<String>(json['summary']),
      body: serializer.fromJson<String>(json['body']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      category: serializer.fromJson<String>(json['category']),
      author: serializer.fromJson<String?>(json['author']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'summary': serializer.toJson<String>(summary),
      'body': serializer.toJson<String>(body),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'category': serializer.toJson<String>(category),
      'author': serializer.toJson<String?>(author),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  NewsArticlesTableData copyWith(
          {String? id,
          String? title,
          String? summary,
          String? body,
          Value<String?> imageUrl = const Value.absent(),
          String? category,
          Value<String?> author = const Value.absent(),
          DateTime? createdAtUtc,
          DateTime? updatedAtUtc}) =>
      NewsArticlesTableData(
        id: id ?? this.id,
        title: title ?? this.title,
        summary: summary ?? this.summary,
        body: body ?? this.body,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        category: category ?? this.category,
        author: author.present ? author.value : this.author,
        createdAtUtc: createdAtUtc ?? this.createdAtUtc,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  NewsArticlesTableData copyWithCompanion(NewsArticlesTableCompanion data) {
    return NewsArticlesTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      summary: data.summary.present ? data.summary.value : this.summary,
      body: data.body.present ? data.body.value : this.body,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      category: data.category.present ? data.category.value : this.category,
      author: data.author.present ? data.author.value : this.author,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NewsArticlesTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('author: $author, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, summary, body, imageUrl, category,
      author, createdAtUtc, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NewsArticlesTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.summary == this.summary &&
          other.body == this.body &&
          other.imageUrl == this.imageUrl &&
          other.category == this.category &&
          other.author == this.author &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class NewsArticlesTableCompanion
    extends UpdateCompanion<NewsArticlesTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> summary;
  final Value<String> body;
  final Value<String?> imageUrl;
  final Value<String> category;
  final Value<String?> author;
  final Value<DateTime> createdAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const NewsArticlesTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.category = const Value.absent(),
    this.author = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NewsArticlesTableCompanion.insert({
    required String id,
    required String title,
    this.summary = const Value.absent(),
    this.body = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.category = const Value.absent(),
    this.author = const Value.absent(),
    required DateTime createdAtUtc,
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        createdAtUtc = Value(createdAtUtc),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<NewsArticlesTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? summary,
    Expression<String>? body,
    Expression<String>? imageUrl,
    Expression<String>? category,
    Expression<String>? author,
    Expression<DateTime>? createdAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (summary != null) 'summary': summary,
      if (body != null) 'body': body,
      if (imageUrl != null) 'image_url': imageUrl,
      if (category != null) 'category': category,
      if (author != null) 'author': author,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NewsArticlesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? summary,
      Value<String>? body,
      Value<String?>? imageUrl,
      Value<String>? category,
      Value<String?>? author,
      Value<DateTime>? createdAtUtc,
      Value<DateTime>? updatedAtUtc,
      Value<int>? rowid}) {
    return NewsArticlesTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      body: body ?? this.body,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      author: author ?? this.author,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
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
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NewsArticlesTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('summary: $summary, ')
          ..write('body: $body, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('category: $category, ')
          ..write('author: $author, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTableTable extends SyncMetadataTable
    with TableInfo<$SyncMetadataTableTable, SyncMetadataTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta =
      const VerificationMeta('cacheKey');
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
      'cache_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
      'etag', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastModifiedMeta =
      const VerificationMeta('lastModified');
  @override
  late final GeneratedColumn<String> lastModified = GeneratedColumn<String>(
      'last_modified', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastAttemptUtcMeta =
      const VerificationMeta('lastAttemptUtc');
  @override
  late final GeneratedColumn<DateTime> lastAttemptUtc =
      GeneratedColumn<DateTime>('last_attempt_utc', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastSuccessUtcMeta =
      const VerificationMeta('lastSuccessUtc');
  @override
  late final GeneratedColumn<DateTime> lastSuccessUtc =
      GeneratedColumn<DateTime>('last_success_utc', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _consecutiveFailuresMeta =
      const VerificationMeta('consecutiveFailures');
  @override
  late final GeneratedColumn<int> consecutiveFailures = GeneratedColumn<int>(
      'consecutive_failures', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _nextAllowedAttemptUtcMeta =
      const VerificationMeta('nextAllowedAttemptUtc');
  @override
  late final GeneratedColumn<DateTime> nextAllowedAttemptUtc =
      GeneratedColumn<DateTime>('next_allowed_attempt_utc', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _payloadHashMeta =
      const VerificationMeta('payloadHash');
  @override
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
      'payload_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _seasonYearMeta =
      const VerificationMeta('seasonYear');
  @override
  late final GeneratedColumn<int> seasonYear = GeneratedColumn<int>(
      'season_year', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _recordCountMeta =
      const VerificationMeta('recordCount');
  @override
  late final GeneratedColumn<int> recordCount = GeneratedColumn<int>(
      'record_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        cacheKey,
        etag,
        lastModified,
        lastAttemptUtc,
        lastSuccessUtc,
        consecutiveFailures,
        nextAllowedAttemptUtc,
        lastError,
        payloadHash,
        seasonYear,
        recordCount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
      Insertable<SyncMetadataTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(_cacheKeyMeta,
          cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta));
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
          _etagMeta, etag.isAcceptableOrUnknown(data['etag']!, _etagMeta));
    }
    if (data.containsKey('last_modified')) {
      context.handle(
          _lastModifiedMeta,
          lastModified.isAcceptableOrUnknown(
              data['last_modified']!, _lastModifiedMeta));
    }
    if (data.containsKey('last_attempt_utc')) {
      context.handle(
          _lastAttemptUtcMeta,
          lastAttemptUtc.isAcceptableOrUnknown(
              data['last_attempt_utc']!, _lastAttemptUtcMeta));
    }
    if (data.containsKey('last_success_utc')) {
      context.handle(
          _lastSuccessUtcMeta,
          lastSuccessUtc.isAcceptableOrUnknown(
              data['last_success_utc']!, _lastSuccessUtcMeta));
    }
    if (data.containsKey('consecutive_failures')) {
      context.handle(
          _consecutiveFailuresMeta,
          consecutiveFailures.isAcceptableOrUnknown(
              data['consecutive_failures']!, _consecutiveFailuresMeta));
    }
    if (data.containsKey('next_allowed_attempt_utc')) {
      context.handle(
          _nextAllowedAttemptUtcMeta,
          nextAllowedAttemptUtc.isAcceptableOrUnknown(
              data['next_allowed_attempt_utc']!, _nextAllowedAttemptUtcMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
          _payloadHashMeta,
          payloadHash.isAcceptableOrUnknown(
              data['payload_hash']!, _payloadHashMeta));
    }
    if (data.containsKey('season_year')) {
      context.handle(
          _seasonYearMeta,
          seasonYear.isAcceptableOrUnknown(
              data['season_year']!, _seasonYearMeta));
    }
    if (data.containsKey('record_count')) {
      context.handle(
          _recordCountMeta,
          recordCount.isAcceptableOrUnknown(
              data['record_count']!, _recordCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  SyncMetadataTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataTableData(
      cacheKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cache_key'])!,
      etag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}etag']),
      lastModified: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_modified']),
      lastAttemptUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_attempt_utc']),
      lastSuccessUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_success_utc']),
      consecutiveFailures: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}consecutive_failures'])!,
      nextAllowedAttemptUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime,
          data['${effectivePrefix}next_allowed_attempt_utc']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      payloadHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_hash']),
      seasonYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}season_year']),
      recordCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}record_count'])!,
    );
  }

  @override
  $SyncMetadataTableTable createAlias(String alias) {
    return $SyncMetadataTableTable(attachedDatabase, alias);
  }
}

class SyncMetadataTableData extends DataClass
    implements Insertable<SyncMetadataTableData> {
  final String cacheKey;
  final String? etag;
  final String? lastModified;
  final DateTime? lastAttemptUtc;
  final DateTime? lastSuccessUtc;
  final int consecutiveFailures;
  final DateTime? nextAllowedAttemptUtc;
  final String? lastError;
  final String? payloadHash;
  final int? seasonYear;
  final int recordCount;
  const SyncMetadataTableData(
      {required this.cacheKey,
      this.etag,
      this.lastModified,
      this.lastAttemptUtc,
      this.lastSuccessUtc,
      required this.consecutiveFailures,
      this.nextAllowedAttemptUtc,
      this.lastError,
      this.payloadHash,
      this.seasonYear,
      required this.recordCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || lastModified != null) {
      map['last_modified'] = Variable<String>(lastModified);
    }
    if (!nullToAbsent || lastAttemptUtc != null) {
      map['last_attempt_utc'] = Variable<DateTime>(lastAttemptUtc);
    }
    if (!nullToAbsent || lastSuccessUtc != null) {
      map['last_success_utc'] = Variable<DateTime>(lastSuccessUtc);
    }
    map['consecutive_failures'] = Variable<int>(consecutiveFailures);
    if (!nullToAbsent || nextAllowedAttemptUtc != null) {
      map['next_allowed_attempt_utc'] =
          Variable<DateTime>(nextAllowedAttemptUtc);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || payloadHash != null) {
      map['payload_hash'] = Variable<String>(payloadHash);
    }
    if (!nullToAbsent || seasonYear != null) {
      map['season_year'] = Variable<int>(seasonYear);
    }
    map['record_count'] = Variable<int>(recordCount);
    return map;
  }

  SyncMetadataTableCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataTableCompanion(
      cacheKey: Value(cacheKey),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      lastModified: lastModified == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModified),
      lastAttemptUtc: lastAttemptUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptUtc),
      lastSuccessUtc: lastSuccessUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessUtc),
      consecutiveFailures: Value(consecutiveFailures),
      nextAllowedAttemptUtc: nextAllowedAttemptUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAllowedAttemptUtc),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      payloadHash: payloadHash == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadHash),
      seasonYear: seasonYear == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonYear),
      recordCount: Value(recordCount),
    );
  }

  factory SyncMetadataTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataTableData(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      etag: serializer.fromJson<String?>(json['etag']),
      lastModified: serializer.fromJson<String?>(json['lastModified']),
      lastAttemptUtc: serializer.fromJson<DateTime?>(json['lastAttemptUtc']),
      lastSuccessUtc: serializer.fromJson<DateTime?>(json['lastSuccessUtc']),
      consecutiveFailures:
          serializer.fromJson<int>(json['consecutiveFailures']),
      nextAllowedAttemptUtc:
          serializer.fromJson<DateTime?>(json['nextAllowedAttemptUtc']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      payloadHash: serializer.fromJson<String?>(json['payloadHash']),
      seasonYear: serializer.fromJson<int?>(json['seasonYear']),
      recordCount: serializer.fromJson<int>(json['recordCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'etag': serializer.toJson<String?>(etag),
      'lastModified': serializer.toJson<String?>(lastModified),
      'lastAttemptUtc': serializer.toJson<DateTime?>(lastAttemptUtc),
      'lastSuccessUtc': serializer.toJson<DateTime?>(lastSuccessUtc),
      'consecutiveFailures': serializer.toJson<int>(consecutiveFailures),
      'nextAllowedAttemptUtc':
          serializer.toJson<DateTime?>(nextAllowedAttemptUtc),
      'lastError': serializer.toJson<String?>(lastError),
      'payloadHash': serializer.toJson<String?>(payloadHash),
      'seasonYear': serializer.toJson<int?>(seasonYear),
      'recordCount': serializer.toJson<int>(recordCount),
    };
  }

  SyncMetadataTableData copyWith(
          {String? cacheKey,
          Value<String?> etag = const Value.absent(),
          Value<String?> lastModified = const Value.absent(),
          Value<DateTime?> lastAttemptUtc = const Value.absent(),
          Value<DateTime?> lastSuccessUtc = const Value.absent(),
          int? consecutiveFailures,
          Value<DateTime?> nextAllowedAttemptUtc = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          Value<String?> payloadHash = const Value.absent(),
          Value<int?> seasonYear = const Value.absent(),
          int? recordCount}) =>
      SyncMetadataTableData(
        cacheKey: cacheKey ?? this.cacheKey,
        etag: etag.present ? etag.value : this.etag,
        lastModified:
            lastModified.present ? lastModified.value : this.lastModified,
        lastAttemptUtc:
            lastAttemptUtc.present ? lastAttemptUtc.value : this.lastAttemptUtc,
        lastSuccessUtc:
            lastSuccessUtc.present ? lastSuccessUtc.value : this.lastSuccessUtc,
        consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
        nextAllowedAttemptUtc: nextAllowedAttemptUtc.present
            ? nextAllowedAttemptUtc.value
            : this.nextAllowedAttemptUtc,
        lastError: lastError.present ? lastError.value : this.lastError,
        payloadHash: payloadHash.present ? payloadHash.value : this.payloadHash,
        seasonYear: seasonYear.present ? seasonYear.value : this.seasonYear,
        recordCount: recordCount ?? this.recordCount,
      );
  SyncMetadataTableData copyWithCompanion(SyncMetadataTableCompanion data) {
    return SyncMetadataTableData(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      etag: data.etag.present ? data.etag.value : this.etag,
      lastModified: data.lastModified.present
          ? data.lastModified.value
          : this.lastModified,
      lastAttemptUtc: data.lastAttemptUtc.present
          ? data.lastAttemptUtc.value
          : this.lastAttemptUtc,
      lastSuccessUtc: data.lastSuccessUtc.present
          ? data.lastSuccessUtc.value
          : this.lastSuccessUtc,
      consecutiveFailures: data.consecutiveFailures.present
          ? data.consecutiveFailures.value
          : this.consecutiveFailures,
      nextAllowedAttemptUtc: data.nextAllowedAttemptUtc.present
          ? data.nextAllowedAttemptUtc.value
          : this.nextAllowedAttemptUtc,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      payloadHash:
          data.payloadHash.present ? data.payloadHash.value : this.payloadHash,
      seasonYear:
          data.seasonYear.present ? data.seasonYear.value : this.seasonYear,
      recordCount:
          data.recordCount.present ? data.recordCount.value : this.recordCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataTableData(')
          ..write('cacheKey: $cacheKey, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('lastAttemptUtc: $lastAttemptUtc, ')
          ..write('lastSuccessUtc: $lastSuccessUtc, ')
          ..write('consecutiveFailures: $consecutiveFailures, ')
          ..write('nextAllowedAttemptUtc: $nextAllowedAttemptUtc, ')
          ..write('lastError: $lastError, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('recordCount: $recordCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      cacheKey,
      etag,
      lastModified,
      lastAttemptUtc,
      lastSuccessUtc,
      consecutiveFailures,
      nextAllowedAttemptUtc,
      lastError,
      payloadHash,
      seasonYear,
      recordCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataTableData &&
          other.cacheKey == this.cacheKey &&
          other.etag == this.etag &&
          other.lastModified == this.lastModified &&
          other.lastAttemptUtc == this.lastAttemptUtc &&
          other.lastSuccessUtc == this.lastSuccessUtc &&
          other.consecutiveFailures == this.consecutiveFailures &&
          other.nextAllowedAttemptUtc == this.nextAllowedAttemptUtc &&
          other.lastError == this.lastError &&
          other.payloadHash == this.payloadHash &&
          other.seasonYear == this.seasonYear &&
          other.recordCount == this.recordCount);
}

class SyncMetadataTableCompanion
    extends UpdateCompanion<SyncMetadataTableData> {
  final Value<String> cacheKey;
  final Value<String?> etag;
  final Value<String?> lastModified;
  final Value<DateTime?> lastAttemptUtc;
  final Value<DateTime?> lastSuccessUtc;
  final Value<int> consecutiveFailures;
  final Value<DateTime?> nextAllowedAttemptUtc;
  final Value<String?> lastError;
  final Value<String?> payloadHash;
  final Value<int?> seasonYear;
  final Value<int> recordCount;
  final Value<int> rowid;
  const SyncMetadataTableCompanion({
    this.cacheKey = const Value.absent(),
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.lastAttemptUtc = const Value.absent(),
    this.lastSuccessUtc = const Value.absent(),
    this.consecutiveFailures = const Value.absent(),
    this.nextAllowedAttemptUtc = const Value.absent(),
    this.lastError = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataTableCompanion.insert({
    required String cacheKey,
    this.etag = const Value.absent(),
    this.lastModified = const Value.absent(),
    this.lastAttemptUtc = const Value.absent(),
    this.lastSuccessUtc = const Value.absent(),
    this.consecutiveFailures = const Value.absent(),
    this.nextAllowedAttemptUtc = const Value.absent(),
    this.lastError = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.seasonYear = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey);
  static Insertable<SyncMetadataTableData> custom({
    Expression<String>? cacheKey,
    Expression<String>? etag,
    Expression<String>? lastModified,
    Expression<DateTime>? lastAttemptUtc,
    Expression<DateTime>? lastSuccessUtc,
    Expression<int>? consecutiveFailures,
    Expression<DateTime>? nextAllowedAttemptUtc,
    Expression<String>? lastError,
    Expression<String>? payloadHash,
    Expression<int>? seasonYear,
    Expression<int>? recordCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (etag != null) 'etag': etag,
      if (lastModified != null) 'last_modified': lastModified,
      if (lastAttemptUtc != null) 'last_attempt_utc': lastAttemptUtc,
      if (lastSuccessUtc != null) 'last_success_utc': lastSuccessUtc,
      if (consecutiveFailures != null)
        'consecutive_failures': consecutiveFailures,
      if (nextAllowedAttemptUtc != null)
        'next_allowed_attempt_utc': nextAllowedAttemptUtc,
      if (lastError != null) 'last_error': lastError,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (seasonYear != null) 'season_year': seasonYear,
      if (recordCount != null) 'record_count': recordCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataTableCompanion copyWith(
      {Value<String>? cacheKey,
      Value<String?>? etag,
      Value<String?>? lastModified,
      Value<DateTime?>? lastAttemptUtc,
      Value<DateTime?>? lastSuccessUtc,
      Value<int>? consecutiveFailures,
      Value<DateTime?>? nextAllowedAttemptUtc,
      Value<String?>? lastError,
      Value<String?>? payloadHash,
      Value<int?>? seasonYear,
      Value<int>? recordCount,
      Value<int>? rowid}) {
    return SyncMetadataTableCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      etag: etag ?? this.etag,
      lastModified: lastModified ?? this.lastModified,
      lastAttemptUtc: lastAttemptUtc ?? this.lastAttemptUtc,
      lastSuccessUtc: lastSuccessUtc ?? this.lastSuccessUtc,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      nextAllowedAttemptUtc:
          nextAllowedAttemptUtc ?? this.nextAllowedAttemptUtc,
      lastError: lastError ?? this.lastError,
      payloadHash: payloadHash ?? this.payloadHash,
      seasonYear: seasonYear ?? this.seasonYear,
      recordCount: recordCount ?? this.recordCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (lastModified.present) {
      map['last_modified'] = Variable<String>(lastModified.value);
    }
    if (lastAttemptUtc.present) {
      map['last_attempt_utc'] = Variable<DateTime>(lastAttemptUtc.value);
    }
    if (lastSuccessUtc.present) {
      map['last_success_utc'] = Variable<DateTime>(lastSuccessUtc.value);
    }
    if (consecutiveFailures.present) {
      map['consecutive_failures'] = Variable<int>(consecutiveFailures.value);
    }
    if (nextAllowedAttemptUtc.present) {
      map['next_allowed_attempt_utc'] =
          Variable<DateTime>(nextAllowedAttemptUtc.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (seasonYear.present) {
      map['season_year'] = Variable<int>(seasonYear.value);
    }
    if (recordCount.present) {
      map['record_count'] = Variable<int>(recordCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataTableCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('etag: $etag, ')
          ..write('lastModified: $lastModified, ')
          ..write('lastAttemptUtc: $lastAttemptUtc, ')
          ..write('lastSuccessUtc: $lastSuccessUtc, ')
          ..write('consecutiveFailures: $consecutiveFailures, ')
          ..write('nextAllowedAttemptUtc: $nextAllowedAttemptUtc, ')
          ..write('lastError: $lastError, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('seasonYear: $seasonYear, ')
          ..write('recordCount: $recordCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppStateTableTable extends AppStateTable
    with TableInfo<$AppStateTableTable, AppStateTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStateTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _updatedAtUtcMeta =
      const VerificationMeta('updatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
      'updated_at_utc', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_state';
  @override
  VerificationContext validateIntegrity(Insertable<AppStateTableData> instance,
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
    if (data.containsKey('updated_at_utc')) {
      context.handle(
          _updatedAtUtcMeta,
          updatedAtUtc.isAcceptableOrUnknown(
              data['updated_at_utc']!, _updatedAtUtcMeta));
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppStateTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppStateTableData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}updated_at_utc'])!,
    );
  }

  @override
  $AppStateTableTable createAlias(String alias) {
    return $AppStateTableTable(attachedDatabase, alias);
  }
}

class AppStateTableData extends DataClass
    implements Insertable<AppStateTableData> {
  final String key;
  final String value;
  final DateTime updatedAtUtc;
  const AppStateTableData(
      {required this.key, required this.value, required this.updatedAtUtc});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  AppStateTableCompanion toCompanion(bool nullToAbsent) {
    return AppStateTableCompanion(
      key: Value(key),
      value: Value(value),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory AppStateTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppStateTableData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  AppStateTableData copyWith(
          {String? key, String? value, DateTime? updatedAtUtc}) =>
      AppStateTableData(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  AppStateTableData copyWithCompanion(AppStateTableCompanion data) {
    return AppStateTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppStateTableData(')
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
      (other is AppStateTableData &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class AppStateTableCompanion extends UpdateCompanion<AppStateTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const AppStateTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppStateTableCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value),
        updatedAtUtc = Value(updatedAtUtc);
  static Insertable<AppStateTableData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppStateTableCompanion copyWith(
      {Value<String>? key,
      Value<String>? value,
      Value<DateTime>? updatedAtUtc,
      Value<int>? rowid}) {
    return AppStateTableCompanion(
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
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStateTableCompanion(')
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
  late final $MeetingsTableTable meetingsTable = $MeetingsTableTable(this);
  late final $SessionsTableTable sessionsTable = $SessionsTableTable(this);
  late final $DriversTableTable driversTable = $DriversTableTable(this);
  late final $DriverStandingsTableTable driverStandingsTable =
      $DriverStandingsTableTable(this);
  late final $ConstructorStandingsTableTable constructorStandingsTable =
      $ConstructorStandingsTableTable(this);
  late final $SessionSnapshotsTableTable sessionSnapshotsTable =
      $SessionSnapshotsTableTable(this);
  late final $NewsArticlesTableTable newsArticlesTable =
      $NewsArticlesTableTable(this);
  late final $SyncMetadataTableTable syncMetadataTable =
      $SyncMetadataTableTable(this);
  late final $AppStateTableTable appStateTable = $AppStateTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        meetingsTable,
        sessionsTable,
        driversTable,
        driverStandingsTable,
        constructorStandingsTable,
        sessionSnapshotsTable,
        newsArticlesTable,
        syncMetadataTable,
        appStateTable
      ];
}

typedef $$MeetingsTableTableCreateCompanionBuilder = MeetingsTableCompanion
    Function({
  Value<int> meetingKey,
  required int year,
  required String meetingName,
  Value<String> officialName,
  Value<String> circuitShortName,
  Value<String> location,
  Value<String> countryName,
  Value<String> countryCode,
  Value<DateTime?> dateStartUtc,
  Value<DateTime?> dateEndUtc,
  Value<bool> isCancelled,
  Value<bool> isSeedData,
  required DateTime updatedAtUtc,
});
typedef $$MeetingsTableTableUpdateCompanionBuilder = MeetingsTableCompanion
    Function({
  Value<int> meetingKey,
  Value<int> year,
  Value<String> meetingName,
  Value<String> officialName,
  Value<String> circuitShortName,
  Value<String> location,
  Value<String> countryName,
  Value<String> countryCode,
  Value<DateTime?> dateStartUtc,
  Value<DateTime?> dateEndUtc,
  Value<bool> isCancelled,
  Value<bool> isSeedData,
  Value<DateTime> updatedAtUtc,
});

class $$MeetingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MeetingsTableTable> {
  $$MeetingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get meetingName => $composableBuilder(
      column: $table.meetingName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get officialName => $composableBuilder(
      column: $table.officialName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get location => $composableBuilder(
      column: $table.location, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$MeetingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MeetingsTableTable> {
  $$MeetingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get meetingName => $composableBuilder(
      column: $table.meetingName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get officialName => $composableBuilder(
      column: $table.officialName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get location => $composableBuilder(
      column: $table.location, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$MeetingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeetingsTableTable> {
  $$MeetingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get meetingName => $composableBuilder(
      column: $table.meetingName, builder: (column) => column);

  GeneratedColumn<String> get officialName => $composableBuilder(
      column: $table.officialName, builder: (column) => column);

  GeneratedColumn<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => column);

  GeneratedColumn<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => column);

  GeneratedColumn<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$MeetingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MeetingsTableTable,
    MeetingsTableData,
    $$MeetingsTableTableFilterComposer,
    $$MeetingsTableTableOrderingComposer,
    $$MeetingsTableTableAnnotationComposer,
    $$MeetingsTableTableCreateCompanionBuilder,
    $$MeetingsTableTableUpdateCompanionBuilder,
    (
      MeetingsTableData,
      BaseReferences<_$AppDatabase, $MeetingsTableTable, MeetingsTableData>
    ),
    MeetingsTableData,
    PrefetchHooks Function()> {
  $$MeetingsTableTableTableManager(_$AppDatabase db, $MeetingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeetingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeetingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeetingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> meetingKey = const Value.absent(),
            Value<int> year = const Value.absent(),
            Value<String> meetingName = const Value.absent(),
            Value<String> officialName = const Value.absent(),
            Value<String> circuitShortName = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> countryName = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<DateTime?> dateStartUtc = const Value.absent(),
            Value<DateTime?> dateEndUtc = const Value.absent(),
            Value<bool> isCancelled = const Value.absent(),
            Value<bool> isSeedData = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
          }) =>
              MeetingsTableCompanion(
            meetingKey: meetingKey,
            year: year,
            meetingName: meetingName,
            officialName: officialName,
            circuitShortName: circuitShortName,
            location: location,
            countryName: countryName,
            countryCode: countryCode,
            dateStartUtc: dateStartUtc,
            dateEndUtc: dateEndUtc,
            isCancelled: isCancelled,
            isSeedData: isSeedData,
            updatedAtUtc: updatedAtUtc,
          ),
          createCompanionCallback: ({
            Value<int> meetingKey = const Value.absent(),
            required int year,
            required String meetingName,
            Value<String> officialName = const Value.absent(),
            Value<String> circuitShortName = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> countryName = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<DateTime?> dateStartUtc = const Value.absent(),
            Value<DateTime?> dateEndUtc = const Value.absent(),
            Value<bool> isCancelled = const Value.absent(),
            Value<bool> isSeedData = const Value.absent(),
            required DateTime updatedAtUtc,
          }) =>
              MeetingsTableCompanion.insert(
            meetingKey: meetingKey,
            year: year,
            meetingName: meetingName,
            officialName: officialName,
            circuitShortName: circuitShortName,
            location: location,
            countryName: countryName,
            countryCode: countryCode,
            dateStartUtc: dateStartUtc,
            dateEndUtc: dateEndUtc,
            isCancelled: isCancelled,
            isSeedData: isSeedData,
            updatedAtUtc: updatedAtUtc,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MeetingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MeetingsTableTable,
    MeetingsTableData,
    $$MeetingsTableTableFilterComposer,
    $$MeetingsTableTableOrderingComposer,
    $$MeetingsTableTableAnnotationComposer,
    $$MeetingsTableTableCreateCompanionBuilder,
    $$MeetingsTableTableUpdateCompanionBuilder,
    (
      MeetingsTableData,
      BaseReferences<_$AppDatabase, $MeetingsTableTable, MeetingsTableData>
    ),
    MeetingsTableData,
    PrefetchHooks Function()>;
typedef $$SessionsTableTableCreateCompanionBuilder = SessionsTableCompanion
    Function({
  Value<int> sessionKey,
  required int meetingKey,
  required int year,
  required String sessionName,
  Value<String> sessionType,
  Value<String> location,
  Value<String> countryName,
  Value<String> countryCode,
  Value<String> circuitShortName,
  Value<DateTime?> dateStartUtc,
  Value<DateTime?> dateEndUtc,
  Value<bool> isCancelled,
  Value<bool> isOfficialComplete,
  Value<bool> isSeedData,
  required DateTime updatedAtUtc,
});
typedef $$SessionsTableTableUpdateCompanionBuilder = SessionsTableCompanion
    Function({
  Value<int> sessionKey,
  Value<int> meetingKey,
  Value<int> year,
  Value<String> sessionName,
  Value<String> sessionType,
  Value<String> location,
  Value<String> countryName,
  Value<String> countryCode,
  Value<String> circuitShortName,
  Value<DateTime?> dateStartUtc,
  Value<DateTime?> dateEndUtc,
  Value<bool> isCancelled,
  Value<bool> isOfficialComplete,
  Value<bool> isSeedData,
  Value<DateTime> updatedAtUtc,
});

class $$SessionsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionName => $composableBuilder(
      column: $table.sessionName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sessionType => $composableBuilder(
      column: $table.sessionType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get location => $composableBuilder(
      column: $table.location, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOfficialComplete => $composableBuilder(
      column: $table.isOfficialComplete,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$SessionsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionName => $composableBuilder(
      column: $table.sessionName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sessionType => $composableBuilder(
      column: $table.sessionType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get location => $composableBuilder(
      column: $table.location, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOfficialComplete => $composableBuilder(
      column: $table.isOfficialComplete,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$SessionsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTableTable> {
  $$SessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => column);

  GeneratedColumn<int> get meetingKey => $composableBuilder(
      column: $table.meetingKey, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get sessionName => $composableBuilder(
      column: $table.sessionName, builder: (column) => column);

  GeneratedColumn<String> get sessionType => $composableBuilder(
      column: $table.sessionType, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get countryName => $composableBuilder(
      column: $table.countryName, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get circuitShortName => $composableBuilder(
      column: $table.circuitShortName, builder: (column) => column);

  GeneratedColumn<DateTime> get dateStartUtc => $composableBuilder(
      column: $table.dateStartUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get dateEndUtc => $composableBuilder(
      column: $table.dateEndUtc, builder: (column) => column);

  GeneratedColumn<bool> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => column);

  GeneratedColumn<bool> get isOfficialComplete => $composableBuilder(
      column: $table.isOfficialComplete, builder: (column) => column);

  GeneratedColumn<bool> get isSeedData => $composableBuilder(
      column: $table.isSeedData, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$SessionsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionsTableTable,
    SessionsTableData,
    $$SessionsTableTableFilterComposer,
    $$SessionsTableTableOrderingComposer,
    $$SessionsTableTableAnnotationComposer,
    $$SessionsTableTableCreateCompanionBuilder,
    $$SessionsTableTableUpdateCompanionBuilder,
    (
      SessionsTableData,
      BaseReferences<_$AppDatabase, $SessionsTableTable, SessionsTableData>
    ),
    SessionsTableData,
    PrefetchHooks Function()> {
  $$SessionsTableTableTableManager(_$AppDatabase db, $SessionsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> sessionKey = const Value.absent(),
            Value<int> meetingKey = const Value.absent(),
            Value<int> year = const Value.absent(),
            Value<String> sessionName = const Value.absent(),
            Value<String> sessionType = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> countryName = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<String> circuitShortName = const Value.absent(),
            Value<DateTime?> dateStartUtc = const Value.absent(),
            Value<DateTime?> dateEndUtc = const Value.absent(),
            Value<bool> isCancelled = const Value.absent(),
            Value<bool> isOfficialComplete = const Value.absent(),
            Value<bool> isSeedData = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
          }) =>
              SessionsTableCompanion(
            sessionKey: sessionKey,
            meetingKey: meetingKey,
            year: year,
            sessionName: sessionName,
            sessionType: sessionType,
            location: location,
            countryName: countryName,
            countryCode: countryCode,
            circuitShortName: circuitShortName,
            dateStartUtc: dateStartUtc,
            dateEndUtc: dateEndUtc,
            isCancelled: isCancelled,
            isOfficialComplete: isOfficialComplete,
            isSeedData: isSeedData,
            updatedAtUtc: updatedAtUtc,
          ),
          createCompanionCallback: ({
            Value<int> sessionKey = const Value.absent(),
            required int meetingKey,
            required int year,
            required String sessionName,
            Value<String> sessionType = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> countryName = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<String> circuitShortName = const Value.absent(),
            Value<DateTime?> dateStartUtc = const Value.absent(),
            Value<DateTime?> dateEndUtc = const Value.absent(),
            Value<bool> isCancelled = const Value.absent(),
            Value<bool> isOfficialComplete = const Value.absent(),
            Value<bool> isSeedData = const Value.absent(),
            required DateTime updatedAtUtc,
          }) =>
              SessionsTableCompanion.insert(
            sessionKey: sessionKey,
            meetingKey: meetingKey,
            year: year,
            sessionName: sessionName,
            sessionType: sessionType,
            location: location,
            countryName: countryName,
            countryCode: countryCode,
            circuitShortName: circuitShortName,
            dateStartUtc: dateStartUtc,
            dateEndUtc: dateEndUtc,
            isCancelled: isCancelled,
            isOfficialComplete: isOfficialComplete,
            isSeedData: isSeedData,
            updatedAtUtc: updatedAtUtc,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionsTableTable,
    SessionsTableData,
    $$SessionsTableTableFilterComposer,
    $$SessionsTableTableOrderingComposer,
    $$SessionsTableTableAnnotationComposer,
    $$SessionsTableTableCreateCompanionBuilder,
    $$SessionsTableTableUpdateCompanionBuilder,
    (
      SessionsTableData,
      BaseReferences<_$AppDatabase, $SessionsTableTable, SessionsTableData>
    ),
    SessionsTableData,
    PrefetchHooks Function()>;
typedef $$DriversTableTableCreateCompanionBuilder = DriversTableCompanion
    Function({
  Value<int> driverNumber,
  required int seasonYear,
  Value<String> broadcastName,
  required String fullName,
  Value<String> nameAcronym,
  Value<String> teamName,
  Value<String> teamColour,
  Value<String> firstName,
  Value<String> lastName,
  Value<String?> headshotUrl,
  Value<String> countryCode,
  required DateTime updatedAtUtc,
});
typedef $$DriversTableTableUpdateCompanionBuilder = DriversTableCompanion
    Function({
  Value<int> driverNumber,
  Value<int> seasonYear,
  Value<String> broadcastName,
  Value<String> fullName,
  Value<String> nameAcronym,
  Value<String> teamName,
  Value<String> teamColour,
  Value<String> firstName,
  Value<String> lastName,
  Value<String?> headshotUrl,
  Value<String> countryCode,
  Value<DateTime> updatedAtUtc,
});

class $$DriversTableTableFilterComposer
    extends Composer<_$AppDatabase, $DriversTableTable> {
  $$DriversTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get driverNumber => $composableBuilder(
      column: $table.driverNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get broadcastName => $composableBuilder(
      column: $table.broadcastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameAcronym => $composableBuilder(
      column: $table.nameAcronym, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teamName => $composableBuilder(
      column: $table.teamName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get teamColour => $composableBuilder(
      column: $table.teamColour, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get headshotUrl => $composableBuilder(
      column: $table.headshotUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$DriversTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DriversTableTable> {
  $$DriversTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get driverNumber => $composableBuilder(
      column: $table.driverNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get broadcastName => $composableBuilder(
      column: $table.broadcastName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fullName => $composableBuilder(
      column: $table.fullName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameAcronym => $composableBuilder(
      column: $table.nameAcronym, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teamName => $composableBuilder(
      column: $table.teamName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get teamColour => $composableBuilder(
      column: $table.teamColour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get headshotUrl => $composableBuilder(
      column: $table.headshotUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$DriversTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DriversTableTable> {
  $$DriversTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get driverNumber => $composableBuilder(
      column: $table.driverNumber, builder: (column) => column);

  GeneratedColumn<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => column);

  GeneratedColumn<String> get broadcastName => $composableBuilder(
      column: $table.broadcastName, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get nameAcronym => $composableBuilder(
      column: $table.nameAcronym, builder: (column) => column);

  GeneratedColumn<String> get teamName =>
      $composableBuilder(column: $table.teamName, builder: (column) => column);

  GeneratedColumn<String> get teamColour => $composableBuilder(
      column: $table.teamColour, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get headshotUrl => $composableBuilder(
      column: $table.headshotUrl, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$DriversTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DriversTableTable,
    DriversTableData,
    $$DriversTableTableFilterComposer,
    $$DriversTableTableOrderingComposer,
    $$DriversTableTableAnnotationComposer,
    $$DriversTableTableCreateCompanionBuilder,
    $$DriversTableTableUpdateCompanionBuilder,
    (
      DriversTableData,
      BaseReferences<_$AppDatabase, $DriversTableTable, DriversTableData>
    ),
    DriversTableData,
    PrefetchHooks Function()> {
  $$DriversTableTableTableManager(_$AppDatabase db, $DriversTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DriversTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DriversTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DriversTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> driverNumber = const Value.absent(),
            Value<int> seasonYear = const Value.absent(),
            Value<String> broadcastName = const Value.absent(),
            Value<String> fullName = const Value.absent(),
            Value<String> nameAcronym = const Value.absent(),
            Value<String> teamName = const Value.absent(),
            Value<String> teamColour = const Value.absent(),
            Value<String> firstName = const Value.absent(),
            Value<String> lastName = const Value.absent(),
            Value<String?> headshotUrl = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
          }) =>
              DriversTableCompanion(
            driverNumber: driverNumber,
            seasonYear: seasonYear,
            broadcastName: broadcastName,
            fullName: fullName,
            nameAcronym: nameAcronym,
            teamName: teamName,
            teamColour: teamColour,
            firstName: firstName,
            lastName: lastName,
            headshotUrl: headshotUrl,
            countryCode: countryCode,
            updatedAtUtc: updatedAtUtc,
          ),
          createCompanionCallback: ({
            Value<int> driverNumber = const Value.absent(),
            required int seasonYear,
            Value<String> broadcastName = const Value.absent(),
            required String fullName,
            Value<String> nameAcronym = const Value.absent(),
            Value<String> teamName = const Value.absent(),
            Value<String> teamColour = const Value.absent(),
            Value<String> firstName = const Value.absent(),
            Value<String> lastName = const Value.absent(),
            Value<String?> headshotUrl = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            required DateTime updatedAtUtc,
          }) =>
              DriversTableCompanion.insert(
            driverNumber: driverNumber,
            seasonYear: seasonYear,
            broadcastName: broadcastName,
            fullName: fullName,
            nameAcronym: nameAcronym,
            teamName: teamName,
            teamColour: teamColour,
            firstName: firstName,
            lastName: lastName,
            headshotUrl: headshotUrl,
            countryCode: countryCode,
            updatedAtUtc: updatedAtUtc,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DriversTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DriversTableTable,
    DriversTableData,
    $$DriversTableTableFilterComposer,
    $$DriversTableTableOrderingComposer,
    $$DriversTableTableAnnotationComposer,
    $$DriversTableTableCreateCompanionBuilder,
    $$DriversTableTableUpdateCompanionBuilder,
    (
      DriversTableData,
      BaseReferences<_$AppDatabase, $DriversTableTable, DriversTableData>
    ),
    DriversTableData,
    PrefetchHooks Function()>;
typedef $$DriverStandingsTableTableCreateCompanionBuilder
    = DriverStandingsTableCompanion Function({
  required int seasonYear,
  required String permanentNumber,
  required String position,
  required String points,
  Value<String> wins,
  Value<String> driverId,
  Value<String> givenName,
  Value<String> familyName,
  Value<String> nationality,
  Value<String> constructorId,
  Value<String> constructorName,
  Value<bool> isOfficial,
  required DateTime updatedAtUtc,
  Value<int> rowid,
});
typedef $$DriverStandingsTableTableUpdateCompanionBuilder
    = DriverStandingsTableCompanion Function({
  Value<int> seasonYear,
  Value<String> permanentNumber,
  Value<String> position,
  Value<String> points,
  Value<String> wins,
  Value<String> driverId,
  Value<String> givenName,
  Value<String> familyName,
  Value<String> nationality,
  Value<String> constructorId,
  Value<String> constructorName,
  Value<bool> isOfficial,
  Value<DateTime> updatedAtUtc,
  Value<int> rowid,
});

class $$DriverStandingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DriverStandingsTableTable> {
  $$DriverStandingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get permanentNumber => $composableBuilder(
      column: $table.permanentNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wins => $composableBuilder(
      column: $table.wins, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get driverId => $composableBuilder(
      column: $table.driverId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get givenName => $composableBuilder(
      column: $table.givenName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get constructorId => $composableBuilder(
      column: $table.constructorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get constructorName => $composableBuilder(
      column: $table.constructorName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$DriverStandingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DriverStandingsTableTable> {
  $$DriverStandingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get permanentNumber => $composableBuilder(
      column: $table.permanentNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wins => $composableBuilder(
      column: $table.wins, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get driverId => $composableBuilder(
      column: $table.driverId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get givenName => $composableBuilder(
      column: $table.givenName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get constructorId => $composableBuilder(
      column: $table.constructorId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get constructorName => $composableBuilder(
      column: $table.constructorName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$DriverStandingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DriverStandingsTableTable> {
  $$DriverStandingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => column);

  GeneratedColumn<String> get permanentNumber => $composableBuilder(
      column: $table.permanentNumber, builder: (column) => column);

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get wins =>
      $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<String> get driverId =>
      $composableBuilder(column: $table.driverId, builder: (column) => column);

  GeneratedColumn<String> get givenName =>
      $composableBuilder(column: $table.givenName, builder: (column) => column);

  GeneratedColumn<String> get familyName => $composableBuilder(
      column: $table.familyName, builder: (column) => column);

  GeneratedColumn<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => column);

  GeneratedColumn<String> get constructorId => $composableBuilder(
      column: $table.constructorId, builder: (column) => column);

  GeneratedColumn<String> get constructorName => $composableBuilder(
      column: $table.constructorName, builder: (column) => column);

  GeneratedColumn<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$DriverStandingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DriverStandingsTableTable,
    DriverStandingsTableData,
    $$DriverStandingsTableTableFilterComposer,
    $$DriverStandingsTableTableOrderingComposer,
    $$DriverStandingsTableTableAnnotationComposer,
    $$DriverStandingsTableTableCreateCompanionBuilder,
    $$DriverStandingsTableTableUpdateCompanionBuilder,
    (
      DriverStandingsTableData,
      BaseReferences<_$AppDatabase, $DriverStandingsTableTable,
          DriverStandingsTableData>
    ),
    DriverStandingsTableData,
    PrefetchHooks Function()> {
  $$DriverStandingsTableTableTableManager(
      _$AppDatabase db, $DriverStandingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DriverStandingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DriverStandingsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DriverStandingsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seasonYear = const Value.absent(),
            Value<String> permanentNumber = const Value.absent(),
            Value<String> position = const Value.absent(),
            Value<String> points = const Value.absent(),
            Value<String> wins = const Value.absent(),
            Value<String> driverId = const Value.absent(),
            Value<String> givenName = const Value.absent(),
            Value<String> familyName = const Value.absent(),
            Value<String> nationality = const Value.absent(),
            Value<String> constructorId = const Value.absent(),
            Value<String> constructorName = const Value.absent(),
            Value<bool> isOfficial = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DriverStandingsTableCompanion(
            seasonYear: seasonYear,
            permanentNumber: permanentNumber,
            position: position,
            points: points,
            wins: wins,
            driverId: driverId,
            givenName: givenName,
            familyName: familyName,
            nationality: nationality,
            constructorId: constructorId,
            constructorName: constructorName,
            isOfficial: isOfficial,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int seasonYear,
            required String permanentNumber,
            required String position,
            required String points,
            Value<String> wins = const Value.absent(),
            Value<String> driverId = const Value.absent(),
            Value<String> givenName = const Value.absent(),
            Value<String> familyName = const Value.absent(),
            Value<String> nationality = const Value.absent(),
            Value<String> constructorId = const Value.absent(),
            Value<String> constructorName = const Value.absent(),
            Value<bool> isOfficial = const Value.absent(),
            required DateTime updatedAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              DriverStandingsTableCompanion.insert(
            seasonYear: seasonYear,
            permanentNumber: permanentNumber,
            position: position,
            points: points,
            wins: wins,
            driverId: driverId,
            givenName: givenName,
            familyName: familyName,
            nationality: nationality,
            constructorId: constructorId,
            constructorName: constructorName,
            isOfficial: isOfficial,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DriverStandingsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $DriverStandingsTableTable,
        DriverStandingsTableData,
        $$DriverStandingsTableTableFilterComposer,
        $$DriverStandingsTableTableOrderingComposer,
        $$DriverStandingsTableTableAnnotationComposer,
        $$DriverStandingsTableTableCreateCompanionBuilder,
        $$DriverStandingsTableTableUpdateCompanionBuilder,
        (
          DriverStandingsTableData,
          BaseReferences<_$AppDatabase, $DriverStandingsTableTable,
              DriverStandingsTableData>
        ),
        DriverStandingsTableData,
        PrefetchHooks Function()>;
typedef $$ConstructorStandingsTableTableCreateCompanionBuilder
    = ConstructorStandingsTableCompanion Function({
  required int seasonYear,
  required String constructorId,
  required String position,
  required String points,
  Value<String> wins,
  required String name,
  Value<String> nationality,
  Value<bool> isOfficial,
  required DateTime updatedAtUtc,
  Value<int> rowid,
});
typedef $$ConstructorStandingsTableTableUpdateCompanionBuilder
    = ConstructorStandingsTableCompanion Function({
  Value<int> seasonYear,
  Value<String> constructorId,
  Value<String> position,
  Value<String> points,
  Value<String> wins,
  Value<String> name,
  Value<String> nationality,
  Value<bool> isOfficial,
  Value<DateTime> updatedAtUtc,
  Value<int> rowid,
});

class $$ConstructorStandingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ConstructorStandingsTableTable> {
  $$ConstructorStandingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get constructorId => $composableBuilder(
      column: $table.constructorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wins => $composableBuilder(
      column: $table.wins, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$ConstructorStandingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ConstructorStandingsTableTable> {
  $$ConstructorStandingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get constructorId => $composableBuilder(
      column: $table.constructorId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wins => $composableBuilder(
      column: $table.wins, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$ConstructorStandingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConstructorStandingsTableTable> {
  $$ConstructorStandingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => column);

  GeneratedColumn<String> get constructorId => $composableBuilder(
      column: $table.constructorId, builder: (column) => column);

  GeneratedColumn<String> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get wins =>
      $composableBuilder(column: $table.wins, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nationality => $composableBuilder(
      column: $table.nationality, builder: (column) => column);

  GeneratedColumn<bool> get isOfficial => $composableBuilder(
      column: $table.isOfficial, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$ConstructorStandingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ConstructorStandingsTableTable,
    ConstructorStandingsTableData,
    $$ConstructorStandingsTableTableFilterComposer,
    $$ConstructorStandingsTableTableOrderingComposer,
    $$ConstructorStandingsTableTableAnnotationComposer,
    $$ConstructorStandingsTableTableCreateCompanionBuilder,
    $$ConstructorStandingsTableTableUpdateCompanionBuilder,
    (
      ConstructorStandingsTableData,
      BaseReferences<_$AppDatabase, $ConstructorStandingsTableTable,
          ConstructorStandingsTableData>
    ),
    ConstructorStandingsTableData,
    PrefetchHooks Function()> {
  $$ConstructorStandingsTableTableTableManager(
      _$AppDatabase db, $ConstructorStandingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConstructorStandingsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ConstructorStandingsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConstructorStandingsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seasonYear = const Value.absent(),
            Value<String> constructorId = const Value.absent(),
            Value<String> position = const Value.absent(),
            Value<String> points = const Value.absent(),
            Value<String> wins = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> nationality = const Value.absent(),
            Value<bool> isOfficial = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ConstructorStandingsTableCompanion(
            seasonYear: seasonYear,
            constructorId: constructorId,
            position: position,
            points: points,
            wins: wins,
            name: name,
            nationality: nationality,
            isOfficial: isOfficial,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int seasonYear,
            required String constructorId,
            required String position,
            required String points,
            Value<String> wins = const Value.absent(),
            required String name,
            Value<String> nationality = const Value.absent(),
            Value<bool> isOfficial = const Value.absent(),
            required DateTime updatedAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              ConstructorStandingsTableCompanion.insert(
            seasonYear: seasonYear,
            constructorId: constructorId,
            position: position,
            points: points,
            wins: wins,
            name: name,
            nationality: nationality,
            isOfficial: isOfficial,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ConstructorStandingsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ConstructorStandingsTableTable,
        ConstructorStandingsTableData,
        $$ConstructorStandingsTableTableFilterComposer,
        $$ConstructorStandingsTableTableOrderingComposer,
        $$ConstructorStandingsTableTableAnnotationComposer,
        $$ConstructorStandingsTableTableCreateCompanionBuilder,
        $$ConstructorStandingsTableTableUpdateCompanionBuilder,
        (
          ConstructorStandingsTableData,
          BaseReferences<_$AppDatabase, $ConstructorStandingsTableTable,
              ConstructorStandingsTableData>
        ),
        ConstructorStandingsTableData,
        PrefetchHooks Function()>;
typedef $$SessionSnapshotsTableTableCreateCompanionBuilder
    = SessionSnapshotsTableCompanion Function({
  required int sessionKey,
  required String dataType,
  required String payloadJson,
  required String dataHash,
  required DateTime capturedAtUtc,
  Value<bool> isLiveSnapshot,
  required DateTime updatedAtUtc,
  Value<int> rowid,
});
typedef $$SessionSnapshotsTableTableUpdateCompanionBuilder
    = SessionSnapshotsTableCompanion Function({
  Value<int> sessionKey,
  Value<String> dataType,
  Value<String> payloadJson,
  Value<String> dataHash,
  Value<DateTime> capturedAtUtc,
  Value<bool> isLiveSnapshot,
  Value<DateTime> updatedAtUtc,
  Value<int> rowid,
});

class $$SessionSnapshotsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SessionSnapshotsTableTable> {
  $$SessionSnapshotsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataType => $composableBuilder(
      column: $table.dataType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataHash => $composableBuilder(
      column: $table.dataHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get capturedAtUtc => $composableBuilder(
      column: $table.capturedAtUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLiveSnapshot => $composableBuilder(
      column: $table.isLiveSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$SessionSnapshotsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionSnapshotsTableTable> {
  $$SessionSnapshotsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataType => $composableBuilder(
      column: $table.dataType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataHash => $composableBuilder(
      column: $table.dataHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get capturedAtUtc => $composableBuilder(
      column: $table.capturedAtUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLiveSnapshot => $composableBuilder(
      column: $table.isLiveSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$SessionSnapshotsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionSnapshotsTableTable> {
  $$SessionSnapshotsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sessionKey => $composableBuilder(
      column: $table.sessionKey, builder: (column) => column);

  GeneratedColumn<String> get dataType =>
      $composableBuilder(column: $table.dataType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get dataHash =>
      $composableBuilder(column: $table.dataHash, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAtUtc => $composableBuilder(
      column: $table.capturedAtUtc, builder: (column) => column);

  GeneratedColumn<bool> get isLiveSnapshot => $composableBuilder(
      column: $table.isLiveSnapshot, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$SessionSnapshotsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionSnapshotsTableTable,
    SessionSnapshotsTableData,
    $$SessionSnapshotsTableTableFilterComposer,
    $$SessionSnapshotsTableTableOrderingComposer,
    $$SessionSnapshotsTableTableAnnotationComposer,
    $$SessionSnapshotsTableTableCreateCompanionBuilder,
    $$SessionSnapshotsTableTableUpdateCompanionBuilder,
    (
      SessionSnapshotsTableData,
      BaseReferences<_$AppDatabase, $SessionSnapshotsTableTable,
          SessionSnapshotsTableData>
    ),
    SessionSnapshotsTableData,
    PrefetchHooks Function()> {
  $$SessionSnapshotsTableTableTableManager(
      _$AppDatabase db, $SessionSnapshotsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionSnapshotsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionSnapshotsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionSnapshotsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> sessionKey = const Value.absent(),
            Value<String> dataType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> dataHash = const Value.absent(),
            Value<DateTime> capturedAtUtc = const Value.absent(),
            Value<bool> isLiveSnapshot = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionSnapshotsTableCompanion(
            sessionKey: sessionKey,
            dataType: dataType,
            payloadJson: payloadJson,
            dataHash: dataHash,
            capturedAtUtc: capturedAtUtc,
            isLiveSnapshot: isLiveSnapshot,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int sessionKey,
            required String dataType,
            required String payloadJson,
            required String dataHash,
            required DateTime capturedAtUtc,
            Value<bool> isLiveSnapshot = const Value.absent(),
            required DateTime updatedAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionSnapshotsTableCompanion.insert(
            sessionKey: sessionKey,
            dataType: dataType,
            payloadJson: payloadJson,
            dataHash: dataHash,
            capturedAtUtc: capturedAtUtc,
            isLiveSnapshot: isLiveSnapshot,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SessionSnapshotsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $SessionSnapshotsTableTable,
        SessionSnapshotsTableData,
        $$SessionSnapshotsTableTableFilterComposer,
        $$SessionSnapshotsTableTableOrderingComposer,
        $$SessionSnapshotsTableTableAnnotationComposer,
        $$SessionSnapshotsTableTableCreateCompanionBuilder,
        $$SessionSnapshotsTableTableUpdateCompanionBuilder,
        (
          SessionSnapshotsTableData,
          BaseReferences<_$AppDatabase, $SessionSnapshotsTableTable,
              SessionSnapshotsTableData>
        ),
        SessionSnapshotsTableData,
        PrefetchHooks Function()>;
typedef $$NewsArticlesTableTableCreateCompanionBuilder
    = NewsArticlesTableCompanion Function({
  required String id,
  required String title,
  Value<String> summary,
  Value<String> body,
  Value<String?> imageUrl,
  Value<String> category,
  Value<String?> author,
  required DateTime createdAtUtc,
  required DateTime updatedAtUtc,
  Value<int> rowid,
});
typedef $$NewsArticlesTableTableUpdateCompanionBuilder
    = NewsArticlesTableCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> summary,
  Value<String> body,
  Value<String?> imageUrl,
  Value<String> category,
  Value<String?> author,
  Value<DateTime> createdAtUtc,
  Value<DateTime> updatedAtUtc,
  Value<int> rowid,
});

class $$NewsArticlesTableTableFilterComposer
    extends Composer<_$AppDatabase, $NewsArticlesTableTable> {
  $$NewsArticlesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
      column: $table.createdAtUtc, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$NewsArticlesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NewsArticlesTableTable> {
  $$NewsArticlesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(
      column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
      column: $table.createdAtUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$NewsArticlesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NewsArticlesTableTable> {
  $$NewsArticlesTableTableAnnotationComposer({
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

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
      column: $table.createdAtUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$NewsArticlesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NewsArticlesTableTable,
    NewsArticlesTableData,
    $$NewsArticlesTableTableFilterComposer,
    $$NewsArticlesTableTableOrderingComposer,
    $$NewsArticlesTableTableAnnotationComposer,
    $$NewsArticlesTableTableCreateCompanionBuilder,
    $$NewsArticlesTableTableUpdateCompanionBuilder,
    (
      NewsArticlesTableData,
      BaseReferences<_$AppDatabase, $NewsArticlesTableTable,
          NewsArticlesTableData>
    ),
    NewsArticlesTableData,
    PrefetchHooks Function()> {
  $$NewsArticlesTableTableTableManager(
      _$AppDatabase db, $NewsArticlesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NewsArticlesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NewsArticlesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NewsArticlesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> summary = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String?> author = const Value.absent(),
            Value<DateTime> createdAtUtc = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NewsArticlesTableCompanion(
            id: id,
            title: title,
            summary: summary,
            body: body,
            imageUrl: imageUrl,
            category: category,
            author: author,
            createdAtUtc: createdAtUtc,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String> summary = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String?> author = const Value.absent(),
            required DateTime createdAtUtc,
            required DateTime updatedAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              NewsArticlesTableCompanion.insert(
            id: id,
            title: title,
            summary: summary,
            body: body,
            imageUrl: imageUrl,
            category: category,
            author: author,
            createdAtUtc: createdAtUtc,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NewsArticlesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NewsArticlesTableTable,
    NewsArticlesTableData,
    $$NewsArticlesTableTableFilterComposer,
    $$NewsArticlesTableTableOrderingComposer,
    $$NewsArticlesTableTableAnnotationComposer,
    $$NewsArticlesTableTableCreateCompanionBuilder,
    $$NewsArticlesTableTableUpdateCompanionBuilder,
    (
      NewsArticlesTableData,
      BaseReferences<_$AppDatabase, $NewsArticlesTableTable,
          NewsArticlesTableData>
    ),
    NewsArticlesTableData,
    PrefetchHooks Function()>;
typedef $$SyncMetadataTableTableCreateCompanionBuilder
    = SyncMetadataTableCompanion Function({
  required String cacheKey,
  Value<String?> etag,
  Value<String?> lastModified,
  Value<DateTime?> lastAttemptUtc,
  Value<DateTime?> lastSuccessUtc,
  Value<int> consecutiveFailures,
  Value<DateTime?> nextAllowedAttemptUtc,
  Value<String?> lastError,
  Value<String?> payloadHash,
  Value<int?> seasonYear,
  Value<int> recordCount,
  Value<int> rowid,
});
typedef $$SyncMetadataTableTableUpdateCompanionBuilder
    = SyncMetadataTableCompanion Function({
  Value<String> cacheKey,
  Value<String?> etag,
  Value<String?> lastModified,
  Value<DateTime?> lastAttemptUtc,
  Value<DateTime?> lastSuccessUtc,
  Value<int> consecutiveFailures,
  Value<DateTime?> nextAllowedAttemptUtc,
  Value<String?> lastError,
  Value<String?> payloadHash,
  Value<int?> seasonYear,
  Value<int> recordCount,
  Value<int> rowid,
});

class $$SyncMetadataTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get etag => $composableBuilder(
      column: $table.etag, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastModified => $composableBuilder(
      column: $table.lastModified, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAttemptUtc => $composableBuilder(
      column: $table.lastAttemptUtc,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSuccessUtc => $composableBuilder(
      column: $table.lastSuccessUtc,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get consecutiveFailures => $composableBuilder(
      column: $table.consecutiveFailures,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAllowedAttemptUtc => $composableBuilder(
      column: $table.nextAllowedAttemptUtc,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadHash => $composableBuilder(
      column: $table.payloadHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get recordCount => $composableBuilder(
      column: $table.recordCount, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get etag => $composableBuilder(
      column: $table.etag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastModified => $composableBuilder(
      column: $table.lastModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAttemptUtc => $composableBuilder(
      column: $table.lastAttemptUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSuccessUtc => $composableBuilder(
      column: $table.lastSuccessUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get consecutiveFailures => $composableBuilder(
      column: $table.consecutiveFailures,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAllowedAttemptUtc => $composableBuilder(
      column: $table.nextAllowedAttemptUtc,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadHash => $composableBuilder(
      column: $table.payloadHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get recordCount => $composableBuilder(
      column: $table.recordCount, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get lastModified => $composableBuilder(
      column: $table.lastModified, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptUtc => $composableBuilder(
      column: $table.lastAttemptUtc, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSuccessUtc => $composableBuilder(
      column: $table.lastSuccessUtc, builder: (column) => column);

  GeneratedColumn<int> get consecutiveFailures => $composableBuilder(
      column: $table.consecutiveFailures, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAllowedAttemptUtc => $composableBuilder(
      column: $table.nextAllowedAttemptUtc, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get payloadHash => $composableBuilder(
      column: $table.payloadHash, builder: (column) => column);

  GeneratedColumn<int> get seasonYear => $composableBuilder(
      column: $table.seasonYear, builder: (column) => column);

  GeneratedColumn<int> get recordCount => $composableBuilder(
      column: $table.recordCount, builder: (column) => column);
}

class $$SyncMetadataTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetadataTableTable,
    SyncMetadataTableData,
    $$SyncMetadataTableTableFilterComposer,
    $$SyncMetadataTableTableOrderingComposer,
    $$SyncMetadataTableTableAnnotationComposer,
    $$SyncMetadataTableTableCreateCompanionBuilder,
    $$SyncMetadataTableTableUpdateCompanionBuilder,
    (
      SyncMetadataTableData,
      BaseReferences<_$AppDatabase, $SyncMetadataTableTable,
          SyncMetadataTableData>
    ),
    SyncMetadataTableData,
    PrefetchHooks Function()> {
  $$SyncMetadataTableTableTableManager(
      _$AppDatabase db, $SyncMetadataTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> cacheKey = const Value.absent(),
            Value<String?> etag = const Value.absent(),
            Value<String?> lastModified = const Value.absent(),
            Value<DateTime?> lastAttemptUtc = const Value.absent(),
            Value<DateTime?> lastSuccessUtc = const Value.absent(),
            Value<int> consecutiveFailures = const Value.absent(),
            Value<DateTime?> nextAllowedAttemptUtc = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> payloadHash = const Value.absent(),
            Value<int?> seasonYear = const Value.absent(),
            Value<int> recordCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataTableCompanion(
            cacheKey: cacheKey,
            etag: etag,
            lastModified: lastModified,
            lastAttemptUtc: lastAttemptUtc,
            lastSuccessUtc: lastSuccessUtc,
            consecutiveFailures: consecutiveFailures,
            nextAllowedAttemptUtc: nextAllowedAttemptUtc,
            lastError: lastError,
            payloadHash: payloadHash,
            seasonYear: seasonYear,
            recordCount: recordCount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String cacheKey,
            Value<String?> etag = const Value.absent(),
            Value<String?> lastModified = const Value.absent(),
            Value<DateTime?> lastAttemptUtc = const Value.absent(),
            Value<DateTime?> lastSuccessUtc = const Value.absent(),
            Value<int> consecutiveFailures = const Value.absent(),
            Value<DateTime?> nextAllowedAttemptUtc = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<String?> payloadHash = const Value.absent(),
            Value<int?> seasonYear = const Value.absent(),
            Value<int> recordCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataTableCompanion.insert(
            cacheKey: cacheKey,
            etag: etag,
            lastModified: lastModified,
            lastAttemptUtc: lastAttemptUtc,
            lastSuccessUtc: lastSuccessUtc,
            consecutiveFailures: consecutiveFailures,
            nextAllowedAttemptUtc: nextAllowedAttemptUtc,
            lastError: lastError,
            payloadHash: payloadHash,
            seasonYear: seasonYear,
            recordCount: recordCount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetadataTableTable,
    SyncMetadataTableData,
    $$SyncMetadataTableTableFilterComposer,
    $$SyncMetadataTableTableOrderingComposer,
    $$SyncMetadataTableTableAnnotationComposer,
    $$SyncMetadataTableTableCreateCompanionBuilder,
    $$SyncMetadataTableTableUpdateCompanionBuilder,
    (
      SyncMetadataTableData,
      BaseReferences<_$AppDatabase, $SyncMetadataTableTable,
          SyncMetadataTableData>
    ),
    SyncMetadataTableData,
    PrefetchHooks Function()>;
typedef $$AppStateTableTableCreateCompanionBuilder = AppStateTableCompanion
    Function({
  required String key,
  required String value,
  required DateTime updatedAtUtc,
  Value<int> rowid,
});
typedef $$AppStateTableTableUpdateCompanionBuilder = AppStateTableCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAtUtc,
  Value<int> rowid,
});

class $$AppStateTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => ColumnFilters(column));
}

class $$AppStateTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc,
      builder: (column) => ColumnOrderings(column));
}

class $$AppStateTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppStateTableTable> {
  $$AppStateTableTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
      column: $table.updatedAtUtc, builder: (column) => column);
}

class $$AppStateTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppStateTableTable,
    AppStateTableData,
    $$AppStateTableTableFilterComposer,
    $$AppStateTableTableOrderingComposer,
    $$AppStateTableTableAnnotationComposer,
    $$AppStateTableTableCreateCompanionBuilder,
    $$AppStateTableTableUpdateCompanionBuilder,
    (
      AppStateTableData,
      BaseReferences<_$AppDatabase, $AppStateTableTable, AppStateTableData>
    ),
    AppStateTableData,
    PrefetchHooks Function()> {
  $$AppStateTableTableTableManager(_$AppDatabase db, $AppStateTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStateTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStateTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStateTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<DateTime> updatedAtUtc = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppStateTableCompanion(
            key: key,
            value: value,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            required DateTime updatedAtUtc,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppStateTableCompanion.insert(
            key: key,
            value: value,
            updatedAtUtc: updatedAtUtc,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppStateTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppStateTableTable,
    AppStateTableData,
    $$AppStateTableTableFilterComposer,
    $$AppStateTableTableOrderingComposer,
    $$AppStateTableTableAnnotationComposer,
    $$AppStateTableTableCreateCompanionBuilder,
    $$AppStateTableTableUpdateCompanionBuilder,
    (
      AppStateTableData,
      BaseReferences<_$AppDatabase, $AppStateTableTable, AppStateTableData>
    ),
    AppStateTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MeetingsTableTableTableManager get meetingsTable =>
      $$MeetingsTableTableTableManager(_db, _db.meetingsTable);
  $$SessionsTableTableTableManager get sessionsTable =>
      $$SessionsTableTableTableManager(_db, _db.sessionsTable);
  $$DriversTableTableTableManager get driversTable =>
      $$DriversTableTableTableManager(_db, _db.driversTable);
  $$DriverStandingsTableTableTableManager get driverStandingsTable =>
      $$DriverStandingsTableTableTableManager(_db, _db.driverStandingsTable);
  $$ConstructorStandingsTableTableTableManager get constructorStandingsTable =>
      $$ConstructorStandingsTableTableTableManager(
          _db, _db.constructorStandingsTable);
  $$SessionSnapshotsTableTableTableManager get sessionSnapshotsTable =>
      $$SessionSnapshotsTableTableTableManager(_db, _db.sessionSnapshotsTable);
  $$NewsArticlesTableTableTableManager get newsArticlesTable =>
      $$NewsArticlesTableTableTableManager(_db, _db.newsArticlesTable);
  $$SyncMetadataTableTableTableManager get syncMetadataTable =>
      $$SyncMetadataTableTableTableManager(_db, _db.syncMetadataTable);
  $$AppStateTableTableTableManager get appStateTable =>
      $$AppStateTableTableTableManager(_db, _db.appStateTable);
}
