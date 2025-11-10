// lib/features/pdf_export/services/pdf_export_service.dart

import 'dart:io';

import '../../../core/models/family_member.dart';
import '../../timeline/health_event.dart';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class PdfExportService {
  Future<void> generateAndSharePdf(FamilyMember member) async {
    final pdf = pw.Document();

    // 1. Gather and sort the health events
    final List<HealthEvent> events = [];
    member.documents?.forEach((doc) => events.add(HealthEvent(date: doc.dateAdded, type: HealthEventType.document, eventData: doc)));
    member.appointments?.forEach((appt) => events.add(HealthEvent(date: appt.appointmentDateTime, type: HealthEventType.appointment, eventData: appt)));
    member.symptomLogs?.forEach((log) => events.add(HealthEvent(date: log.dateRecorded, type: HealthEventType.symptomLog, eventData: log)));
    events.sort((a, b) => b.date.compareTo(a.date));

    // 2. Build the PDF content
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(member),
            pw.SizedBox(height: 20),
            _buildTimeline(events),
          ];
        },
      ),
    );

    // 3. Save the PDF to a temporary file
    final outputDir = await getTemporaryDirectory();
    final outputFile = File('${outputDir.path}/health_story_${member.name.replaceAll(' ', '_')}.pdf');
    await outputFile.writeAsBytes(await pdf.save());

    // 4. Share the file
    await Share.shareXFiles(
      [XFile(outputFile.path)],
      text: 'Health Story for ${member.name}',
    );
  }

  // Helper to build the PDF header
  pw.Widget _buildHeader(FamilyMember member) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Health Story for ${member.name}',
          style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Text('Relation: ${member.relation}'),
        pw.Text('Age: ${member.age} years'),
        pw.Divider(height: 20),
        pw.Text(
          'Report generated on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
          style: const pw.TextStyle(color: PdfColors.grey),
        ),
      ],
    );
  }

  // Helper to build the timeline table
  pw.Widget _buildTimeline(List<HealthEvent> events) {
    if (events.isEmpty) {
      return pw.Center(child: pw.Text('No health events recorded.'));
    }

    return pw.Table.fromTextArray(
      headers: ['Date', 'Event Type', 'Details'],
      cellAlignment: pw.Alignment.centerLeft,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(2),
        2: const pw.FlexColumnWidth(4),
      },
      data: events.map((event) {
        String eventType = '';
        String details = '';
        switch (event.type) {
          case HealthEventType.document:
            eventType = 'Document';
            details = event.eventData.title;
            break;
          case HealthEventType.appointment:
            eventType = 'Appointment';
            details = 'With Dr. ${event.eventData.doctorName} for "${event.eventData.reason}"';
            break;
          case HealthEventType.symptomLog:
            eventType = 'Symptom Log';
            details = 'Audio log recorded (${event.eventData.duration})';
            break;
        }
        return [
          DateFormat('dd MMM yyyy').format(event.date),
          eventType,
          details,
        ];
      }).toList(),
    );
  }
}
