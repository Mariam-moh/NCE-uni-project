import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme.dart';

/// Top section of the login screen: logo image + app name + subtitle.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final double logoSize = MediaQuery.of(context).size.width * 0.52;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoCircle(size: logoSize),
        const SizedBox(height: 20),
        Text(
          AppConstants.appName,
          style: AppTextStyles.heading1.copyWith(
            fontSize: 38,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppConstants.appSubtitle,
          style: AppTextStyles.splashSubtitle.copyWith(
            color: AppColors.subtitleText,
            letterSpacing: 3.5,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _LogoCircle extends StatelessWidget {
  final double size;
  const _LogoCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.28), width: 1.4),
          ),
        ),
        Container(
          width: size * 0.87,
          height: size * 0.87,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35), width: 1.0),
          ),
        ),
        SizedBox(
          width: size * 0.73,
          height: size * 0.73,
          child: Image.asset(
            AppConstants.logoImage,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => _FallbackIcon(size: size * 0.73),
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
