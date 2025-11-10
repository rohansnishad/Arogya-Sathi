// lib/main.dart


import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/models/appointment.dart';
import 'core/models/doctor.dart';
import 'core/models/family_member.dart';
import 'core/models/medical_document.dart';
import 'core/models/pill_reminder.dart';
import 'core/models/symptom_log.dart';
import 'features/family_dashboard/screens/family_dashboard_screen.dart';
import 'features/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register all adapters
  Hive.registerAdapter(FamilyMemberAdapter());
  Hive.registerAdapter(MedicalDocumentAdapter());
  Hive.registerAdapter(PillReminderAdapter());
  Hive.registerAdapter(DoctorAdapter());
  Hive.registerAdapter(AppointmentAdapter());
  Hive.registerAdapter(SymptomLogAdapter()); // <-- REGISTER the new adapter

  runApp(const ArogyaSaathiApp());
}

class ArogyaSaathiApp extends StatefulWidget {
  const ArogyaSaathiApp({super.key});

  @override
  State<ArogyaSaathiApp> createState() => _ArogyaSaathiAppState();
}

class _ArogyaSaathiAppState extends State<ArogyaSaathiApp> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _openHiveBoxes();
  }

  Future<void> _openHiveBoxes() async {
    await Hive.openBox<FamilyMember>('familyMembers');
    await Hive.openBox<MedicalDocument>('medicalDocuments');
    await Hive.openBox<PillReminder>('pillReminders');
    await Hive.openBox<Doctor>('doctors');
    await Hive.openBox<Appointment>('appointments');
    await Hive.openBox<SymptomLog>('symptomLogs'); // <-- OPEN the new box
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arogya Saathi',
      theme: ThemeData(
        primarySwatch: createMaterialColor(const Color(0xFF4F6367)),
        scaffoldBackgroundColor: const Color(0xFFEEF5DB),
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4F6367),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 2.0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7A9E9F),
            foregroundColor: Colors.white,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFFE5F55),
        ),
      ),
      home: FutureBuilder(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }
          if (snapshot.hasError) {
            return Scaffold(body: Center(child: Text('Error initializing app: ${snapshot.error}')));
          }
          return const FamilyDashboardScreen();
        },
      ),
    );
  }
}

// Helper function to create a MaterialColor
MaterialColor createMaterialColor(Color color) {
  List strengths = <double>[.05];
  final swatch = <int, Color>{};
  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }
  for (var strength in strengths) {
    final double ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }
  return MaterialColor(color.value, swatch);
}
