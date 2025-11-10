// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_member.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FamilyMemberAdapter extends TypeAdapter<FamilyMember> {
  @override
  final int typeId = 0;

  @override
  FamilyMember read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FamilyMember(
      id: fields[0] as String,
      name: fields[1] as String,
      relation: fields[2] as String,
      age: fields[3] as int,
      profileImagePath: fields[4] as String,
      documents: (fields[5] as HiveList?)?.castHiveList<MedicalDocument>(),
      reminders: (fields[6] as HiveList?)?.castHiveList<PillReminder>(),
      appointments: (fields[7] as HiveList?)?.castHiveList<Appointment>(),
      symptomLogs: (fields[8] as HiveList?)?.castHiveList<SymptomLog>(),

      // --- THE FIX: Provide default values if the fields are null ---
      steps: fields[9] as int? ?? 0,
      bloodPressureSystolic: fields[10] as int? ?? 120,
      bloodPressureDiastolic: fields[11] as int? ?? 80,
      sugarLevel: fields[12] as int? ?? 90,
    );
  }

  @override
  void write(BinaryWriter writer, FamilyMember obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.relation)
      ..writeByte(3)
      ..write(obj.age)
      ..writeByte(4)
      ..write(obj.profileImagePath)
      ..writeByte(5)
      ..write(obj.documents)
      ..writeByte(6)
      ..write(obj.reminders)
      ..writeByte(7)
      ..write(obj.appointments)
      ..writeByte(8)
      ..write(obj.symptomLogs)
      ..writeByte(9)
      ..write(obj.steps)
      ..writeByte(10)
      ..write(obj.bloodPressureSystolic)
      ..writeByte(11)
      ..write(obj.bloodPressureDiastolic)
      ..writeByte(12)
      ..write(obj.sugarLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is FamilyMemberAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}
