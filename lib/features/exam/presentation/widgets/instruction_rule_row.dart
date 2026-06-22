import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// A single instruction row: outline bell icon on the left + rule text.
class InstructionRuleRow extends StatelessWidget {
  final String text;

  const InstructionRuleRow({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bell icon
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 22,
              color: AppColors.darkText.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(width: 14),
          // Rule text — expands to fill remaining width
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyText.copyWith(
                fontSize: 14,
                height: 1.45,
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
