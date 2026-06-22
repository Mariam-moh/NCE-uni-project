import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Top info bar on the Exam screen.
/// Shows subject name on the left and student name on the right.
class ExamTopBar extends StatelessWidget {
  final String subject;
  final String studentName;
  final bool isLive;
  final bool proctoringActive;

  const ExamTopBar({
    super.key,
    required this.subject,
    required this.studentName,
    this.isLive = false,
    this.proctoringActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 18,
        right: 18,
        bottom: 4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  subject,
                  style: AppTextStyles.bodyText.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppColors.darkText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (isLive) ...[
                _LiveBadge(active: proctoringActive),
                const SizedBox(width: 8),
              ],
              Text(
                studentName,
                style: AppTextStyles.bodyText.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          if (isLive) ...[
            const SizedBox(height: 4),
            Text(
              proctoringActive
                  ? 'Proctoring active — camera is monitoring you'
                  : 'Proctoring unavailable — allow camera to enable monitoring',
              style: AppTextStyles.caption.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: proctoringActive
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFE65100),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  final bool active;
  const _LiveBadge({required this.active});

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFFD32F2F) : const Color(0xFFE65100);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            'LIVE',
            style: AppTextStyles.caption.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
