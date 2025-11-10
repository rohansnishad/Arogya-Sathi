// lib/features/family_dashboard/screens/family_dashboard_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/models/family_member.dart';
import '../../../core/services/notification_service.dart';
import '../../backup_restore/services/settings_screen.dart';
import '../../health_schemes/services/health_schemes_screen.dart';
import '../../my_doctors/screens/my_doctors_screen.dart';
import '../../nearby_search/nearby_facilities_screen.dart';
import '../widgets/family_member_card.dart';
import '../widgets/health_metric_chart.dart';
import 'add_member_screen.dart' show AddMemberScreen;

// lib/features/family_dashboard/screens/family_dashboard_screen.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'member_detail_screen.dart';

class FamilyDashboardScreen extends StatefulWidget {
  const FamilyDashboardScreen({super.key});

  @override
  State<FamilyDashboardScreen> createState() => _FamilyDashboardScreenState();
}

class _FamilyDashboardScreenState extends State<FamilyDashboardScreen> {
  final Box<FamilyMember> familyMemberBox = Hive.box<FamilyMember>('familyMembers');
  // --- NEW: State to track the currently selected main member ---
  String? _activeMemberId;

  void _navigateToAddMember(BuildContext context) {
    Navigator.of(context).pop(); // Close drawer
    Navigator.of(context).push(
      MaterialPageRoute(builder: (ctx) => const AddMemberScreen(memberToEdit: null)),
    );
  }

  void _navigateToEditMember(BuildContext context, FamilyMember member) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AddMemberScreen(memberToEdit: member),
      ),
    );
  }

  void _navigateToDetails(BuildContext context, FamilyMember member) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => MemberDetailScreen(memberId: member.id),
      ),
    );
  }

  void _deleteFamilyMember(FamilyMember member) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete ${member.name}?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              await member.delete();
              // If the deleted member was the active one, reset the view
              if (member.id == _activeMemberId) {
                setState(() {
                  _activeMemberId = null;
                });
              }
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
      backgroundColor: const Color(0xFFF0F4F8), // Light background from design
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.black),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: _buildDrawer(context),
      body: ValueListenableBuilder(
        valueListenable: familyMemberBox.listenable(),
        builder: (context, Box<FamilyMember> box, _) {
          final members = box.values.toList();

          if (members.isEmpty) {
            return const Center(
              child: Text(
                'No family members added yet.\nOpen the menu to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          // Set the first member as active if none is selected
          if (_activeMemberId == null && members.isNotEmpty) {
            _activeMemberId = members.first.id;
          }

          final activeMember = members.firstWhere((m) => m.id == _activeMemberId, orElse: () => members.first);
          final otherMembers = members.where((m) => m.id != _activeMemberId).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                _buildMainMemberCard(activeMember),
                const SizedBox(height: 20),
                ...otherMembers.map((member) => _buildSmallMemberCard(member)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainMemberCard(FamilyMember member) {
    return GestureDetector(
      onDoubleTap: () => _navigateToDetails(context, member),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F2E8), // Light green background
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Top section with picture and edit/delete
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.black54),
                  onPressed: () => _navigateToEditMember(context, member),
                ),
                CircleAvatar(
                  radius: 50,
                  backgroundImage: _getImageProvider(member.profileImagePath),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  onPressed: () => _deleteFamilyMember(member),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Name and details
            Text(member.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'serif')),
            Text(member.relation, style: const TextStyle(fontSize: 16, color: Colors.black54)),
            Text('${member.age} years old', style: const TextStyle(fontSize: 16, color: Colors.black54)),
            const SizedBox(height: 20),
            // Health Metric Charts
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  HealthMetricChart(
                    value: member.steps.toDouble(),
                    maxValue: 10000, // Example max value for steps
                    label: 'Steps',
                    color: Colors.blue,
                  ),
                  HealthMetricChart(
                    value: member.bloodPressureSystolic.toDouble(),
                    maxValue: 180, // Example max value for BP
                    label: 'BP (Sys)',
                    color: Colors.green,
                  ),
                  HealthMetricChart(
                    value: member.sugarLevel.toDouble(),
                    maxValue: 200, // Example max value for sugar
                    label: 'Sugar',
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallMemberCard(FamilyMember member) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeMemberId = member.id;
        });
      },
      onDoubleTap: () => _navigateToDetails(context, member),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: _getImageProvider(member.profileImagePath),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('${member.relation} • ${member.age} years old', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.grey, size: 20),
                onPressed: () => _navigateToEditMember(context, member),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                onPressed: () => _deleteFamilyMember(member),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('/')) {
      return FileImage(File(path));
    }
    return AssetImage(path);
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF4F6367)),
            child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Family Member'),
            onTap: () => _navigateToAddMember(context),
          ),
          ListTile(
            leading: const Icon(Icons.medical_services_outlined),
            title: const Text('My Doctors'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const MyDoctorsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: const Text('Health Schemes'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const HealthSchemesScreen()));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings (Backup & Restore)'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const SettingsScreen()));
            },
          ),
        ],
      ),
    );
  }
}

