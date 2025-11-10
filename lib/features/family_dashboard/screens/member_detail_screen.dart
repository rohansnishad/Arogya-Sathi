// lib/features/family_dashboard/screens/member_detail_screen.dart

import 'dart:io';

import '../../../core/models/appointment.dart';
import '../../../core/models/family_member.dart';
import '../../../core/models/medical_document.dart';
import '../../../core/models/pill_reminder.dart';
import '../../../core/models/symptom_log.dart';
import '../../../core/services/notification_service.dart';
import '../../appointments/screens/add_appointment_screen.dart';
import '../../documents/screens/add_document_screen.dart';
import '../../documents/screens/document_view_screen.dart';
import '../../pdf_export/services/pdf_export_service.dart';
import '../../reminders/screens/add_reminder_screen.dart';
import '../../symptom_logger/screens/symptom_logger_screen.dart';
import '../../timeline/health_event.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

class MemberDetailScreen extends StatefulWidget {
  final String memberId;
  const MemberDetailScreen({super.key, required this.memberId});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _initializeMemberLists();

    // --- AUDIO FIX: Set player mode for better performance with short clips ---
    _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _initializeMemberLists() {
    final membersBox = Hive.box<FamilyMember>('familyMembers');
    final member = membersBox.get(widget.memberId)!;
    bool needsSave = false;
    if (member.documents == null) {
      member.documents = HiveList(Hive.box<MedicalDocument>('medicalDocuments'));
      needsSave = true;
    }
    if (member.reminders == null) {
      member.reminders = HiveList(Hive.box<PillReminder>('pillReminders'));
      needsSave = true;
    }
    if (member.appointments == null) {
      member.appointments = HiveList(Hive.box<Appointment>('appointments'));
      needsSave = true;
    }
    if (member.symptomLogs == null) {
      member.symptomLogs = HiveList(Hive.box<SymptomLog>('symptomLogs'));
      needsSave = true;
    }
    if (needsSave) {
      member.save();
    }
  }

