import 'package:flutter/material.dart';
import '../../../../core/models/course_model.dart';
import '../../../../core/theme/theme.dart';

/// A single course card on the Dean's Course Selection screen.
/// Shows a colored icon, course name (bold), instructor, and teal arrow.
class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;

  const CourseCard({super.key, required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.12), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Course illustration icon ───────────────────────────
            _CourseIcon(course: course),

            const SizedBox(width: 16),

            // ── Name + instructor ──────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    style: AppTextStyles.bodyText.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkText,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    course.instructorName,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 12.5,
                      color: AppColors.subtitleText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // ── Arrow circle button ────────────────────────────────
            _ArrowButton(onTap: onTap),
          ],
        ),
      ),
    );
  }
}

// ── Colored icon box ──────────────────────────────────────────────────────

class _CourseIcon extends StatelessWidget {
  final CourseModel course;
  const _CourseIcon({required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(color: course.iconBgColor, borderRadius: BorderRadius.circular(16)),
      child: Icon(course.icon, color: course.iconColor, size: 34),
    );
  }
}

// ── Teal arrow circle ─────────────────────────────────────────────────────

class _ArrowButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ArrowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryDark),
      child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
    );
  }
}
