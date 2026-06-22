import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Lightweight top greeting bar used on screens where the full logo
/// app-bar is not shown (e.g. Exam Instructions, Exam screen).
class GreetingBar extends StatelessWidget {
  final String studentName;

  const GreetingBar({super.key, required this.studentName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        right: 22,
        left: 22,
        bottom: 8,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          'Hello, $studentName',
          style: AppTextStyles.bodyText.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppColors.darkText,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
