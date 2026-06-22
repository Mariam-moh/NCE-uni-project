// lib/features/monitor/presentation/screens/report_warning_detail_screen.dart
//
// Wired to MonitorBloc → GET /monitor/exam-report/{examId}/violations
//
// Route args: Map {
//   'entry'  : StudentReportEntry   — the suspicious student
//   'examId' : int?                 — used to fetch violation details
// }
//
// The API's StudentReportEntry has warningCount but no per-warning timestamps/types.
// We fetch the full violations feed and filter by sessionId to build the timeline.
 
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 
import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/theme/theme.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../widgets/report_scaffold.dart';
 
class ReportWarningDetailScreen extends StatelessWidget {
  const ReportWarningDetailScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final entry = args?['entry'] as StudentReportEntry?;
    final examId = args?['examId'] as int?;
 
    return BlocProvider(
      create: (_) {
        final bloc = getIt<MonitorBloc>();
        if (examId != null) {
          bloc.add(MonitorViolationsFeedFetched(examId));
        }
        return bloc;
      },
      child: _WarningDetailView(entry: entry, examId: examId),
    );
  }
}
 
class _WarningDetailView extends StatelessWidget {
  final StudentReportEntry? entry;
  final int? examId;
 
  const _WarningDetailView({this.entry, this.examId});
 
  @override
  Widget build(BuildContext context) {
    return ReportScaffold(
      title: 'Warning Details',
      onBack: () => Navigator.of(context).pop(),
      children: [
        if (entry != null) _StudentBanner(entry: entry!),
        const SizedBox(height: 18),
        Text(
          'Warning Timeline',
          style: AppTextStyles.bodyText.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 12),
        BlocBuilder<MonitorBloc, MonitorState>(
          builder: (context, state) {
            if (state is MonitorLoading) {
              return const Center(
                  child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ));
            }
 
            if (state is MonitorError) {
              return _FallbackTimeline(entry: entry);
            }
 
            if (state is MonitorViolationsFeedLoaded) {
              // Filter feed entries to this student's session
              final studentSessionId = entry?.sessionId;
              final relevant = state.violations
                  .where((v) =>
                      studentSessionId == null ||
                      v.sessionId == studentSessionId)
                  .toList();
 
              if (relevant.isEmpty) {
                return _FallbackTimeline(entry: entry);
              }
 
              return Column(
                children: relevant.asMap().entries.map((e) {
                  final v = e.value;
                  final detail = v.lastViolation;
                  if (detail == null) return const SizedBox.shrink();
                  return _ApiWarningItem(
                    number: e.key + 1,
                    violationType: detail.type,
                    timestamp: detail.timestamp,
                    evidenceUrl: detail.evidenceUrl,
                    isLast: e.key == relevant.length - 1,
                  );
                }).toList(),
              );
            }
 
            // examId unavailable — fall back to count-only display
            return _FallbackTimeline(entry: entry);
          },
        ),
      ],
    );
  }
}
 
// ── Student banner ────────────────────────────────────────────────────────────
 
class _StudentBanner extends StatelessWidget {
  final StudentReportEntry entry;
  const _StudentBanner({required this.entry});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: Colors.redAccent.withValues(alpha: 0.25), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.redAccent.withValues(alpha: 0.10),
            ),
            child: const Icon(Icons.person_outline_rounded,
                color: Colors.redAccent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.studentName ?? 'Student #${entry.studentId}',
                  style: AppTextStyles.bodyText.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ID: ${entry.studentId}  ·  Score: ${entry.score?.toStringAsFixed(0) ?? "—"}%',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 12,
                    color: AppColors.subtitleText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.redAccent.withValues(alpha: 0.35)),
            ),
            child: Text(
              '${entry.warningCount} Warnings',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 
// ── API violation timeline item ───────────────────────────────────────────────
 
class _ApiWarningItem extends StatelessWidget {
  final int number;
  final ViolationType violationType;
  final DateTime timestamp;
  final String? evidenceUrl;
  final bool isLast;
 
  const _ApiWarningItem({
    required this.number,
    required this.violationType,
    required this.timestamp,
    this.evidenceUrl,
    required this.isLast,
  });
 
  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline dot + line
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.redAccent.withValues(alpha: 0.12),
                    border:
                        Border.all(color: Colors.redAccent, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                        width: 1.5,
                        color: Colors.redAccent.withValues(alpha: 0.20)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primaryDark.withValues(alpha: 0.15),
                    width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time
                  Row(children: [
                    Icon(Icons.access_time_rounded,
                        size: 13,
                        color: AppColors.primary.withValues(alpha: 0.7)),
                    const SizedBox(width: 5),
                    Text(
                      _fmtTime(timestamp),
                      style: AppTextStyles.caption.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  // Type
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 13,
                          color: Colors.redAccent.withValues(alpha: 0.7)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          _violationLabel(violationType),
                          style: AppTextStyles.bodyText.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText),
                        ),
                      ),
                    ],
                  ),
                  if (evidenceUrl != null) ...[
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(Icons.image_outlined,
                          size: 13,
                          color:
                              AppColors.subtitleText.withValues(alpha: 0.7)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Evidence captured',
                          style: AppTextStyles.caption.copyWith(
                              fontSize: 11, color: AppColors.subtitleText),
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
 
  String _fmtTime(DateTime dt) {
    final h = dt.hour > 12
        ? dt.hour - 12
        : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }
 
  String _violationLabel(ViolationType type) => switch (type) {
        ViolationType.noFace        => 'Face Not Detected',
        ViolationType.tabSwitch     => 'Tab Switch / Screen Left',
        ViolationType.multipleFaces => 'Multiple Faces Detected',
        ViolationType.headMovement  => 'Suspicious Head Movement',
        ViolationType.lookingLeft   => 'Looking Left',
        ViolationType.lookingRight  => 'Looking Right',
        ViolationType.lookingDown   => 'Looking Down',
        ViolationType.cameraOff     => 'Camera Turned Off',
      };
}
 
// ── Fallback: count-only display when no violation detail available ────────────
 
class _FallbackTimeline extends StatelessWidget {
  final StudentReportEntry? entry;
  const _FallbackTimeline({this.entry});
 
  @override
  Widget build(BuildContext context) {
    final count = entry?.warningCount ?? 0;
    if (count == 0) {
      return Center(
        child: Text(
          'No violations recorded.',
          style: AppTextStyles.bodyText
              .copyWith(color: AppColors.subtitleText),
        ),
      );
    }
    return Column(
      children: List.generate(count, (i) {
        return _PlaceholderItem(number: i + 1, isLast: i == count - 1);
      }),
    );
  }
}
 
class _PlaceholderItem extends StatelessWidget {
  final int number;
  final bool isLast;
  const _PlaceholderItem({required this.number, required this.isLast});
 
  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.redAccent.withValues(alpha: 0.12),
                    border:
                        Border.all(color: Colors.redAccent, width: 1.5),
                  ),
                  child: Center(
                    child: Text('$number',
                        style: AppTextStyles.caption.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.redAccent)),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                        width: 1.5,
                        color: Colors.redAccent.withValues(alpha: 0.20)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primaryDark.withValues(alpha: 0.15)),
              ),
              child: Text(
                'Warning #$number — details unavailable',
                style: AppTextStyles.bodyText.copyWith(
                    fontSize: 13, color: AppColors.subtitleText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}