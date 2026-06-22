// lib/features/dean/presentation/screens/dean_dashboard_screen.dart
//
// Wired to DeanBloc → GET /courses

 
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 
import '../../../../blocs/dean/dean_bloc.dart';
import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
 
class DeanDashboardScreen extends StatelessWidget {
  const DeanDashboardScreen({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<DeanBloc>()..add(const DeanCoursesFetched()),
        ),
        BlocProvider(
          create: (_) =>
              getIt<MonitorBloc>()..add(const MonitorActiveSessionsFetched()),
        ),
      ],
      child: const _DeanDashboardView(),
    );
  }
}
 
class _DeanDashboardView extends StatelessWidget {
  const _DeanDashboardView();
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),
 
              // ── Title ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  'Choose Course',
                  style: AppTextStyles.heading1.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
 
              const SizedBox(height: 6),
 
              // ── Date subtitle ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  _formattedToday(),
                  style: AppTextStyles.bodyText.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subtitleText,
                  ),
                ),
              ),
 
              const SizedBox(height: 18),
 
              // ── Course list ────────────────────────────────────────
              Expanded(
                child: BlocBuilder<DeanBloc, DeanState>(
                  builder: (context, state) {
                    if (state is DeanLoading || state is DeanInitial) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }
 
                    if (state is DeanError) {
                      return Center(
                        child: Text(state.message,
                            style: AppTextStyles.bodyText
                                .copyWith(color: Colors.red)),
                      );
                    }
 
                    if (state is DeanCoursesLoaded) {
                      final courses = state.courses;
                      if (courses.isEmpty) {
                        return Center(
                          child: Text(
                            'No courses found.',
                            style: AppTextStyles.bodyText
                                .copyWith(color: AppColors.subtitleText),
                          ),
                        );
                      }
 
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: courses.length,
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return _ApiCourseCard(
                            course: course,
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.deanCourseDetail,
                              arguments: course,
                            ),
                          );
                        },
                      );
                    }
 
                    return const SizedBox.shrink();
                  },
                ),
              ),
 
              // ── Bottom nav ─────────────────────────────────────────────
              BlocBuilder<MonitorBloc, MonitorState>(
                builder: (context, monitorState) {
                  final sessions = monitorState is MonitorActiveSessionsLoaded
                      ? monitorState.sessions
                      : const <ActiveSession>[];
                  final liveCount = sessions.length;

                  void openLiveViolations() {
                    final int? examId = sessions.isNotEmpty
                        ? sessions.first.examId
                        : null;
                    if (examId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'No active exam sessions right now.'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }
                    Navigator.of(context).pushNamed(
                      AppRoutes.monitorViolationLog,
                      arguments: {'examId': examId},
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _BackArrow(
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.login),
                        ),
                        _LiveButton(
                          liveCount: liveCount,
                          onPressed: openLiveViolations,
                        ),
                        _BackArrow(
                          onPressed: openLiveViolations,
                          icon: Icons.visibility_outlined,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
 
  String _formattedToday() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }
}
 
// ── API Course Card (uses Course from models.dart) ────────────────────────────
 
class _ApiCourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;
 
  const _ApiCourseCard({required this.course, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: AppColors.primaryDark.withValues(alpha: 0.18), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.book_outlined,
                  color: AppColors.primaryDark, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.name,
                      style: AppTextStyles.bodyText.copyWith(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(course.code ?? '—',
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.subtitleText, fontSize: 12.5)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: AppColors.subtitleText),
          ],
        ),
      ),
    );
  }
}
 
// ── Back Arrow ────────────────────────────────────────────────────────────────
 
class _BackArrow extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  const _BackArrow({required this.onPressed, this.icon = Icons.arrow_back_rounded});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _LiveButton extends StatelessWidget {
  final int liveCount;
  final VoidCallback onPressed;

  const _LiveButton({required this.liveCount, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB71C1C).withValues(alpha: 0.32),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              liveCount > 0 ? 'Live ($liveCount)' : 'Live',
              style: AppTextStyles.buttonLabel.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}