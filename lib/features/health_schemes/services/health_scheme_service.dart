// lib/features/health_schemes/services/health_scheme_service.dart

import 'dart:convert';

import '../health_scheme.dart';

class HealthSchemeService {
  // In a real app, this would be an http.get() call to a server.
  // For our example, we are simulating the API response with a JSON string.
  Future<List<HealthScheme>> fetchSchemes() async {
    // Simulate a network delay of 1.5 seconds
    await Future.delayed(const Duration(milliseconds: 1500));

    final jsonString = '''
    [
      {
        "title": "Mahatma Jyotiba Phule Jan Arogya Yojana (MJPJAY)",
        "shortDescription": "A flagship health insurance scheme of the Government of Maharashtra providing cashless medical care to beneficiaries.",
        "eligibility": "Families belonging to identified distressed districts of Maharashtra, holding Yellow, Orange, Antyodaya Anna Yojana, and Annapurna ration cards.",
        "benefits": "Provides coverage for meeting all expenses relating to hospitalization of beneficiaries up to ₹1,50,000 per family per year. For renal transplant, this limit is extended up to ₹2,50,000.",
        "officialLink": "https://www.jeevandayee.gov.in/"
      },
      {
        "title": "Ayushman Bharat - Pradhan Mantri Jan Arogya Yojana (PM-JAY)",
        "shortDescription": "A national public health insurance fund of the Government of India that aims to provide free access to health insurance coverage for low-income earners.",
        "eligibility": "Based on the socio-economic caste census (SECC) database. Families in rural and urban areas are identified based on deprivation and occupational criteria.",
        "benefits": "Provides a health cover of ₹5 lakhs per family per year for secondary and tertiary care hospitalization across public and private empanelled hospitals in India.",
        "officialLink": "https://mera.pmjay.gov.in/search/login"
      }
    ]
    ''';

    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => HealthScheme(
      title: json['title'],
      shortDescription: json['shortDescription'],
      eligibility: json['eligibility'],
      benefits: json['benefits'],
      officialLink: json['officialLink'],
    )).toList();
  }
}