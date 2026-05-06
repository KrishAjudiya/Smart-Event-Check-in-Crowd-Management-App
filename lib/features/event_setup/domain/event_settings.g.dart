// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EventSettingsAdapter extends TypeAdapter<EventSettings> {
  @override
  final int typeId = 1;

  @override
  EventSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventSettings(
      eventName: fields[0] as String,
      capacity: fields[1] as int,
      eventDate: fields[2] as DateTime,
      eventHour: fields[3] as int,
      eventMinute: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, EventSettings obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.eventName)
      ..writeByte(1)
      ..write(obj.capacity)
      ..writeByte(2)
      ..write(obj.eventDate)
      ..writeByte(3)
      ..write(obj.eventHour)
      ..writeByte(4)
      ..write(obj.eventMinute);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
