import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme.dart';

/// Header section on the Results screen:
/// Logo circle → NCE label → "Exam Degree" section title.
class ResultsHeader extends StatelessWidget {
  const ResultsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double logoSize = MediaQuery.of(context).size.width * 0.36;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Logo ────────────────────────────────────────────────────────
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: logoSize,
              height: logoSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.28), width: 1.3),
              ),
            ),
            Container(
              width: logoSize * 0.86,
              height: logoSize * 0.86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.35), width: 1.0),
              ),
            ),
            SizedBox(
              width: logoSize * 0.70,
              height: logoSize * 0.70,
              child: Image.asset(
                AppConstants.logoImage,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _FallbackIcon(size: logoSize * 0.70),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // ── NCE label ────────────────────────────────────────────────────
        Text(
          'NCE',
          style: AppTextStyles.heading1.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          AppConstants.appSubtitle,
          style: AppTextStyles.splashSubtitle.copyWith(
            fontSize: 9,
            letterSpacing: 3,
            color: AppColors.subtitleText,
          ),
        ),

        const SizedBox(height: 18),

        // ── "Exam Degree" section title ───────────────────────────────────
        Text(
          'Exam Degree',
          style: AppTextStyles.heading2.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  final double size;
  const _FallbackIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color(0xFF4DC8C8), Color(0xFF1A5F6A)]),
      ),
      child: Icon(
        Icons.shield_outlined,
        size: size * 0.42,
        color: Colors.white.withValues(alpha: 0.9),
      ),
    );
  }
}
