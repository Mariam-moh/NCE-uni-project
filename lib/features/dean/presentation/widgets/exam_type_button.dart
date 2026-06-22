// lib/features/dean/presentation/widgets/exam_type_button.dart

import 'package:flutter/material.dart';
import '../../../../core/constants/exam_type.dart';
import '../../../../core/theme/theme.dart';

/// Large dark teal button for each exam type on the Choose Test screen.
/// [hasExam] — when false the button is dimmed to signal no exam exists
/// for this type in the selected course (API-wired state).
class ExamTypeButton extends StatelessWidget {
  final ExamType examType;
  final VoidCallback onTap;
  /// Whether an exam of this type was found in the loaded course exams list.
  /// Null (default) means the list hasn't loaded yet — button shows normally.
  final bool? hasExam;

  const ExamTypeButton({
    super.key,
    required this.examType,
    required this.onTap,
    this.hasExam,
  });

  @override
  Widget build(BuildContext context) {
    // Dim unavailable exam types only after the list has loaded.
    final available = hasExam ?? true;

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: available ? 1.0 : 0.45,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: available ? 0.35 : 0.15),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              // ── Clipboard icon ─────────────────────────────────────
              const _ClipboardIcon(),

              const SizedBox(width: 16),

              // ── Label ──────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      examType.label,
                      style: AppTextStyles.heading2.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (hasExam != null && !hasExam!)
                      Text(
                        'No exam available',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),

              // ── Arrow circle ───────────────────────────────────────
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                ),
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClipboardIcon extends StatelessWidget {
  const _ClipboardIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.assignment_outlined, color: Colors.white, size: 26),
    );
  }
}
