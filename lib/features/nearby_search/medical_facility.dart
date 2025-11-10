// lib/features/nearby_search/medical_facility.dart

enum FacilityType { hospital, clinic, specialist }

class MedicalFacility {
  final String name;
  final String address;
  final String typeDescription;
  final FacilityType type;
  final String googleMapsQuery;
  final double latitude;
  final double longitude;

  const MedicalFacility({
    required this.name,
    required this.address,
    required this.typeDescription,
    required this.type,
    required this.googleMapsQuery,
    required this.latitude,
    required this.longitude,
  });
}
