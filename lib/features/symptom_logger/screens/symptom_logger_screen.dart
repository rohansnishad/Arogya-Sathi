// lib/features/symptom_logger/screens/symptom_logger_screen.dart

import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/models/family_member.dart';
import '../../../core/models/symptom_log.dart';

class SymptomLoggerScreen extends StatefulWidget {
  final FamilyMember member;

  const SymptomLoggerScreen({super.key, required this.member});

  @override
  State<SymptomLoggerScreen> createState() => _SymptomLoggerScreenState();
}

class _SymptomLoggerScreenState extends State<SymptomLoggerScreen> {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String? _currentRecordingPath;
  Timer? _timer;
  int _recordDuration = 0;

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        _currentRecordingPath = '${dir.path}/symptom_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(const RecordConfig(), path: _currentRecordingPath!);

        setState(() {
          _isRecording = true;
        });
        _startTimer();
      }
    } catch (e) {
      print('Error starting recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      _stopTimer();

      if (path != null) {
        final newLog = SymptomLog(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          audioFilePath: path,
          dateRecorded: DateTime.now(),
          duration: _formatDuration(_recordDuration),
        );

        final box = Hive.box<SymptomLog>('symptomLogs');
        await box.put(newLog.id, newLog);

        // Ensure the list exists before adding
        if (widget.member.symptomLogs == null) {
          widget.member.symptomLogs = HiveList(box);
        }
        widget.member.symptomLogs!.add(newLog);
        await widget.member.save();
      }
    } catch (e) {
      print('Error stopping recording: $e');
    } finally {
      setState(() {
        _isRecording = false;
        _recordDuration = 0;
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() {
        _recordDuration++;
      });
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  String _formatDuration(int seconds) {
    final min = seconds ~/ 60;
    final sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  Future<void> _playRecording(String path) async {
    try {
      await _audioPlayer.play(DeviceFileSource(path));
    } catch (e) {
      print('Error playing recording: $e');
    }
  }

  void _deleteLog(SymptomLog log) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this symptom log?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFE5F55))),
            onPressed: () async {
              try {
                final audioFile = File(log.audioFilePath);
                if (await audioFile.exists()) {
                  await audioFile.delete();
                }
              } catch (e) {
                print('Error deleting audio file: $e');
              }
              await log.delete();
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
        title: const Text('Symptom Voice Logger'),
      ),
      body: Column(
        children: [
          // Recording Section
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            child: Column(
              children: [
                Text(
                  _isRecording ? 'Recording...' : 'Tap the microphone to record symptoms',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _isRecording ? _stopRecording : _startRecording,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _isRecording ? Colors.red.shade400 : Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Icon(
                      _isRecording ? Icons.stop_rounded : Icons.mic_none_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (_isRecording)
                  Text(
                    _formatDuration(_recordDuration),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),

          // List of Recordings
          Expanded(
            // --- THE FIX: Listen to the box, filtered by the member's key ---
            child: ValueListenableBuilder(
              valueListenable: Hive.box<FamilyMember>('familyMembers').listenable(keys: [widget.member.id]),
              builder: (context, Box<FamilyMember> box, _) {
                // Get the most up-to-date member object
                final member = box.get(widget.member.id)!;
                // --- THE FIX: Use null-aware operator and provide a default empty list ---
                final logs = member.symptomLogs?.toList() ?? [];
                logs.sort((a, b) => b.dateRecorded.compareTo(a.dateRecorded));

                if (logs.isEmpty) {
                  return const Center(
                    child: Text('No symptom logs recorded yet.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.multitrack_audio_rounded, color: Color(0xFF4F6367)),
                        title: Text('Symptom Log - ${DateFormat('dd MMM yyyy').format(log.dateRecorded)}'),
                        subtitle: Text('Duration: ${log.duration}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_arrow_rounded, color: Colors.green),
                              onPressed: () => _playRecording(log.audioFilePath),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                              onPressed: () => _deleteLog(log),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
