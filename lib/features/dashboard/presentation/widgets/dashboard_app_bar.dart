// lib/features/dashboard/presentation/widgets/dashboard_app_bar.dart
//
// Updated to accept a nullable UserProfile instead of the old MockStudentData.
// Shows the student's real name (or "Student" while loading).

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../models/models.dart';

class DashboardAppBar extends StatelessWidget {
  final UserProfile? user;

  const DashboardAppBar({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user?.name ?? user?.nationalId ?? 'Student';
    final firstName = name.split(' ').first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello,',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.subtitleText,
                  fontSize: 14,
                ),
              ),
              Text(
                firstName,
                style: AppTextStyles.heading1.copyWith(fontSize: 22),
              ),
            ],
          ),
          // Avatar circle
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Text(
                firstName.isNotEmpty ? firstName[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
