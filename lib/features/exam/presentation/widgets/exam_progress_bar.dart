import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Thin animated progress bar showing how far through the exam the student is.
class ExamProgressBar extends StatelessWidget {
  final int currentQuestion; // 1-based
  final int totalQuestions;

  const ExamProgressBar({super.key, required this.currentQuestion, required this.totalQuestions});

  @override
  Widget build(BuildContext context) {
    final double progress = currentQuestion / totalQuestions;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$currentQuestion / $totalQuestions',
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.primaryDark.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }
}
