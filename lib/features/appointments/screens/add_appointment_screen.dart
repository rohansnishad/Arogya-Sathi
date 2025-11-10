// lib/features/appointments/screens/add_appointment_screen.dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import '../../../core/models/appointment.dart';
import '../../../core/models/doctor.dart';
import '../../../core/models/family_member.dart';
import '../../../core/services/notification_service.dart';
// lib/features/appointments/screens/add_appointment_screen.dart



class AddAppointmentScreen extends StatefulWidget {
  final FamilyMember member;

  const AddAppointmentScreen({
    super.key,
    required this.member,
  });

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _doctorController = TextEditingController();
  final _reasonController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  // --- NEW: State for the dropdown ---
  Doctor? _selectedDoctor;
  late List<Doctor> _doctorsList;

  @override
  void initState() {
    super.initState();
    // Load the user's saved doctors from Hive
    _doctorsList = Hive.box<Doctor>('doctors').values.toList();
  }

  @override
  void dispose() {
    _doctorController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveAppointment() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields and select a date and time.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final appointmentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (appointmentDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot schedule an appointment in the past.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // --- UPDATED: Use the selected doctor's name or the text field value ---
    final doctorName = _selectedDoctor?.name ?? _doctorController.text;

    final reminderId = DateTime.now().millisecondsSinceEpoch % 2147483647;

    final newAppointment = Appointment(
      id: reminderId,
      doctorName: doctorName,
      reason: _reasonController.text,
      appointmentDateTime: appointmentDateTime,
    );

    final appointmentsBox = Hive.box<Appointment>('appointments');
    appointmentsBox.put(reminderId, newAppointment);

    widget.member.appointments?.add(newAppointment);
    widget.member.save();

    final notificationTime = appointmentDateTime.subtract(const Duration(days: 1));
    if (notificationTime.isAfter(DateTime.now())) {
      NotificationService().scheduleOneTimeNotification(
        id: reminderId,
        title: 'Appointment Reminder for ${widget.member.name}',
        body: 'You have an appointment with Dr. $doctorName tomorrow at ${DateFormat.jm().format(appointmentDateTime)}.',
        scheduledDateTime: notificationTime,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Appointment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // --- NEW: Dropdown for saved doctors ---
            if (_doctorsList.isNotEmpty) ...[
              DropdownButtonFormField<Doctor>(
                value: _selectedDoctor,
                decoration: const InputDecoration(
                  labelText: 'Select a Saved Doctor',
                  border: OutlineInputBorder(),
                ),
                items: _doctorsList.map((Doctor doctor) {
                  return DropdownMenuItem<Doctor>(
                    value: doctor,
                    child: Text('Dr. ${doctor.name} (${doctor.specialty})'),
                  );
                }).toList(),
                onChanged: (Doctor? newValue) {
                  setState(() {
                    _selectedDoctor = newValue;
                    // When a doctor is selected, we clear the manual text field
                    _doctorController.clear();
                  });
                },
              ),
              const SizedBox(height: 10),
              const Center(child: Text('OR')),
              const SizedBox(height: 10),
            ],

            // --- UPDATED: Text field is now a fallback ---
            TextFormField(
              controller: _doctorController,
              decoration: InputDecoration(
                labelText: _selectedDoctor == null ? 'Doctor\'s Name' : 'Enter a different Doctor\'s Name',
                border: const OutlineInputBorder(),
              ),
              // Disable this field if a doctor is selected from the dropdown
              enabled: _selectedDoctor == null,
              validator: (value) {
                // This field is only required if no doctor is selected from the dropdown
                if (_selectedDoctor == null && (value == null || value.isEmpty)) {
                  return 'Please enter a name or select a saved doctor.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for Visit (e.g., "Follow-up")',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.isEmpty) ? 'Please enter a reason.' : null,
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Date'),
                subtitle: Text(
                  _selectedDate != null
                      ? DateFormat.yMMMd().format(_selectedDate!)
                      : 'Not set',
                ),
                onTap: () => _selectDate(context),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time_outlined),
                title: const Text('Time'),
                subtitle: Text(
                  _selectedTime != null
                      ? _selectedTime!.format(context)
                      : 'Not set',
                ),
                onTap: () => _selectTime(context),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveAppointment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save Appointment', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
