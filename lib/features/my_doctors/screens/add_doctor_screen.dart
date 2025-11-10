// lib/features/my_doctors/screens/add_doctor_screen.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../core/models/doctor.dart';
// lib/features/my_doctors/screens/add_doctor_screen.dart

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AddDoctorScreen extends StatefulWidget {
  // --- NEW: Accept an optional doctor to edit ---
  final Doctor? doctorToEdit;

  const AddDoctorScreen({
    super.key,
    this.doctorToEdit,
  });

  @override
  State<AddDoctorScreen> createState() => _AddDoctorScreenState();
}

class _AddDoctorScreenState extends State<AddDoctorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _clinicController = TextEditingController();
  final _addressController = TextEditingController();
  final _scheduleController = TextEditingController();
  final _contactController = TextEditingController();

  // --- NEW: A variable to know if we are in edit mode ---
  late bool _isEditMode;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.doctorToEdit != null;

    // If we are in edit mode, pre-fill the form fields
    if (_isEditMode) {
      _nameController.text = widget.doctorToEdit!.name;
      _specialtyController.text = widget.doctorToEdit!.specialty;
      _clinicController.text = widget.doctorToEdit!.clinicName;
      _addressController.text = widget.doctorToEdit!.address;
      _scheduleController.text = widget.doctorToEdit!.schedule;
      _contactController.text = widget.doctorToEdit!.contact;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specialtyController.dispose();
    _clinicController.dispose();
    _addressController.dispose();
    _scheduleController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isEditMode) {
      // --- UPDATE LOGIC ---
      final doctor = widget.doctorToEdit!;
      doctor.name = _nameController.text;
      doctor.specialty = _specialtyController.text;
      doctor.clinicName = _clinicController.text;
      doctor.address = _addressController.text;
      doctor.schedule = _scheduleController.text;
      doctor.contact = _contactController.text;
      doctor.save(); // Save the changes to the existing object
    } else {
      // --- ADD LOGIC (as before) ---
      final newDoctor = Doctor(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        specialty: _specialtyController.text,
        clinicName: _clinicController.text,
        address: _addressController.text,
        schedule: _scheduleController.text,
        contact: _contactController.text,
      );
      final box = Hive.box<Doctor>('doctors');
      box.put(newDoctor.id, newDoctor);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // --- Title changes based on the mode ---
        title: Text(_isEditMode ? 'Edit Doctor Details' : 'Add a New Doctor'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Doctor\'s Name (e.g., "Suresh Patil")',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter a name.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _specialtyController,
              decoration: const InputDecoration(
                labelText: 'Specialty (e.g., "General Physician")',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter a specialty.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _clinicController,
              decoration: const InputDecoration(
                labelText: 'Clinic Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter a clinic name.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Clinic Address',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter an address.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _scheduleController,
              decoration: const InputDecoration(
                labelText: 'Schedule (Optional)',
                hintText: 'e.g., "Mon-Fri, 10am-1pm"',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Contact Number (Optional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              // --- Button text changes based on the mode ---
              child: Text(_isEditMode ? 'Update Doctor' : 'Save Doctor', style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
