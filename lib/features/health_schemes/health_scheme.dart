// lib/features/health_schemes/health_scheme.dart

class HealthScheme {
  final String title;
  final String shortDescription;
  final String eligibility;
  final String benefits;
  final String officialLink;

  const HealthScheme({
    required this.title,
    required this.shortDescription,
    required this.eligibility,
    required this.benefits,
    required this.officialLink,
  });
}