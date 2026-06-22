import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme.dart';

/// Animated title section displayed below the logo on the splash screen.
class SplashTitleSection extends StatelessWidget {
  final Animation<double> fadeAnimation;
  final Animation<Offset> slideAnimation;

  const SplashTitleSection({super.key, required this.fadeAnimation, required this.slideAnimation});

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // App name
            const Text(AppConstants.appFullName, style: AppTextStyles.splashTitle),
            const SizedBox(height: 6),
            // Thin divider line
            Container(
              width: 100,
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.0),
                    AppColors.primary.withValues(alpha: 0.6),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Subtitle
            const Text(AppConstants.appSubtitle, style: AppTextStyles.splashSubtitle),
          ],
        ),
      ),
    );
  }
}
