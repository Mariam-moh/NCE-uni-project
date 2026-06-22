import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/monitor_model.dart';
import '../../../../core/theme/theme.dart';

/// Top bar for the Monitor Dashboard.
/// Logo + NCE label on the left, monitor greeting on the right.
class MonitorAppBar extends StatelessWidget {
  final MonitorModel monitor;
  const MonitorAppBar({super.key, required this.monitor});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16,
        right: 20,
        bottom: 8,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _LogoBadge(),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hello, ${monitor.fullName}',
                style: AppTextStyles.bodyText.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.darkText,
                ),
              ),
              Text(
                'Monitor',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35), width: 1.2),
            color: Colors.white.withValues(alpha: 0.25),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Image.asset(
              AppConstants.logoImage,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.shield_outlined, color: AppColors.primary, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'NCE',
          style: AppTextStyles.splashTitle.copyWith(
            fontSize: 11,
            letterSpacing: 1.5,
            color: AppColors.darkText,
          ),
        ),
        Text(
          'UNIVERSITY PROJECT',
          style: AppTextStyles.splashSubtitle.copyWith(
            fontSize: 6,
            letterSpacing: 1.2,
            color: AppColors.subtitleText,
          ),
        ),
      ],
    );
  }
}
