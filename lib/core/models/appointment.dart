// lib/core/models/appointment.dart

import 'package:hive/hive.dart';

part 'appointment.g.dart';

@HiveType(typeId: 4) // Use the next available unique typeId
class Appointment extends HiveObject {
  @HiveField(0)
  final int id; // Unique int ID for the notification

  @HiveField(1)
  String doctorName;

  @HiveField(2)
  String reason; // e.g., "Follow-up", "Annual Checkup"

  @HiveField(3)
  DateTime appointmentDateTime;

  @HiveField(4)
  bool isCompleted;

  Appointment({
    required this.id,
    required this.doctorName,
    required this.reason,
    required this.appointmentDateTime,
    this.isCompleted = false,
  });
}
