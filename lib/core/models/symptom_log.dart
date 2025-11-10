// lib/core/models/symptom_log.dart

import 'package:hive/hive.dart';

part 'symptom_log.g.dart';

@HiveType(typeId: 5) // Use the next available unique typeId
class SymptomLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String audioFilePath;

  @HiveField(2)
  final DateTime dateRecorded;

  @HiveField(3)
  final String duration; // e.g., "0:35" for 35 seconds

  SymptomLog({
    required this.id,
    required this.audioFilePath,
    required this.dateRecorded,
    required this.duration,
  });
}
