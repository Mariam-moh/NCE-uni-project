import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';
import 'camera_preview_box.dart';

/// Bottom bar of the exam screen.
/// Left side: stacked Next/Clear buttons.
/// Right side: live camera preview box.
class ExamBottomBar extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onClear;
  final bool isLastQuestion;
  final bool hasSelection;
  const ExamBottomBar({
    super.key,
    required this.onNext,
    required this.onClear,
    required this.isLastQuestion,
    required this.hasSelection,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ── Next + Clear buttons ──────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionButton(
                label: isLastQuestion ? 'Submit' : 'Next',
                onPressed: onNext,
                enabled: true,
                isPrimary: true,
              ),
              const SizedBox(height: 8),
              _ActionButton(
                label: 'Clear',
                onPressed: hasSelection ? onClear : null,
                enabled: hasSelection,
                isPrimary: false,
              ),
            ],
          ),

          const Spacer(),

          // ── Right: camera preview ─────────────────────────────────────
          const CameraPreviewBox(),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    required this.enabled,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 42,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? AppColors.primaryDark
              : AppColors.subtitleText.withValues(alpha: 0.45),
          disabledBackgroundColor: AppColors.subtitleText.withValues(alpha: 0.45),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white70,
          elevation: enabled ? 4 : 0,
          shadowColor: AppColors.primaryDark.withValues(alpha: 0.30),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: AppTextStyles.buttonLabel.copyWith(fontSize: 14, letterSpacing: 0.5),
        ),
      ),
    );
  }
}
