// lib/core/models/family_member.dart

// <-- IMPORT the new model
import 'package:arogya_sathi/core/models/pill_reminder.dart';
import 'package:arogya_sathi/core/models/symptom_log.dart';
import 'package:hive/hive.dart';

import 'appointment.dart';
import 'medical_document.dart';

part 'family_member.g.dart';


@HiveType(typeId: 0)
class FamilyMember extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String relation;

  @HiveField(3)
  int age;

  @HiveField(4)
  String profileImagePath;

  @HiveField(5)
  HiveList<MedicalDocument>? documents;

  @HiveField(6)
  HiveList<PillReminder>? reminders;

  @HiveField(7)
  HiveList<Appointment>? appointments;

  @HiveField(8)
  HiveList<SymptomLog>? symptomLogs;

  // --- NEW FIELDS FOR HEALTH DATA ---
  @HiveField(9)
  int steps;

  @HiveField(10)
  int bloodPressureSystolic;

  @HiveField(11)
  int bloodPressureDiastolic;

  @HiveField(12)
  int sugarLevel;

  FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    required this.age,
    required this.profileImagePath,
    this.documents,
    this.reminders,
    this.appointments,
    this.symptomLogs,
    // Add new fields to constructor with default values
    this.steps = 0,
    this.bloodPressureSystolic = 120,
    this.bloodPressureDiastolic = 80,
    this.sugarLevel = 90,
  });
}
