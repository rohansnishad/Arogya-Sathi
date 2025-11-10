// lib/features/my_doctors/screens/my_doctors_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/models/doctor.dart';
import 'add_doctor_screen.dart';



class MyDoctorsScreen extends StatefulWidget {
  const MyDoctorsScreen({super.key});

  @override
  State<MyDoctorsScreen> createState() => _MyDoctorsScreenState();
}

class _MyDoctorsScreenState extends State<MyDoctorsScreen> {
  void _navigateToEditDoctor(Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        // We will update AddDoctorScreen to handle this in the next step
        builder: (ctx) => AddDoctorScreen(doctorToEdit: doctor),
      ),
    );
  }

  void _deleteDoctor(BuildContext context, Doctor doctor) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete Dr. ${doctor.name}?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFE5F55))),
            onPressed: () {
              doctor.delete();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Doctors'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Doctor'),
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const AddDoctorScreen()));
        },
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Doctor>('doctors').listenable(),
        builder: (context, Box<Doctor> box, _) {
          final doctors = box.values.toList();

          if (doctors.isEmpty) {
            return const Center(
              child: Text(
                'No doctors saved yet.\nTap "Add Doctor" to begin.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              final doctor = doctors[index];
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Dr. ${doctor.name}',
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
                              ],
                            ),
                          ),
                          // --- NEW: Edit Button ---
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_outlined, color: Theme.of(context).primaryColor),
                                tooltip: 'Edit Doctor',
                                onPressed: () => _navigateToEditDoctor(doctor),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                color: Colors.red.shade400,
                                tooltip: 'Delete Doctor',
                                onPressed: () => _deleteDoctor(context, doctor),
                              ),
                            ],
                          )
                        ],
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.local_hospital_outlined, '${doctor.clinicName}, ${doctor.address}'),
                      const SizedBox(height: 12),
                      if(doctor.schedule.isNotEmpty) ...[
                        _buildInfoRow(Icons.calendar_today_outlined, doctor.schedule),
                        const SizedBox(height: 12),
                      ],
                      if(doctor.contact.isNotEmpty)
                        _buildInfoRow(Icons.phone_outlined, doctor.contact),
                    ],
                  ),
                ),
              );
            },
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
