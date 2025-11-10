// lib/features/documents/screens/add_document_screen.dart

import 'dart:convert';
import 'dart:io';


import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/models/doctor.dart';
import '../../../core/models/family_member.dart';
import '../../../core/models/medical_document.dart';

class AddDocumentScreen extends StatefulWidget {
  final FamilyMember member;

  const AddDocumentScreen({
    super.key,
    required this.member,
  });

  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _docTypeController = TextEditingController();
  final _doctorNameController = TextEditingController();
  File? _selectedImage;
  bool _isScanning = false;

  @override
  void dispose() {
    _titleController.dispose();
    _docTypeController.dispose();
    _doctorNameController.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (builder) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Photo Library'),
                  onTap: () {
                    _pickImage(ImageSource.gallery);
                    Navigator.of(context).pop();
                  }),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _titleController.clear();
          _doctorNameController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _scanWithAI() async {
    if (_selectedImage == null || _isScanning) return;

    setState(() {
      _isScanning = true;
    });

    try {
      const String apiKey = "AIzaSyBqy8DB25j3scwMTn3SWlDzD5S_O71ggyY";

      final Uri url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro-vision:generateContent?key=$apiKey'
      );

      final imageBytes = await _selectedImage!.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final prompt = "Analyze this image of a medical prescription or report. Extract only two pieces of information: the doctor's name and a suitable title for the document (e.g., 'Prescription - 19 Jul 2025' or 'Blood Test Report'). Format the output as a clean JSON object with keys 'doctor_name' and 'title'. If you cannot find the information, return empty strings.";

      final requestBody = jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt},
              {
                "inline_data": {
                  "mime_type": "image/jpeg",
                  "data": base64Image
                }
              }
            ]
          }
        ]
      });

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        final generatedText = responseBody['candidates'][0]['content']['parts'][0]['text'];
        final cleanedText = generatedText.replaceAll('```json', '').replaceAll('```', '').trim();
        final extractedData = jsonDecode(cleanedText);

        setState(() {
          _titleController.text = extractedData['title'] ?? '';
          _doctorNameController.text = extractedData['doctor_name'] ?? '';
          _docTypeController.text = _titleController.text.toLowerCase().contains('prescription')
              ? 'Prescription'
              : 'Lab Report';
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ AI scan completed successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        final errorBody = jsonDecode(response.body);
        final errorMessage = errorBody['error']?['message'] ?? 'Unknown API error';
        throw Exception('API Error: $errorMessage');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI Scan Failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }

  void _saveForm() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedImage == null) {
      if (_selectedImage == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a document image.')),
        );
      }
      return;
    }

    String? doctorId;
    final doctorName = _doctorNameController.text.trim();

    if (doctorName.isNotEmpty) {
      final doctorsBox = Hive.box<Doctor>('doctors');
      Doctor? existingDoctor;
      try {
        existingDoctor = doctorsBox.values.firstWhere(
                (doc) => doc.name.toLowerCase() == doctorName.toLowerCase()
        );
      } catch (e) {
        existingDoctor = null;
      }

      if (existingDoctor != null) {
        doctorId = existingDoctor.id;
      } else {
        final newDoctor = Doctor(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: doctorName,
          specialty: '',
          clinicName: '',
          address: '',
          schedule: '',
          contact: '',
        );
        await doctorsBox.put(newDoctor.id, newDoctor);
        doctorId = newDoctor.id;
      }
    }

    final newDocument = MedicalDocument(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      documentType: _docTypeController.text,
      dateAdded: DateTime.now(),
      imagePath: _selectedImage!.path,
      doctorId: doctorId,
    );

    final documentsBox = Hive.box<MedicalDocument>('medicalDocuments');
    await documentsBox.put(newDocument.id, newDocument);
    widget.member.documents?.add(newDocument);
    await widget.member.save();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Document'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: _showImagePickerOptions,
                  child: Container(
                    height: 250,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.shade200,
                    ),
                    child: _selectedImage != null
                        ? Image.file(_selectedImage!, fit: BoxFit.cover)
                        : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Tap to add a document'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Document Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a title.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _docTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Document Type',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a type.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _doctorNameController,
                  decoration: const InputDecoration(
                    labelText: 'Prescribing Doctor (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Document', style: TextStyle(fontSize: 16)),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(height: 10),
                  _isScanning
                      ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
                      : OutlinedButton.icon(
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: const Text('Scan with AI to fill details'),
                    onPressed: _scanWithAI,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      foregroundColor: const Color(0xFFFE5F55),
                      side: const BorderSide(color: Color(0xFFFE5F55)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
