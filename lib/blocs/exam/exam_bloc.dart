// lib/blocs/exam/exam_bloc.dart

import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failures.dart';
import '../../../core/routes/app_routes.dart';
import '../../../main.dart' show navigatorKey;
import '../../../models/models.dart';
import '../../../repositories/course_repository.dart';
import '../../../repositories/exam_repository.dart';

// ─── Events ──────────────────────────────────────────────────────────────────

sealed class ExamEvent extends Equatable {
  const ExamEvent();
  @override
  List<Object?> get props => [];
}

final class ExamListFetchRequested extends ExamEvent {
  final int? courseId;
  const ExamListFetchRequested({this.courseId});
  @override
  List<Object?> get props => [courseId];
}

/// Fetch exams for a specific course — used by the Dean flow.
final class ExamCourseExamsFetchRequested extends ExamEvent {
  final int courseId;
  const ExamCourseExamsFetchRequested(this.courseId);
  @override
  List<Object?> get props => [courseId];
}

final class ExamStartRequested extends ExamEvent {
  final int examId;
  const ExamStartRequested(this.examId);
  @override
  List<Object?> get props => [examId];
}

final class ExamSessionStatusRequested extends ExamEvent {
  final int sessionId;
  const ExamSessionStatusRequested(this.sessionId);
  @override
  List<Object?> get props => [sessionId];
}

final class ExamSubmitRequested extends ExamEvent {
  final int sessionId;
  final List<AnswerInput> answers;
  const ExamSubmitRequested({required this.sessionId, required this.answers});
  @override
  List<Object?> get props => [sessionId, answers];
}

/// Send a captured frame to POST /exam/analyze/:sessionId for AI analysis.
/// The response drives the warning count update in the UI.
final class ExamFrameAnalysisRequested extends ExamEvent {
  final int sessionId;
  final Uint8List frameBytes;
  const ExamFrameAnalysisRequested({
    required this.sessionId,
    required this.frameBytes,
  });
  @override
  List<Object?> get props => [sessionId];
}

// ─── States ──────────────────────────────────────────────────────────────────

sealed class ExamState extends Equatable {
  const ExamState();
  @override
  List<Object?> get props => [];
}

final class ExamInitial extends ExamState {}
final class ExamLoading extends ExamState {}

final class ExamListLoaded extends ExamState {
  final List<Exam> exams;
  const ExamListLoaded(this.exams);
  @override
  List<Object?> get props => [exams];
}

/// Emitted after fetching exams for a specific course (Dean flow).
final class ExamCourseExamsLoaded extends ExamState {
  final List<CourseExam> exams;
  const ExamCourseExamsLoaded(this.exams);
  @override
  List<Object?> get props => [exams];
}

final class ExamSessionActive extends ExamState {
  final ExamSession session;
  const ExamSessionActive(this.session);
  @override
  List<Object?> get props => [session];
}

final class ExamSubmitted extends ExamState {
  final SubmitResult result;
  const ExamSubmitted(this.result);
  @override
  List<Object?> get props => [result];
}

/// Emitted after frame analysis returns from the backend.
/// [warningCount]  is authoritative from the server.
/// [terminated]    is true when session status == TERMINATED.
/// [violationType] is the specific violation type detected (may be null).
final class ExamViolationAcknowledged extends ExamState {
  final int warningCount;
  final bool terminated;
  final ViolationType? violationType;
  const ExamViolationAcknowledged({
    required this.warningCount,
    required this.terminated,
    this.violationType,
  });
  @override
  List<Object?> get props => [warningCount, terminated, violationType];
}

final class ExamError extends ExamState {
  final String message;
  const ExamError(this.message);
  @override
  List<Object?> get props => [message];
}

/// Emitted when POST /exam/submit returns 400/403 because the session was
/// already terminated server-side (e.g. monitor force-terminated mid-exam).
/// The UI should navigate to ExamTerminatedScreen instead of showing an error.
final class ExamTerminatedByServer extends ExamState {
  const ExamTerminatedByServer();
}

// ─── Bloc ────────────────────────────────────────────────────────────────────

