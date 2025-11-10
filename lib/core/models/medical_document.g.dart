// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medical_document.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MedicalDocumentAdapter extends TypeAdapter<MedicalDocument> {
  @override
  final int typeId = 1;

  @override
  MedicalDocument read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicalDocument(
      id: fields[0] as String,
      title: fields[1] as String,
      documentType: fields[2] as String,
      dateAdded: fields[3] as DateTime,
      imagePath: fields[4] as String,
      doctorId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MedicalDocument obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.documentType)
      ..writeByte(3)
      ..write(obj.dateAdded)
      ..writeByte(4)
      ..write(obj.imagePath)
      ..writeByte(5)
      ..write(obj.doctorId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicalDocumentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
