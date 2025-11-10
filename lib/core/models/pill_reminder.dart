// lib/core/models/pill_reminder.dart

import 'package:hive/hive.dart';

part 'pill_reminder.g.dart';

@HiveType(typeId: 2) // New unique typeId
class PillReminder extends HiveObject {
  @HiveField(0)
  final int id; // Unique int ID, perfect for notifications

  @HiveField(1)
  final String medicineName;

  @HiveField(2)
  final String dosage; // e.g., "1 tablet", "10 ml"

  @HiveField(3)
  final int hour; // The hour of the day (0-23) for the reminder

  @HiveField(4)
  final int minute; // The minute of the hour (0-59) for the reminder

  @HiveField(5)
  bool isActive;

  PillReminder({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.hour,
    required this.minute,
    this.isActive = true,
  });
}