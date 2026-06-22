import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Bottom action buttons row: "Next" stacked above "Clear" on the left,
/// camera preview on the right.
class ExamActionButtons extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onClear;
  final bool canGoNext;

  const ExamActionButtons({
    super.key,
    required this.onNext,
    required this.onClear,
    this.canGoNext = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ExamButton(label: 'Next', onPressed: canGoNext ? onNext : null, enabled: canGoNext),
        const SizedBox(height: 8),
        _ExamButton(label: 'Clear', onPressed: onClear, enabled: true),
      ],
    );
  }
}

class _ExamButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  const _ExamButton({required this.label, required this.onPressed, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? AppColors.primaryDark : AppColors.subtitleText,
          disabledBackgroundColor: AppColors.subtitleText.withValues(alpha: 0.5),
          foregroundColor: Colors.white,
          elevation: enabled ? 3 : 0,
          shadowColor: AppColors.primaryDark.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: AppTextStyles.buttonLabel.copyWith(fontSize: 15, letterSpacing: 0.5),
        ),
      ),
    );
  }
}
