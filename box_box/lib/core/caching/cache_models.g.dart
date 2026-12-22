// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cache_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CachedMeetingAdapter extends TypeAdapter<CachedMeeting> {
  @override
  final int typeId = 0;

  @override
  CachedMeeting read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedMeeting(
      meetingKey: fields[0] as int,
      meetingName: fields[1] as String,
      circuitShortName: fields[2] as String,
      location: fields[3] as String,
      countryCode: fields[4] as String,
      countryName: fields[5] as String,
      dateStart: fields[6] as DateTime?,
      dateEnd: fields[7] as DateTime?,
      year: fields[8] as int,
      cachedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CachedMeeting obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.meetingKey)
      ..writeByte(1)
      ..write(obj.meetingName)
      ..writeByte(2)
      ..write(obj.circuitShortName)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.countryCode)
      ..writeByte(5)
      ..write(obj.countryName)
      ..writeByte(6)
      ..write(obj.dateStart)
      ..writeByte(7)
      ..write(obj.dateEnd)
      ..writeByte(8)
      ..write(obj.year)
      ..writeByte(9)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedMeetingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CachedSessionAdapter extends TypeAdapter<CachedSession> {
  @override
  final int typeId = 1;

  @override
  CachedSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedSession(
      sessionKey: fields[0] as int,
      meetingKey: fields[1] as int,
      sessionName: fields[2] as String,
      sessionType: fields[3] as String,
      location: fields[4] as String,
      countryName: fields[5] as String,
      countryCode: fields[6] as String,
      circuitShortName: fields[7] as String,
      dateStart: fields[8] as DateTime?,
      dateEnd: fields[9] as DateTime?,
      year: fields[10] as int,
      cachedAt: fields[11] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CachedSession obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.sessionKey)
      ..writeByte(1)
      ..write(obj.meetingKey)
      ..writeByte(2)
      ..write(obj.sessionName)
      ..writeByte(3)
      ..write(obj.sessionType)
      ..writeByte(4)
      ..write(obj.location)
      ..writeByte(5)
      ..write(obj.countryName)
      ..writeByte(6)
      ..write(obj.countryCode)
      ..writeByte(7)
      ..write(obj.circuitShortName)
      ..writeByte(8)
      ..write(obj.dateStart)
      ..writeByte(9)
      ..write(obj.dateEnd)
      ..writeByte(10)
      ..write(obj.year)
      ..writeByte(11)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CachedDriverStandingAdapter extends TypeAdapter<CachedDriverStanding> {
  @override
  final int typeId = 2;

  @override
  CachedDriverStanding read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedDriverStanding(
      position: fields[0] as String,
      givenName: fields[1] as String,
      familyName: fields[2] as String,
      constructorId: fields[3] as String,
      constructorName: fields[4] as String,
      points: fields[5] as String,
      wins: fields[6] as String,
      nationality: fields[7] as String,
      permanentNumber: fields[8] as String,
      cachedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CachedDriverStanding obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.position)
      ..writeByte(1)
      ..write(obj.givenName)
      ..writeByte(2)
      ..write(obj.familyName)
      ..writeByte(3)
      ..write(obj.constructorId)
      ..writeByte(4)
      ..write(obj.constructorName)
      ..writeByte(5)
      ..write(obj.points)
      ..writeByte(6)
      ..write(obj.wins)
      ..writeByte(7)
      ..write(obj.nationality)
      ..writeByte(8)
      ..write(obj.permanentNumber)
      ..writeByte(9)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedDriverStandingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CachedConstructorStandingAdapter
    extends TypeAdapter<CachedConstructorStanding> {
  @override
  final int typeId = 3;

  @override
  CachedConstructorStanding read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedConstructorStanding(
      position: fields[0] as String,
      name: fields[1] as String,
      constructorId: fields[2] as String,
      points: fields[3] as String,
      wins: fields[4] as String,
      nationality: fields[5] as String,
      cachedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CachedConstructorStanding obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.position)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.constructorId)
      ..writeByte(3)
      ..write(obj.points)
      ..writeByte(4)
      ..write(obj.wins)
      ..writeByte(5)
      ..write(obj.nationality)
      ..writeByte(6)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedConstructorStandingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CachedNewsArticleAdapter extends TypeAdapter<CachedNewsArticle> {
  @override
  final int typeId = 4;

  @override
  CachedNewsArticle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedNewsArticle(
      id: fields[0] as String,
      title: fields[1] as String,
      summary: fields[2] as String,
      body: fields[3] as String,
      imageUrl: fields[4] as String?,
      category: fields[5] as String,
      author: fields[6] as String?,
      createdAt: fields[7] as DateTime,
      cachedAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CachedNewsArticle obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.summary)
      ..writeByte(3)
      ..write(obj.body)
      ..writeByte(4)
      ..write(obj.imageUrl)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.author)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedNewsArticleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CacheMetadataAdapter extends TypeAdapter<CacheMetadata> {
  @override
  final int typeId = 5;

  @override
  CacheMetadata read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CacheMetadata(
      key: fields[0] as String,
      cachedAt: fields[1] as DateTime,
      expiresAt: fields[2] as DateTime,
      version: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CacheMetadata obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.key)
      ..writeByte(1)
      ..write(obj.cachedAt)
      ..writeByte(2)
      ..write(obj.expiresAt)
      ..writeByte(3)
      ..write(obj.version);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CacheMetadataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
