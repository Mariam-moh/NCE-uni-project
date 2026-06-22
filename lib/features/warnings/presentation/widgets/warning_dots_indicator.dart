import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Centered "Warning:N" label shown under the exam top bar (Figma).
class WarningDotsIndicator extends StatelessWidget {
  final int warningCount;

  const WarningDotsIndicator({super.key, required this.warningCount});

  @override
  Widget build(BuildContext context) {
    if (warningCount <= 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Center(
        child: Text(
          'Warning:$warningCount',
          style: AppTextStyles.bodyText.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.redAccent,
          ),
        ),
      ),
    );
  }
}
