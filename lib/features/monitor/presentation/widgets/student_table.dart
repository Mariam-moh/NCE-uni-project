// lib/features/monitor/presentation/widgets/student_table.dart
//
// Wired: accepts List<StudentReportEntry> from the API.
// Suspicious students are tappable → navigates to ReportWarningDetailScreen
// passing { 'entry': StudentReportEntry, 'examId': int? } as route args.

import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../models/models.dart';

class StudentTable extends StatelessWidget {
  final List<StudentReportEntry> students;
  final int? examId;

  const StudentTable({
    super.key,
    required this.students,
    this.examId,
  });

  @override
  Widget build(BuildContext context) {
    final rows = students.dedupeByLatestSession();

    if (rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No students in this category.',
            style: AppTextStyles.bodyText
                .copyWith(color: AppColors.subtitleText),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header row
          const _TableRow(
            studentId: 'ID',
            name: 'Name',
            score: 'Score',
            warnings: 'Warn',
            status: 'Status',
            isHeader: true,
          ),
          const Divider(height: 1),
          // Data rows
          ...rows.asMap().entries.map((e) {
            final s = e.value;
            final isLast = e.key == rows.length - 1;
            return Column(
              children: [
                _StudentRow(
                  entry: s,
                  examId: examId,
                  isLast: isLast,
                ),
                if (!isLast) const Divider(height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ── Tappable row for suspicious students ──────────────────────────────────────

class _StudentRow extends StatelessWidget {
  final StudentReportEntry entry;
  final int? examId;
  final bool isLast;

  const _StudentRow(
      {required this.entry, this.examId, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final row = _TableRow(
      studentId: entry.studentId.toString(),
      name: entry.studentName ?? '—',
      score: entry.score != null
          ? '${entry.score!.toStringAsFixed(0)}%'
          : '—',
      warnings: '${entry.warningCount}',
      status: entry.status.value,
      isSuspicious: entry.isSuspicious,
    );

    // Suspicious students are tappable → show violation detail
    if (entry.isSuspicious) {
      return InkWell(
        borderRadius: isLast
            ? const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16))
            : BorderRadius.zero,
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.reportWarningDetail,
          arguments: {'entry': entry, 'examId': examId},
        ),
        child: row,
      );
    }
    return row;
  }
}

// ── Table row widget ──────────────────────────────────────────────────────────

class _TableRow extends StatelessWidget {
  final String studentId;
  final String name;
  final String score;
  final String warnings;
  final String status;
  final bool isHeader;
  final bool isSuspicious;

  const _TableRow({
    required this.studentId,
    required this.name,
    required this.score,
    required this.warnings,
    required this.status,
    this.isHeader = false,
    this.isSuspicious = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isHeader
        ? AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
            fontSize: 12,
          )
        : AppTextStyles.caption.copyWith(fontSize: 12);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          SizedBox(
              width: 50,
              child: Text(studentId,
                  style: style, overflow: TextOverflow.ellipsis)),
          Expanded(
            child: Row(
              children: [
                Expanded(
                    child: Text(name,
                        style: style, overflow: TextOverflow.ellipsis)),
                // Tap hint for suspicious rows
                if (isSuspicious)
                  const Icon(Icons.chevron_right_rounded,
                      size: 14, color: Colors.redAccent),
              ],
            ),
          ),
          SizedBox(
              width: 40,
              child: Text(score,
                  style: style, textAlign: TextAlign.center)),
          SizedBox(
            width: 36,
            child: Text(
              warnings,
              style: style.copyWith(
                color: !isHeader && (isSuspicious || warnings != '0')
                    ? Colors.redAccent
                    : null,
                fontWeight: !isHeader && warnings != '0'
                    ? FontWeight.w700
                    : style.fontWeight,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(
              status,
              style: style.copyWith(
                color: isHeader
                    ? null
                    : status == 'COMPLETED'
                        ? const Color(0xFF2ECC71)
                        : status == 'TERMINATED'
                            ? Colors.redAccent
                            : AppColors.subtitleText,
                fontWeight: isHeader ? FontWeight.w700 : FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
