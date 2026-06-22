// lib/features/dashboard/presentation/screens/dashboard_screen.dart
//
// Wired to:
//   • AuthBloc  — GET /auth/me  (profile)
//   • ExamBloc  — GET /exam/all (student's exam list)
//
// Passes the first upcoming exam's id to ExamInstructionsScreen so
// ExamScreen can call POST /exam/start with the right examId.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/exam/exam_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/exam_info_card.dart';
import '../widgets/next_arrow_fab.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // AuthBloc is a root singleton (provided in main.dart); we just trigger
      // ExamBloc is screen-scoped.
      create: (_) => getIt<ExamBloc>()..add(const ExamListFetchRequested()),
      // Auth profile restoration is handled by SplashScreen.
      // Re-dispatching AuthProfileFetchRequested here can cause UI flicker.
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        }
        if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ));
        }
      },
      builder: (context, authState) {
        if (authState is AuthLoading || authState is AuthInitial) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final UserProfile? user =
            authState is AuthAuthenticated ? authState.user : null;

        return BlocBuilder<ExamBloc, ExamState>(
          builder: (context, examState) {
            final List<Exam> exams =
                examState is ExamListLoaded ? examState.exams : [];
            final Exam? currentExam = _pickStartableExam(exams);

            return Scaffold(
              backgroundColor: Colors.transparent,
              body: GradientBackground(
                child: SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ── Top bar ──────────────────────────────────
                          DashboardAppBar(user: user),

                          // ── Exam info card ───────────────────────────
                          const SizedBox(height: 24),
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                children: [
                                  ExamInfoCard(
                                    user: user,
                                    exam: currentExam,
                                    isLoading: examState is ExamLoading,
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),

                          // ── Bottom nav ───────────────────────────────
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(24, 8, 24, 24),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                NextArrowFab(
                                  icon: Icons.arrow_back_rounded,
                                  onPressed: () {
                                    context
                                        .read<AuthBloc>()
                                        .add(const AuthLogoutRequested());
                                    Navigator.of(context)
                                        .pushReplacementNamed(AppRoutes.login);
                                  },
                                ),
                                NextArrowFab(
                                  icon: Icons.arrow_forward_rounded,
                                  onPressed: currentExam == null
                                      ? () {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                            content: Text(
                                                'No exam available to start.'),
                                            backgroundColor: Colors.red,
                                          ));
                                        }
                                      : currentExam.scheduleStatus ==
                                              ScheduleStatus.ended
                                          ? () {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(const SnackBar(
                                                content: Text(
                                                    'This exam has ended and can no longer be started.'),
                                                backgroundColor: Colors.red,
                                              ));
                                            }
                                          : currentExam.questions.isEmpty
                                              ? () {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          'This exam has no questions yet. '
                                                          'Please wait or contact your dean.'),
                                                      backgroundColor:
                                                          Colors.orange,
                                                    ),
                                                  );
                                                }
                                              : () => Navigator.of(context)
                                                  .pushNamed(
                                                  AppRoutes.examInstructions,
                                                  arguments: {
                                                    'examId': currentExam.id,
                                                    'examTitle':
                                                        currentExam.title,
                                                  },
                                                ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Picks the best exam for the student to start.
///
/// GET /exam/all returns newest exams first. Empty placeholder exams (no
/// questions added yet) can appear before fully configured ones — e.g. exam 14
/// "Face Track Test" with 0 questions blocking "Proctor Test Exam" (13).
Exam? _pickStartableExam(List<Exam> exams) {
  if (exams.isEmpty) return null;

  final active = exams
      .where((e) => e.scheduleStatus != ScheduleStatus.ended)
      .toList();
  final pool = active.isNotEmpty ? active : exams;

  final withQuestions =
      pool.where((e) => e.questions.isNotEmpty).toList();
  if (withQuestions.isNotEmpty) {
    for (final id in const [13, 12]) {
      for (final e in withQuestions) {
        if (e.id == id) return e;
      }
    }
    return withQuestions.first;
  }

  // Demo / proctoring exams that are known to have questions configured.
  for (final id in const [13, 12]) {
    for (final e in pool) {
      if (e.id == id) return e;
    }
  }

  // Newest-first API — prefer the oldest active exam (more likely configured).
  return pool.last;
}
