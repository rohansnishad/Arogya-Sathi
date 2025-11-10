// lib/core/models/doctor.dart

import 'package:hive/hive.dart';

part 'doctor.g.dart';

@HiveType(typeId: 3) // Use the next available unique typeId
class Doctor extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String specialty;

  @HiveField(3)
  String clinicName;

  @HiveField(4)
  String address;

  @HiveField(5)
  String schedule;

  @HiveField(6)
  String contact;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.clinicName,
    required this.address,
    required this.schedule,
    required this.contact,
  });
}