// Debugged version with explicit button visibility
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
        print("Image picked: ${pickedFile.path}"); // Debug log
        setState(() {
          _selectedImage = File(pickedFile.path);
          _titleController.clear();
          _doctorNameController.clear();
        });
        print("Selected image set: ${_selectedImage?.path}"); // Debug log
      } else {
        print("No image selected"); // Debug log
      }
    } catch (e) {
      print("Error picking image: $e"); // Debug log
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _scanWithAI() async {
    print("Scan with AI button pressed"); // Debug log

    if (_selectedImage == null) {
      print("No image selected for scanning"); // Debug log
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an image first')),
        );
      }
      return;
    }

    if (_isScanning) {
      print("Already scanning, ignoring button press"); // Debug log
      return;
    }

    setState(() {
      _isScanning = true;
    });

    try {
      const String apiKey = "AIzaSyBqy8DB25j3scwMTn3SWlDzD5S_O71ggyY"; // Replace with your actual API key

      if (apiKey == "AIzaSyBqy8DB25j3scwMTn3SWlDzD5S_O71ggyY") {
        throw Exception("Please set your Gemini API key");
      }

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

      print("Making API request..."); // Debug log
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: requestBody,
      );

      print("API Response Status: ${response.statusCode}"); // Debug log
      print("API Response Body: ${response.body}"); // Debug log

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
        throw Exception('Failed to get response from AI. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("AI Scan error: $e"); // Debug log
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
    // Debug log to check image state
    print("Build called - Selected image: ${_selectedImage?.path}");
    print("Is scanning: $_isScanning");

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
                // Image container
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

                // Debug text to show current state
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Debug Info:\nImage selected: ${_selectedImage != null}\nScanning: $_isScanning',
                    style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
                const SizedBox(height: 16),

                // Form fields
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

                // Save button
                ElevatedButton(
                  onPressed: _saveForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Document', style: TextStyle(fontSize: 16)),
                ),

                // AI Scan button - ALWAYS VISIBLE FOR DEBUGGING
                const SizedBox(height: 10),

                // Show button state for debugging
                Text(
                  'Button should be visible: ${_selectedImage != null}',
                  style: const TextStyle(fontSize: 12, color: Colors.blue),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // AI Scan button with explicit visibility
                _isScanning
                    ? Container(
                  padding: const EdgeInsets.all(16),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('Scanning with AI...'),
                    ],
                  ),
                )
                    : OutlinedButton.icon(
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scan with AI to fill details'),
                  onPressed: _selectedImage != null ? _scanWithAI : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    foregroundColor: _selectedImage != null
                        ? const Color(0xFFFE5F55)
                        : Colors.grey,
                    side: BorderSide(
                      color: _selectedImage != null
                          ? const Color(0xFFFE5F55)
                          : Colors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}