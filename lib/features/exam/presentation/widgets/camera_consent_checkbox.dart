import 'package:flutter/material.dart';
import '../../../../core/constants/exam_instructions.dart';
import '../../../../core/theme/theme.dart';

/// Checkbox row that the student must tick before starting the exam.
/// Styled with a teal filled checkbox when checked.
class CameraConsentCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const CameraConsentCheckbox({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Custom styled checkbox
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? AppColors.primaryDark : Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: value
                    ? AppColors.primaryDark
                    : AppColors.primaryDark.withValues(alpha: 0.45),
                width: 2,
              ),
            ),
            child: value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
          ),

          const SizedBox(width: 12),

          // Label
          Expanded(
            child: Text(
              ExamInstructions.cameraConsentLabel,
              style: AppTextStyles.bodyText.copyWith(
                fontSize: 13.5,
                color: AppColors.darkText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
