// lib/core/models/visiting_doctor.dart

class VisitingDoctor {
  final String name;
  final String specialty;
  final String clinicName;
  final String address;
  final String schedule;
  final String contact;

  // --- THE FIX: Add 'const' to the constructor ---
  const VisitingDoctor({
    required this.name,
    required this.specialty,
    required this.clinicName,
    required this.address,
    required this.schedule,
    required this.contact,
  });
}