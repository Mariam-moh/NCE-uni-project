import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme.dart';

/// Animated logo widget for the splash screen.
/// Displays the app logo image inside a styled circular container.
class SplashLogo extends StatelessWidget {
  final Animation<double> scaleAnimation;
  final Animation<double> fadeAnimation;

  const SplashLogo({super.key, required this.scaleAnimation, required this.fadeAnimation});

  @override
  Widget build(BuildContext context) {
    final double logoSize = MediaQuery.of(context).size.width * 0.65;

    return FadeTransition(
      opacity: fadeAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: SizedBox(width: logoSize, height: logoSize, child: _buildLogoContent(logoSize)),
      ),
    );
  }

  Widget _buildLogoContent(double size) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer faint ring
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.5),
          ),
        ),
        // Inner ring with subtle fill
        Container(
          width: size * 0.88,
          height: size * 0.88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.40), width: 1.0),
          ),
        ),
        // Logo image
        ClipOval(
          child: Container(
            width: size * 0.72,
            height: size * 0.72,
            color: Colors.transparent,
            child: Image.asset(
              AppConstants.logoImage,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                // Fallback placeholder when image asset is not yet added
                return _FallbackLogoPlaceholder(size: size * 0.72);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Fallback widget rendered when the logo asset is not yet available.
/// Remove once the real logo asset is added to assets/images/.
class _FallbackLogoPlaceholder extends StatelessWidget {
  final double size;

  const _FallbackLogoPlaceholder({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color(0xFF2E9B9B), Color(0xFF1A5F6A)]),
      ),
      child: Center(
        child: Icon(
          Icons.shield_outlined,
          size: size * 0.4,
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}
