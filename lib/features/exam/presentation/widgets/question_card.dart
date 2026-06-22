import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// White rounded card displaying the current question text.
class QuestionCard extends StatelessWidget {
  final String questionText;
  final int questionNumber;
  final int totalQuestions;

  const QuestionCard({
    super.key,
    required this.questionText,
    required this.questionNumber,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.22), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question number indicator
          Text(
            'Q$questionNumber / $totalQuestions',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          // Question text
          Text(
            questionText,
            style: AppTextStyles.bodyText.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
