// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pill_reminder.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PillReminderAdapter extends TypeAdapter<PillReminder> {
  @override
  final int typeId = 2;

  @override
  PillReminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PillReminder(
      id: fields[0] as int,
      medicineName: fields[1] as String,
      dosage: fields[2] as String,
      hour: fields[3] as int,
      minute: fields[4] as int,
      isActive: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PillReminder obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.medicineName)
      ..writeByte(2)
      ..write(obj.dosage)
      ..writeByte(3)
      ..write(obj.hour)
      ..writeByte(4)
      ..write(obj.minute)
      ..writeByte(5)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PillReminderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
