// lib/features/reminders/screens/add_reminder_screen.dart


import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import '../../../core/models/family_member.dart';
import '../../../core/models/pill_reminder.dart';
import '../../../core/services/notification_service.dart';

class AddReminderScreen extends StatefulWidget {
  final FamilyMember member;

  const AddReminderScreen({
    super.key,
    required this.member,
  });

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicineController = TextEditingController();
  final _dosageController = TextEditingController();
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _medicineController.dispose();
    _dosageController.dispose();
    super.dispose();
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

  void _saveReminder() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedTime == null) {
      if (_selectedTime == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a time for the reminder.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Create a unique ID for the reminder and notification.
    // Using millisecondsSinceEpoch is a simple way to get a unique integer.
    final reminderId = DateTime.now().millisecondsSinceEpoch % 2147483647;

    final newReminder = PillReminder(
      id: reminderId,
      medicineName: _medicineController.text,
      dosage: _dosageController.text,
      hour: _selectedTime!.hour,
      minute: _selectedTime!.minute,
    );

    // Save the reminder to its own box
    final remindersBox = Hive.box<PillReminder>('pillReminders');
    remindersBox.put(reminderId, newReminder);

    // Add the reminder to the member's list and save the member
    widget.member.reminders?.add(newReminder);
    widget.member.save();

    // Schedule the actual notification
    NotificationService().scheduleDailyNotification(
      id: reminderId,
      title: 'Time for ${widget.member.name}\'s medicine!',
      body: 'Take ${_medicineController.text} (${_dosageController.text})',
      time: _selectedTime!,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Pill Reminder'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _medicineController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name (e.g., "Crocin")',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
              (value == null || value.isEmpty) ? 'Please enter a name.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage (e.g., "1 tablet", "5 ml")',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
              (value == null || value.isEmpty) ? 'Please enter a dosage.' : null,
            ),
            const SizedBox(height: 16),
            // --- Time Picker UI ---
            Card(
              child: ListTile(
                leading: const Icon(Icons.alarm_outlined),
                title: const Text('Time for reminder'),
                subtitle: Text(
                  _selectedTime != null
                      ? _selectedTime!.format(context)
                      : 'Not set',
                  style: TextStyle(
                    color: _selectedTime != null
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () => _selectTime(context),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveReminder,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Save Reminder', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}