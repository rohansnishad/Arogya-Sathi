// lib/core/models/medical_document.dart

import 'package:hive/hive.dart';

part 'medical_document.g.dart';

@HiveType(typeId: 1)
class MedicalDocument extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String documentType;

  @HiveField(3)
  final DateTime dateAdded;

  @HiveField(4)
  final String imagePath;

  // --- NEW FIELD to link to a Doctor ---
  @HiveField(5)
  String? doctorId; // Nullable, as not all documents have a doctor

  MedicalDocument({
    required this.id,
    required this.title,
    required this.documentType,
    required this.dateAdded,
    required this.imagePath,
    this.doctorId, // Add to constructor
  });
}