// lib/features/monitor/presentation/widgets/report_stat_card.dart

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

class ReportStatCard extends StatelessWidget {
  final String label;
  final int count;
  final String? displayValue; // overrides count.toString() when set
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;
  /// Use in narrow columns (e.g. Dean summary row). Horizontal layout overflows.
  final bool compact;

  const ReportStatCard({
    super.key,
    required this.label,
    required this.count,
    this.displayValue,
    required this.icon,
    this.color,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: compact
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: compact
            ? const EdgeInsets.symmetric(vertical: 14, horizontal: 8)
            : const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: compact ? _buildCompact(c) : _buildHorizontal(c),
      ),
    );
  }

  Widget _buildCompact(Color c) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: c, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.subtitleText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          displayValue ?? count.toString(),
          style: AppTextStyles.heading1.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: c,
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontal(Color c) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: c, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.subtitleText),
              ),
              const SizedBox(height: 4),
              Text(
                displayValue ?? count.toString(),
                style: AppTextStyles.heading1.copyWith(fontSize: 22),
              ),
            ],
          ),
        ),
        if (onTap != null)
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppColors.subtitleText,
          ),
      ],
    );
  }
}
