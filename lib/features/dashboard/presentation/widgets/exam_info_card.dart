// lib/features/dashboard/presentation/widgets/exam_info_card.dart
//
// Wired to ExamBloc via dashboard_screen.dart.
// Displays the student's first upcoming exam from GET /exam/all.
 
import 'package:flutter/material.dart';
 
import '../../../../core/theme/theme.dart';
import '../../../../models/models.dart';
 
class ExamInfoCard extends StatelessWidget {
  final UserProfile? user;
  final Exam? exam;
  final bool isLoading;
 
  const ExamInfoCard({
    super.key,
    required this.user,
    this.exam,
    this.isLoading = false,
  });
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Student info ───────────────────────────────────────
              Text('Your Profile',
                  style: AppTextStyles.heading1.copyWith(fontSize: 17)),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.badge_outlined,
                label: 'National ID',
                value: user?.nationalId ?? '—',
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Name',
                value: user?.name ?? 'Not set',
              ),
              const SizedBox(height: 8),
              _InfoRow(
                icon: Icons.school_outlined,
                label: 'Role',
                value: user?.role.value ?? '—',
              ),
 
              const Divider(height: 28),
 
              // ── Upcoming exam ──────────────────────────────────────
              Text('Upcoming Exam',
                  style: AppTextStyles.heading1.copyWith(fontSize: 17)),
              const SizedBox(height: 12),
 
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (exam == null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No upcoming exams.',
                      style: AppTextStyles.bodyText
                          .copyWith(color: AppColors.subtitleText),
                    ),
                  ),
                )
              else ...[
                _InfoRow(
                  icon: Icons.quiz_outlined,
                  label: 'Title',
                  value: exam!.title,
                ),
                if (exam!.questions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.help_outline_rounded,
                    label: 'Questions',
                    value: '${exam!.questions.length}',
                  ),
                ],
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.category_outlined,
                  label: 'Type',
                  value: exam!.type.value,
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.timer_outlined,
                  label: 'Duration',
                  value: '${exam!.duration} min',
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Starts',
                  value: exam!.scheduledStart != null ? _fmt(exam!.scheduledStart!) : '—',
                ),
                const SizedBox(height: 8),
                _InfoRow(
                  icon: Icons.event_available_outlined,
                  label: 'Ends',
                  value: exam!.scheduledEnd != null ? _fmt(exam!.scheduledEnd!) : '—',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
 
  String _fmt(DateTime dt) {
    final h = dt.hour > 12
        ? dt.hour - 12
        : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month}/${dt.year}  $h:$m $p';
  }
}
 
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
 
  const _InfoRow(
      {required this.icon, required this.label, required this.value});
 
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.subtitleText,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodyText,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}