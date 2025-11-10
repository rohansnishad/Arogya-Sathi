// lib/features/backup_restore/services/backup_restore_service.dart

import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';


class BackupRestoreService {
  final List<String> _boxNames = [
    'familyMembers',
    'medicalDocuments',
    'pillReminders',
    'doctors',
    'appointments',
    'symptomLogs',
  ];

  /// Finds all Hive files, zips them, and shares the zip file.
  Future<void> backupData() async {
    // 1. Close all boxes to ensure data is flushed to disk
    await Hive.close();

    // 2. Get the path to the app's documents directory where Hive stores files
    final appDir = await getApplicationDocumentsDirectory();
    final hivePath = appDir.path;

    // 3. Create a list of all Hive files (.hive and .lock)
    final List<File> hiveFiles = [];
    for (var boxName in _boxNames) {
      final hiveFile = File('$hivePath/$boxName.hive');
      if (await hiveFile.exists()) {
        hiveFiles.add(hiveFile);
      }
      final lockFile = File('$hivePath/$boxName.lock');
      if (await lockFile.exists()) {
        hiveFiles.add(lockFile);
      }
    }

    if (hiveFiles.isEmpty) {
      throw Exception('No data found to back up.');
    }

    // 4. Create a zip file in a temporary directory
    final tempDir = await getTemporaryDirectory();
    final backupPath = '${tempDir.path}/arogya_saathi_backup_${DateTime.now().toIso8601String()}.zip';
    final encoder = ZipFileEncoder();
    encoder.create(backupPath);
    for (var file in hiveFiles) {
      await encoder.addFile(file);
    }
    encoder.close();

    // 5. Share the created zip file
    await Share.shareXFiles(
      [XFile(backupPath)],
      text: 'Arogya Saathi Data Backup',
    );

    // 6. Re-open all boxes so the app can continue to function
    // Note: A full app restart after backup is safer, but this allows continuation.
    // We will re-initialize them in the main.dart logic on next startup.
  }

  /// Allows the user to pick a backup file and restores the data.
  /// Returns true if the restore was successful and the app needs a restart.
  Future<bool> restoreData() async {
    // 1. Let the user pick a backup zip file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );

    if (result == null || result.files.single.path == null) {
      // User cancelled the picker
      return false;
    }

    final backupFile = File(result.files.single.path!);

    // 2. Close all Hive boxes before overwriting files
    await Hive.close();

    // 3. Get the destination path
    final appDir = await getApplicationDocumentsDirectory();
    final hivePath = appDir.path;

    // 4. Unzip the backup file into the app's directory
    final inputStream = InputFileStream(backupFile.path);
    final archive = ZipDecoder().decodeBuffer(inputStream);
    for (final file in archive) {
      final filename = file.name;
      if (file.isFile) {
        final data = file.content as List<int>;
        final restoredFile = File('$hivePath/$filename');
        await restoredFile.writeAsBytes(data);
      }
    }

    // 5. The restore is complete. Signal that a restart is needed.
    return true;
  }
}
