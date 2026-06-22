import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// Top date bar shown on the Monitor Dashboard.
/// Displays a calendar icon and the current date.
class MonitorDateBar extends StatelessWidget {
  final DateTime date;

  const MonitorDateBar({super.key, required this.date});

  String get _formatted {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 18,
        right: 18,
        bottom: 4,
      ),
      child: Row(
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: 18,
            color: AppColors.darkText.withValues(alpha: 0.75),
          ),
          const SizedBox(width: 8),
          Text(
            _formatted,
            style: AppTextStyles.bodyText.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}
