// lib/features/timeline/health_event.dart

// An enum to represent the different types of health events.
enum HealthEventType { document, appointment, symptomLog }

class HealthEvent {
  final DateTime date;
  final HealthEventType type;
  final dynamic eventData; // This will hold the actual Document, Appointment, or SymptomLog object

  HealthEvent({
    required this.date,
    required this.type,
    required this.eventData,
  });
}