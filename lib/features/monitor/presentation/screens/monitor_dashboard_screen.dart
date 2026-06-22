// lib/features/monitor/presentation/screens/monitor_dashboard_screen.dart
//
// Wired to:
//   • AuthBloc    — GET /auth/me
//   • MonitorBloc — GET /monitor/active-sessions
//
// Navigation to ViolationLogScreen passes the first active session's examId
// so the log screen can seed the REST fallback via GET /monitor/exam-report/{id}/violations.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/monitor/monitor_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../widgets/monitor_date_bar.dart';
import '../widgets/monitor_profile_section.dart';
import '../widgets/scheduled_exams_card.dart';

class MonitorDashboardScreen extends StatelessWidget {
  const MonitorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // AuthBloc is a root singleton (provided in main.dart).
      create: (_) =>
          getIt<MonitorBloc>()..add(const MonitorActiveSessionsFetched()),
      // Auth profile restoration is handled by SplashScreen.
      // Re-dispatching AuthProfileFetchRequested here can cause UI flicker.
      child: const _MonitorDashboardView(),
    );
  }
}

class _MonitorDashboardView extends StatelessWidget {
  const _MonitorDashboardView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.transparent,
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MonitorDateBar(date: DateTime.now()),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // ── Profile section ──────────────────────────
                        BlocBuilder<AuthBloc, AuthState>(
                          builder: (context, state) {
                            final UserProfile? user =
                                state is AuthAuthenticated ? state.user : null;
                            return MonitorProfileSection(user: user);
                          },
                        ),

                        const SizedBox(height: 28),

                        // ── Active sessions count ────────────────────
                        BlocBuilder<MonitorBloc, MonitorState>(
                          builder: (context, state) {
                            final int activeCount =
                                state is MonitorActiveSessionsLoaded
                                    ? state.sessions.length
                                    : 0;
                            return ScheduledExamsCard(
                              activeSessionCount: activeCount,
                              isLoading: state is MonitorLoading,
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // ── Bottom nav ────────────────────────────────────────
                BlocBuilder<MonitorBloc, MonitorState>(
                  builder: (context, monitorState) {
                    // Extract the first active session's examId to pass down
                    final int? firstExamId =
                        monitorState is MonitorActiveSessionsLoaded &&
                                monitorState.sessions.isNotEmpty
                            ? monitorState.sessions.first.examId
                            : null;

                    void goToViolationLog() {
                      final sessions = monitorState
                              is MonitorActiveSessionsLoaded
                          ? monitorState.sessions
                          : <ActiveSession>[];

                      // Use the newest active session's exam only — do NOT pass
                      // sessionId. Monitor WS auth is per-student session; using
                      // a stale id keeps the chip on "Connecting…" forever.
                      final int? examId = sessions.isNotEmpty
                          ? sessions.first.examId
                          : firstExamId;

                      Navigator.of(context).pushNamed(
                        AppRoutes.monitorViolationLog,
                        arguments:
                            examId != null ? {'examId': examId} : null,
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _NavArrow(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Logout',
                            onPressed: () {
                              context
                                  .read<AuthBloc>()
                                  .add(const AuthLogoutRequested());
                              Navigator.of(context)
                                  .pushReplacementNamed(AppRoutes.login);
                            },
                          ),
                          _StartButton(onPressed: goToViolationLog),
                          _NavArrow(
                            icon: Icons.arrow_forward_rounded,
                            tooltip: 'Violation Log',
                            onPressed: goToViolationLog,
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
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _NavArrow(
      {required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.30),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _StartButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5F6A), Color(0xFF2E7D8A)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.32),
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
        child: Text('Start',
            style: AppTextStyles.buttonLabel.copyWith(fontSize: 17)),
      ),
    );
  }
}
