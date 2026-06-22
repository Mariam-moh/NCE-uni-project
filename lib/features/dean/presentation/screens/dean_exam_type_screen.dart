// lib/features/dean/presentation/screens/dean_exam_type_screen.dart
//
// Wired to ExamBloc → GET /courses/{courseId}/exams
//
// Flow:
//   1. On mount, fetch exams for the selected course.
//   2. Display three exam-type buttons (Quiz / Midterm / Final).
//   3. On tap, find the matching exam from the loaded list and navigate
//      to DeanExamReportScreen passing { 'course', 'examType', 'examId' }.
//   4. If no matching exam exists for the chosen type, show a snackbar.
//
// Route arg: Course  (API Course model from lib/models/models.dart)

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/exam/exam_bloc.dart';
import '../../../../core/constants/exam_type.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../widgets/exam_type_button.dart';

class DeanExamTypeScreen extends StatelessWidget {
  const DeanExamTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final course = ModalRoute.of(context)?.settings.arguments as Course?;

    return BlocProvider(
      create: (_) {
        final bloc = getIt<ExamBloc>();
        if (course != null) {
          bloc.add(ExamCourseExamsFetchRequested(course.id));
        }
        return bloc;
      },
      child: _DeanExamTypeView(course: course),
    );
  }
}

class _DeanExamTypeView extends StatelessWidget {
  final Course? course;
  const _DeanExamTypeView({this.course});

  // Maps the UI ExamType enum to the API ApiExamType enum for matching.
  ApiExamType _toApiType(ExamType type) => switch (type) {
        ExamType.quiz      => ApiExamType.quiz,
        ExamType.midterm   => ApiExamType.midterm,
        ExamType.finalExam => ApiExamType.final_,
      };

  void _onExamTypeTapped(
    BuildContext context,
    ExamType type,
    List<CourseExam> exams,
  ) {
    final apiType = _toApiType(type);
    final match = exams.where((e) => e.type == apiType).toList();

    if (match.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No ${type.label} found for this course.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // If multiple exams of the same type exist, take the most recent (last).
    final exam = match.last;

    Navigator.of(context).pushNamed(
      AppRoutes.deanExamReport,
      arguments: {
        'course':   course,
        'examType': type,
        'examId':   exam.id,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: SafeArea(
          child: BlocBuilder<ExamBloc, ExamState>(
            builder: (context, state) {
              final List<CourseExam> exams =
                  state is ExamCourseExamsLoaded ? state.exams : [];
              final bool isLoading = state is ExamLoading;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 22),

                  // ── Title ────────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Choose Test',
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ── Course subtitle ──────────────────────────────────────
                  if (course != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        '${course!.name}${course!.code != null ? "  ·  ${course!.code!}" : ""}',
                        style: AppTextStyles.bodyText.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.subtitleText,
                        ),
                      ),
                    ),

                  const SizedBox(height: 28),

                  // ── Loading indicator ────────────────────────────────────
                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: CircularProgressIndicator(),
                      ),
                    ),

                  // ── Error state ──────────────────────────────────────────
                  if (state is ExamError)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        state.message,
                        style: AppTextStyles.bodyText
                            .copyWith(color: Colors.red),
                      ),
                    ),

                  // ── Exam type buttons ────────────────────────────────────
                  ...ExamType.values.map(
                    (type) {
                      final apiType = _toApiType(type);
                      final hasExam =
                          exams.any((e) => e.type == apiType);
                      return ExamTypeButton(
                        examType: type,
                        hasExam: hasExam,
                        onTap: () => _onExamTypeTapped(context, type, exams),
                      );
                    },
                  ),

                  const Spacer(),

                  // ── Bottom nav: back arrow ───────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _ArrowButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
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
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}
