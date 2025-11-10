// lib/features/backup_restore/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'backup_restore_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _backupService = BackupRestoreService();
  bool _isBackingUp = false;
  bool _isRestoring = false;

  Future<void> _handleBackup() async {
    setState(() {
      _isBackingUp = true;
    });
    try {
      await _backupService.backupData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBackingUp = false;
        });
      }
    }
  }

  Future<void> _handleRestore() async {
    setState(() {
      _isRestoring = true;
    });
    try {
      final success = await _backupService.restoreData();
      if (success && mounted) {
        // Show a dialog to inform the user they need to restart the app
        await showDialog(
          context: context,
          barrierDismissible: false, // User must tap the button
          builder: (ctx) => AlertDialog(
            title: const Text('Restore Complete'),
            content: const Text('Your data has been restored successfully. The app will now close. Please reopen it to see your restored data.'),
            actions: [
              TextButton(
                child: const Text('OK'),
                onPressed: () {
                  // This closes the app. The user must manually reopen it.
                  SystemNavigator.pop();
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRestoring = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Management',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Save your app data to a file that you can store safely or use to transfer your data to a new device.',
              style: TextStyle(color: Colors.grey, fontSize: 15),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: _isBackingUp
                    ? const CircularProgressIndicator()
                    : const Icon(Icons.backup_outlined, size: 28),
                title: const Text('Backup Data', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Save all your data to a zip file.'),
                onTap: _isBackingUp || _isRestoring ? null : _handleBackup,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: _isRestoring
                    ? const CircularProgressIndicator()
                    : const Icon(Icons.restore_page_outlined, size: 28),
                title: const Text('Restore Data', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Load data from a backup file.'),
                onTap: _isBackingUp || _isRestoring ? null : _handleRestore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}