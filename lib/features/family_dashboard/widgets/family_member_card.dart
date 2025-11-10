// lib/features/family_dashboard/widgets/family_member_card.dart

import 'dart:io';
import 'package:flutter/material.dart';

import '../../../core/models/family_member.dart';
import '../screens/member_detail_screen.dart';

class FamilyMemberCard extends StatelessWidget {
  final FamilyMember member;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const FamilyMemberCard({
    super.key,
    required this.member,
    required this.onDelete,
    required this.onEdit,
  });

  ImageProvider _getImageProvider(String path) {
    if (path.startsWith('/')) {
      return FileImage(File(path));
    } else {
      return AssetImage(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => MemberDetailScreen(memberId: member.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30.0,
                backgroundImage: _getImageProvider(member.profileImagePath),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4F6367),
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      '${member.relation} • ${member.age} years old',
                      style: TextStyle(
                        fontSize: 14.0,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8.0),
              IconButton(
                icon: Icon(Icons.edit_outlined, color: Theme.of(context).primaryColor),
                tooltip: 'Edit Member',
                onPressed: onEdit,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                color: Colors.red.shade400,
                tooltip: 'Delete Member',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
