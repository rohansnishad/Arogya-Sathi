// lib/features/documents/screens/document_view_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

import '../../../core/models/medical_document.dart';

class DocumentViewScreen extends StatelessWidget {
  final MedicalDocument document;

  const DocumentViewScreen({
    super.key,
    required this.document,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a dark theme for the viewer for better contrast
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(document.title),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: PhotoView(
        // The heroTag allows for a smooth animation between screens, though we haven't
        // implemented the other end of it yet. It's good practice to have.
        heroAttributes: PhotoViewHeroAttributes(tag: document.id),
        imageProvider: FileImage(File(document.imagePath)),
        // Show a loading spinner while the image is being loaded
        loadingBuilder: (context, event) => const Center(
          child: CircularProgressIndicator(),
        ),
        // Set min and max scale for zooming
        minScale: PhotoViewComputedScale.contained * 0.8,
        maxScale: PhotoViewComputedScale.covered * 2,
      ),
    );
  }
}