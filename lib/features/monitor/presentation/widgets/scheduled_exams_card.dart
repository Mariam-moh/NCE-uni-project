// lib/features/monitor/presentation/widgets/scheduled_exams_card.dart
//
// Updated to show real active-session count from the API instead of mock exams.

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

class ScheduledExamsCard extends StatelessWidget {
  final int activeSessionCount;
  final bool isLoading;

  const ScheduledExamsCard({
    super.key,
    required this.activeSessionCount,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Live Monitoring',
                style: AppTextStyles.heading1.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 16),
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: CircularProgressIndicator(),
                  ),
                )
              else
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.people_outline_rounded,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$activeSessionCount',
                          style: AppTextStyles.heading1.copyWith(fontSize: 28),
                        ),
                        Text(
                          'Active exam sessions right now',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.subtitleText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