class ExamBloc extends Bloc<ExamEvent, ExamState> {
  final ExamRepository _examRepository;
  final CourseRepository? _courseRepository;

  ExamBloc({
    required ExamRepository examRepository,
    CourseRepository? courseRepository,
  })  : _examRepository = examRepository,
        _courseRepository = courseRepository,
        super(ExamInitial()) {
    on<ExamListFetchRequested>(_onFetchList);
    on<ExamCourseExamsFetchRequested>(_onFetchCourseExams);
    on<ExamStartRequested>(_onStart);
    on<ExamSessionStatusRequested>(_onSessionStatus);
    on<ExamSubmitRequested>(_onSubmit);
    on<ExamFrameAnalysisRequested>(_onAnalyzeFrame);
  }

  Future<void> _onFetchList(
    ExamListFetchRequested event,
    Emitter<ExamState> emit,
  ) async {
    emit(ExamLoading());
    final result = await _examRepository.listExams(courseId: event.courseId);
    result.fold(
      (f) { if (!_handleSessionExpiry(f)) emit(ExamError(f.message)); },
      (exams) => emit(ExamListLoaded(exams)),
    );
  }

  Future<void> _onFetchCourseExams(
    ExamCourseExamsFetchRequested event,
    Emitter<ExamState> emit,
  ) async {
    emit(ExamLoading());
    final courseRepo = _courseRepository;
    if (courseRepo == null) {
      emit(const ExamError('CourseRepository not available'));
      return;
    }
    final result = await courseRepo.getCourseExams(event.courseId);
    result.fold(
      (f) => emit(ExamError(f.message)),
      (exams) => emit(ExamCourseExamsLoaded(exams)),
    );
  }

  Future<void> _onStart(
    ExamStartRequested event,
    Emitter<ExamState> emit,
  ) async {
    emit(ExamLoading());
    final result = await _examRepository.startExam(examId: event.examId);
    result.fold(
      (f) { if (!_handleSessionExpiry(f)) emit(ExamError(f.message)); },
      (session) => emit(ExamSessionActive(session)),
    );
  }

  Future<void> _onSessionStatus(
    ExamSessionStatusRequested event,
    Emitter<ExamState> emit,
  ) async {
    final result =
        await _examRepository.getSessionStatus(sessionId: event.sessionId);
    result.fold(
      (f) { if (!_handleSessionExpiry(f)) emit(ExamError(f.message)); },
      (session) => emit(ExamSessionActive(session)),
    );
  }

  Future<void> _onSubmit(
    ExamSubmitRequested event,
    Emitter<ExamState> emit,
  ) async {
    emit(ExamLoading());
    final result = await _examRepository.submitExam(
      sessionId: event.sessionId,
      answers: event.answers,
    );
    result.fold(
      (f) {
        if (_handleSessionExpiry(f)) return;
        // If the session was already terminated server-side, treat submit
        // as a termination rather than a generic error (Issue 7).
        if (f is ServerFailure && (f.statusCode == 403 || f.statusCode == 400)) {
          emit(const ExamTerminatedByServer());
        } else {
          emit(ExamError(f.message));
        }
      },
      (submitResult) => emit(ExamSubmitted(submitResult)),
    );
  }

  Future<void> _onAnalyzeFrame(
    ExamFrameAnalysisRequested event,
    Emitter<ExamState> emit,
  ) async {
    final result = await _examRepository.analyzeFrame(
      sessionId: event.sessionId,
      frameBytes: event.frameBytes,
    );
    result.fold(
      (f) => null, // Silently ignore network errors — don't interrupt the exam
      (response) => emit(ExamViolationAcknowledged(
        warningCount:  response.warningCount,
        terminated:    response.sessionStatus == SessionStatus.terminated,
        violationType: response.violationType,
      )),
    );
  }

  /// Checks if [failure] is a session expiry and, if so, triggers the
  /// global logout flow via navigatorKey rather than emitting a plain error.
  /// Returns true if it handled the failure (caller should not emit further).
  bool _handleSessionExpiry(Failure failure) {
    if (failure is SessionExpiredFailure) {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
      return true;
    }
    return false;
  }
}
