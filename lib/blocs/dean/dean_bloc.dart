// lib/blocs/dean/dean_bloc.dart
//
// Covers Dean-role data needs:
//   • GET /courses           → list of all courses
//   • GET /monitor/exam-report/{examId} → exam report (reuses MonitorRepository)

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/models.dart';
import '../../repositories/course_repository.dart';
import '../../repositories/monitor_repository.dart';

// ── Events ────────────────────────────────────────────────────────────────────

sealed class DeanEvent extends Equatable {
  const DeanEvent();
  @override
  List<Object?> get props => [];
}

final class DeanCoursesFetched extends DeanEvent {
  const DeanCoursesFetched();
}

final class DeanExamReportFetched extends DeanEvent {
  final int examId;
  const DeanExamReportFetched(this.examId);
  @override
  List<Object?> get props => [examId];
}

// ── States ────────────────────────────────────────────────────────────────────

sealed class DeanState extends Equatable {
  const DeanState();
  @override
  List<Object?> get props => [];
}

final class DeanInitial extends DeanState {}
final class DeanLoading extends DeanState {}

final class DeanCoursesLoaded extends DeanState {
  final List<Course> courses;
  const DeanCoursesLoaded(this.courses);
  @override
  List<Object?> get props => [courses];
}

final class DeanExamReportLoaded extends DeanState {
  final ExamReport report;
  final ExamReportMetrics metrics;
  const DeanExamReportLoaded(this.report, this.metrics);
  @override
  List<Object?> get props => [report, metrics];
}

final class DeanError extends DeanState {
  final String message;
  const DeanError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class DeanBloc extends Bloc<DeanEvent, DeanState> {
  final CourseRepository _courseRepository;
  final MonitorRepository _monitorRepository;

  DeanBloc({
    required CourseRepository courseRepository,
    required MonitorRepository monitorRepository,
  })  : _courseRepository = courseRepository,
        _monitorRepository = monitorRepository,
        super(DeanInitial()) {
    on<DeanCoursesFetched>(_onFetchCourses);
    on<DeanExamReportFetched>(_onFetchReport);
  }

  Future<void> _onFetchCourses(
    DeanCoursesFetched event,
    Emitter<DeanState> emit,
  ) async {
    emit(DeanLoading());
    // GET /courses/ returns the full catalog for dean/monitor roles.
    final result = await _courseRepository.getAllCourses();
    result.fold(
      (f) => emit(DeanError(f.message)),
      (courses) => emit(DeanCoursesLoaded(courses)),
    );
  }

  Future<void> _onFetchReport(
    DeanExamReportFetched event,
    Emitter<DeanState> emit,
  ) async {
    final isFirstLoad = state is! DeanExamReportLoaded;
    if (isFirstLoad) emit(DeanLoading());

    final reportR =
        await _monitorRepository.getExamReport(examId: event.examId);
    final studentsR =
        await _monitorRepository.getStudentsReport(examId: event.examId);

    reportR.fold(
      (f) => emit(DeanError(f.message)),
      (report) {
        studentsR.fold(
          (f) => emit(DeanExamReportLoaded(
            report,
            ExamReportMetrics.fromStudentEntries(const []),
          )),
          (studentsReport) => emit(DeanExamReportLoaded(
            report,
            ExamReportMetrics.fromStudentEntries(studentsReport.students),
          )),
        );
      },
    );
  }
}
