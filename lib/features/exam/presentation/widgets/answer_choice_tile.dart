// lib/features/exam/presentation/widgets/answer_choice_tile.dart
//
// MCQ answer tile: shows a letter label (A/B/C/D) on the left,
// the choice text on the right. Animates selection with teal highlight.

import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class AnswerChoiceTile extends StatelessWidget {
  final String label;       // "A", "B", "C", "D" …
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const AnswerChoiceTile({
    super.key,
    required this.label,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryDark.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryDark
                : AppColors.primaryDark.withValues(alpha: 0.22),
            width: isSelected ? 1.8 : 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Letter badge ─────────────────────────────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? AppColors.primaryDark
                    : AppColors.primaryDark.withValues(alpha: 0.10),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : AppColors.primaryDark,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // ── Choice text ───────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  text,
                  style: AppTextStyles.bodyText.copyWith(
                    fontSize: 14.5,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primaryDark
                        : AppColors.darkText,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            // ── Check icon when selected ──────────────────────────────────
            if (isSelected) ...[
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primaryDark, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
