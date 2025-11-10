// lib/features/family_dashboard/screens/add_member_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/models/family_member.dart';
// lib/features/family_dashboard/screens/add_member_screen.dart



class AddMemberScreen extends StatefulWidget {
  final FamilyMember? memberToEdit;

  const AddMemberScreen({
    super.key,
    this.memberToEdit,
  });

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _relationController = TextEditingController();
  final _ageController = TextEditingController();
  // --- NEW: Controllers for health data ---
  final _stepsController = TextEditingController();
  final _bpSystolicController = TextEditingController();
  final _bpDiastolicController = TextEditingController();
  final _sugarController = TextEditingController();

  File? _selectedImage;
  String? _existingImagePath;
  late bool _isEditMode;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.memberToEdit != null;

    if (_isEditMode) {
      final member = widget.memberToEdit!;
      _nameController.text = member.name;
      _relationController.text = member.relation;
      _ageController.text = member.age.toString();
      _existingImagePath = member.profileImagePath;
      // --- NEW: Pre-fill health data fields ---
      _stepsController.text = member.steps.toString();
      _bpSystolicController.text = member.bloodPressureSystolic.toString();
      _bpDiastolicController.text = member.bloodPressureDiastolic.toString();
      _sugarController.text = member.sugarLevel.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _ageController.dispose();
    // --- NEW: Dispose new controllers ---
    _stepsController.dispose();
    _bpSystolicController.dispose();
    _bpDiastolicController.dispose();
    _sugarController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final familyMembersBox = Hive.box<FamilyMember>('familyMembers');

    if (_isEditMode) {
      final member = widget.memberToEdit!;
      member.name = _nameController.text;
      member.relation = _relationController.text;
      member.age = int.parse(_ageController.text);
      if (_selectedImage != null) {
        member.profileImagePath = _selectedImage!.path;
      }
      // --- NEW: Update health data ---
      member.steps = int.tryParse(_stepsController.text) ?? 0;
      member.bloodPressureSystolic = int.tryParse(_bpSystolicController.text) ?? 120;
      member.bloodPressureDiastolic = int.tryParse(_bpDiastolicController.text) ?? 80;
      member.sugarLevel = int.tryParse(_sugarController.text) ?? 90;
      member.save();
    } else {
      final imagePath = _selectedImage?.path ?? 'assets/images/male_avatar.png';
      final newMember = FamilyMember(
        id: DateTime.now().toString(),
        name: _nameController.text,
        relation: _relationController.text,
        age: int.parse(_ageController.text),
        profileImagePath: imagePath,
        // --- NEW: Save health data for new members ---
        steps: int.tryParse(_stepsController.text) ?? 0,
        bloodPressureSystolic: int.tryParse(_bpSystolicController.text) ?? 120,
        bloodPressureDiastolic: int.tryParse(_bpDiastolicController.text) ?? 80,
        sugarLevel: int.tryParse(_sugarController.text) ?? 90,
      );
      familyMembersBox.put(newMember.id, newMember);
    }

    Navigator.of(context).pop();
  }

  ImageProvider _getImageProvider() {
    if (_selectedImage != null) {
      return FileImage(_selectedImage!);
    }
    if (_isEditMode && _existingImagePath != null) {
      if (_existingImagePath!.startsWith('/')) {
        return FileImage(File(_existingImagePath!));
      } else {
        return AssetImage(_existingImagePath!);
      }
    }
    return const AssetImage('assets/images/male_avatar.png');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Family Member' : 'Add New Family Member'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _getImageProvider(),
                    child: _selectedImage == null && _existingImagePath == null
                        ? Icon(Icons.camera_alt_outlined, size: 40, color: Colors.grey[600])
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _relationController,
                decoration: const InputDecoration(labelText: 'Relation', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter the relation.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: 'Age', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) => (value == null || value.isEmpty) ? 'Please enter an age.' : null,
              ),

              // --- NEW: Health Data Form Fields ---
              const SizedBox(height: 24),
              Text('Health Metrics (Optional)', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stepsController,
                decoration: const InputDecoration(labelText: 'Daily Steps Goal', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bpSystolicController,
                      decoration: const InputDecoration(labelText: 'BP Systolic', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _bpDiastolicController,
                      decoration: const InputDecoration(labelText: 'BP Diastolic', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _sugarController,
                decoration: const InputDecoration(labelText: 'Sugar Level (mg/dL)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0)),
                child: Text(_isEditMode ? 'Update Member' : 'Save Member', style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