  Future<void> _exportToPdf(FamilyMember member) async {
    setState(() {
      _isExporting = true;
    });
    try {
      await PdfExportService().generateAndSharePdf(member);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export PDF: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  // --- AUDIO FIX: Added better error handling and user feedback ---
  Future<void> _playRecording(String path) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(DeviceFileSource(path));
    } catch (e) {
      print('Error playing recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not play audio file. It may be corrupt or in an unsupported format.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<FamilyMember>('familyMembers').listenable(keys: [widget.memberId]),
      builder: (context, Box<FamilyMember> box, _) {
        final member = box.get(widget.memberId)!;

        return Scaffold(
          appBar: AppBar(
            title: Text(member.name),
            actions: [
              if (_isExporting)
                const Center(child: Padding(padding: EdgeInsets.only(right: 16.0), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white))))
              else
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  tooltip: 'Export Health Story as PDF',
                  onPressed: () => _exportToPdf(member),
                ),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabs: const [
                Tab(icon: Icon(Icons.timeline), text: 'Timeline'),
                Tab(icon: Icon(Icons.description_outlined), text: 'Documents'),
                Tab(icon: Icon(Icons.alarm_outlined), text: 'Reminders'),
                Tab(icon: Icon(Icons.event_note_outlined), text: 'Appointments'),
                Tab(icon: Icon(Icons.mic_outlined), text: 'Symptoms'),
              ],
            ),
          ),
          floatingActionButton: _buildSmartFab(member),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(radius: 40, backgroundImage: _getImageProvider(member.profileImagePath)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(member.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text('${member.relation} • ${member.age} years', style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTimelineList(member),
                    _buildDocumentsList(member.documents?.toList() ?? []),
                    _buildRemindersList(member, member.reminders?.toList() ?? []),
                    _buildAppointmentsList(member.appointments?.toList() ?? []),
                    _buildSymptomLogsList(member.symptomLogs?.toList() ?? []),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget? _buildSmartFab(FamilyMember member) {
    if (_tabController.index == 0) return null;
    return FloatingActionButton.extended(
      onPressed: () {
        switch (_tabController.index) {
          case 1: Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => AddDocumentScreen(member: member))); break;
          case 2: Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => AddReminderScreen(member: member))); break;
          case 3: Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => AddAppointmentScreen(member: member))); break;
          case 4: Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => SymptomLoggerScreen(member: member))); break;
        }
      },
      label: Text(_getFabLabel()),
      icon: Icon(_getFabIcon()),
    );
  }

  String _getFabLabel() {
    switch (_tabController.index) {
      case 1: return 'Add Document';
      case 2: return 'Add Reminder';
      case 3: return 'Add Appointment';
      case 4: return 'Record Symptom';
      default: return '';
    }
  }

  IconData _getFabIcon() {
    return _tabController.index == 4 ? Icons.mic_none_rounded : Icons.add_rounded;
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('/')) {
      return FileImage(File(path));
    } else {
      return AssetImage(path);
    }
  }

  Widget _buildTimelineList(FamilyMember member) {
    final List<HealthEvent> events = [];
    member.documents?.forEach((doc) => events.add(HealthEvent(date: doc.dateAdded, type: HealthEventType.document, eventData: doc)));
    member.appointments?.forEach((appt) => events.add(HealthEvent(date: appt.appointmentDateTime, type: HealthEventType.appointment, eventData: appt)));
    member.symptomLogs?.forEach((log) => events.add(HealthEvent(date: log.dateRecorded, type: HealthEventType.symptomLog, eventData: log)));
    events.sort((a, b) => b.date.compareTo(a.date));

    if (events.isEmpty) {
      return const Center(child: Text('No health events recorded yet.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return _buildTimelineTile(event);
      },
    );
  }

  Widget _buildTimelineTile(HealthEvent event) {
    IconData icon;
    String title;
    String subtitle;
    VoidCallback? onTap;

    switch (event.type) {
      case HealthEventType.document:
        final doc = event.eventData as MedicalDocument;
        icon = Icons.description_outlined;
        title = doc.title;
        subtitle = 'Document Added';
        onTap = () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => DocumentViewScreen(document: doc)));
        break;
      case HealthEventType.appointment:
        final appt = event.eventData as Appointment;
        icon = Icons.event_note_outlined;
        title = 'Appointment with Dr. ${appt.doctorName}';
        subtitle = appt.reason;
        onTap = null;
        break;
      case HealthEventType.symptomLog:
        final log = event.eventData as SymptomLog;
        icon = Icons.mic_outlined;
        title = 'Symptom Log Recorded';
        subtitle = 'Duration: ${log.duration}';
        onTap = () => _playRecording(log.audioFilePath);
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF4F6367)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text(DateFormat('dd MMM yyyy').format(event.date)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDocumentsList(List<MedicalDocument> documents) {
    documents.sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    if (documents.isEmpty) return const Center(child: Text('No documents added yet.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final doc = documents[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => DocumentViewScreen(document: doc))),
            leading: const Icon(Icons.description_outlined, color: Color(0xFF4F6367)),
            title: Text(doc.title),
            subtitle: Text(doc.documentType),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: Colors.red.shade400,
              onPressed: () => _deleteDocument(doc),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRemindersList(FamilyMember member, List<PillReminder> reminders) {
    if (reminders.isEmpty) return const Center(child: Text('No pill reminders set.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final reminder = reminders[index];
        final time = TimeOfDay(hour: reminder.hour, minute: reminder.minute);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(reminder.medicineName),
            subtitle: Text('${reminder.dosage} at ${time.format(context)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: reminder.isActive,
                  onChanged: (bool value) {
                    reminder.isActive = value;
                    reminder.save();
                    if (value) {
                      NotificationService().scheduleDailyNotification(id: reminder.id, title: 'Time for ${member.name}\'s medicine!', body: 'Take ${reminder.medicineName} (${reminder.dosage})', time: time);
                    } else {
                      NotificationService().cancelNotification(reminder.id);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: Colors.red.shade400,
                  onPressed: () => _deleteReminder(reminder),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppointmentsList(List<Appointment> appointments) {
    appointments.sort((a, b) => a.appointmentDateTime.compareTo(b.appointmentDateTime));
    if (appointments.isEmpty) return const Center(child: Text('No appointments scheduled.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const Icon(Icons.event_available_outlined, color: Color(0xFF4F6367)),
            title: Text('Dr. ${appointment.doctorName}'),
            subtitle: Text(appointment.reason),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(DateFormat('dd MMM yyyy').format(appointment.appointmentDateTime)),
                Text(DateFormat.jm().format(appointment.appointmentDateTime)),
              ],
            ),
            onLongPress: () => _deleteAppointment(appointment),
          ),
        );
      },
    );
  }

  Widget _buildSymptomLogsList(List<SymptomLog> logs) {
    logs.sort((a, b) => b.dateRecorded.compareTo(a.dateRecorded));
    if (logs.isEmpty) return const Center(child: Text('No symptom logs recorded yet.', style: TextStyle(fontSize: 16, color: Colors.grey)));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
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

  void _deleteAppointment(Appointment appointment) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete the appointment with Dr. ${appointment.doctorName}?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFE5F55))),
            onPressed: () {
              NotificationService().cancelNotification(appointment.id);
              appointment.delete();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  void _deleteDocument(MedicalDocument document) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete the document "${document.title}"?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFE5F55))),
            onPressed: () async {
              try {
                final imageFile = File(document.imagePath);
                if (await imageFile.exists()) {
                  await imageFile.delete();
                }
              } catch (e) {
                print('Error deleting document file: $e');
              }
              await document.delete();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  void _deleteReminder(PillReminder reminder) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete the reminder for ${reminder.medicineName}?'),
        actions: [
          TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop()),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFE5F55))),
            onPressed: () {
              NotificationService().cancelNotification(reminder.id);
              reminder.delete();
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }
}