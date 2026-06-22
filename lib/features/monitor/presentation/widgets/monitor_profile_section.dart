// lib/features/monitor/presentation/widgets/monitor_profile_section.dart
//
// Updated to accept UserProfile? instead of MockMonitorModel.

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../models/models.dart';

class MonitorProfileSection extends StatelessWidget {
  final UserProfile? user;

  const MonitorProfileSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final name = user?.name ?? user?.nationalId ?? 'Monitor';
    final initials = _initials(name);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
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
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.subtitleText,
                  fontSize: 13,
                ),
              ),
              Text(
                name.split(' ').first,
                style: AppTextStyles.heading1.copyWith(fontSize: 20),
              ),
              if (user != null)
                Text(
                  user!.nationalId,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.subtitleText,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }
}
