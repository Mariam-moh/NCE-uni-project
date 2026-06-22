import 'package:flutter/material.dart';
import '../../../../core/constants/exam_instructions.dart';
import '../../../../core/theme/theme.dart';
import 'camera_consent_checkbox.dart';
import 'instruction_rule_row.dart';

/// White rounded card displaying all exam rules and the camera consent checkbox.
class InstructionsCard extends StatelessWidget {
  final bool cameraConsent;
  final ValueChanged<bool?> onConsentChanged;

  const InstructionsCard({super.key, required this.cameraConsent, required this.onConsentChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.25), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Rules list ────────────────────────────────────────────────
          ...ExamInstructions.rules.map((rule) => InstructionRuleRow(text: rule)),

          // ── Divider before consent ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.primary.withValues(alpha: 0.18), thickness: 1),
          ),

          // ── Camera consent checkbox ───────────────────────────────────
          CameraConsentCheckbox(value: cameraConsent, onChanged: onConsentChanged),
        ],
      ),
    );
  }
}
