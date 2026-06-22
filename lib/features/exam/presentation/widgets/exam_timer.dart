import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Displays the remaining exam time in HH:MM:SS format inside a
/// dark teal rounded pill — matching the design exactly.
class ExamTimer extends StatelessWidget {
  final int remainingSeconds;

  const ExamTimer({super.key, required this.remainingSeconds});

  String get _formatted {
    final h = remainingSeconds ~/ 3600;
    final m = (remainingSeconds % 3600) ~/ 60;
    final s = remainingSeconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  /// Turns red when under 60 seconds.
  Color get _timerColor => remainingSeconds <= 60 ? const Color(0xFFD32F2F) : AppColors.primaryDark;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: _timerColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _timerColor.withValues(alpha: 0.30),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          _formatted,
          style: AppTextStyles.heading1.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 3,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
