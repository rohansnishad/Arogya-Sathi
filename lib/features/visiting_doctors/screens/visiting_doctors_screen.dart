// lib/features/visiting_doctors/screens/visiting_doctors_screen.dart

import 'package:flutter/material.dart';

import '../../../core/models/visiting_doctor.dart';

class VisitingDoctorsScreen extends StatelessWidget {
  // --- FIX 2: Remove 'const' from the constructor ---
  VisitingDoctorsScreen({super.key});

  final List<VisitingDoctor> _doctors = const [
    VisitingDoctor(
      name: 'Dr. Sharma',
      specialty: 'Cardiologist',
      clinicName: 'Sai Clinic, Nere',
      address: 'Near Gram Panchayat Office, Nere, Pune',
      schedule: 'Every 1st Sunday, 10 AM - 1 PM',
      contact: '9876543210',
    ),
    VisitingDoctor(
      name: 'Dr. Priya Verma',
      specialty: 'Dermatologist (Skin Specialist)',
      clinicName: 'Lifecare Hospital, Panvel',
      address: 'Opposite Panvel Bus Stand, Panvel',
      schedule: 'Every 2nd & 4th Saturday, 2 PM - 5 PM',
      contact: '8765432109',
    ),
    VisitingDoctor(
      name: 'Dr. Anand Joshi',
      specialty: 'Orthopedic (Bone & Joint)',
      clinicName: 'Aastha Clinic, Khopoli',
      address: 'Main Market Road, Khopoli',
      schedule: 'Every Wednesday, 6 PM - 8 PM',
      contact: '7654321098',
    ),
    VisitingDoctor(
      name: 'Dr. Meena Deshpande',
      specialty: 'Pediatrician (Child Specialist)',
      clinicName: 'Sanjeevan Hospital, Nere',
      address: 'Dattawadi, Nere, Pune',
      schedule: 'Mon to Fri, 11 AM - 2 PM',
      contact: '6543210987',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visiting Doctors Directory'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _doctors.length,
        itemBuilder: (context, index) {
          final doctor = _doctors[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16.0),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4F6367),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doctor.specialty,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(Icons.local_hospital_outlined, '${doctor.clinicName}, ${doctor.address}'),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.calendar_today_outlined, doctor.schedule),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.phone_outlined, doctor.contact),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF7A9E9F), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
        ),
      ],
    );
  }
}