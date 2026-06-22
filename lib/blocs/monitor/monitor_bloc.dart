// lib/blocs/monitor/monitor_bloc.dart
//
// Covers all Monitor-role data needs:
//   • Active sessions list
//   • Session detail
//   • Exam report overview
//   • Students report (all / suspicious / normal)
//   • Violations feed (REST snapshot)
//   • Aggregated full report  GET /monitor/exam-report/{id}/report
//   • Cheating methods list
//   • Update cheating method on a session

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../core/routes/app_routes.dart';
import '../../main.dart' show navigatorKey;
import '../../models/models.dart';
import '../../repositories/monitor_repository.dart';

// ─── Events ──────────────────────────────────────────────────────────────────

sealed class MonitorEvent extends Equatable {
  const MonitorEvent();
  @override
  List<Object?> get props => [];
}

final class MonitorActiveSessionsFetched extends MonitorEvent {
  const MonitorActiveSessionsFetched();
}

final class MonitorSessionDetailFetched extends MonitorEvent {
  final int sessionId;
  const MonitorSessionDetailFetched(this.sessionId);
  @override
  List<Object?> get props => [sessionId];
}

final class MonitorExamReportFetched extends MonitorEvent {
  final int examId;
  const MonitorExamReportFetched(this.examId);
  @override
  List<Object?> get props => [examId];
}

final class MonitorStudentsReportFetched extends MonitorEvent {
  final int examId;
  final StudentReportFilter filter;
  const MonitorStudentsReportFetched(
    this.examId, {
    this.filter = StudentReportFilter.all,
  });
  @override
  List<Object?> get props => [examId, filter];
}

final class MonitorViolationsFeedFetched extends MonitorEvent {
  final int examId;
  const MonitorViolationsFeedFetched(this.examId);
  @override
  List<Object?> get props => [examId];
}

/// GET /monitor/exam-report/{examId}/report  — full aggregated report.
final class MonitorAggregatedReportFetched extends MonitorEvent {
  final int examId;
  const MonitorAggregatedReportFetched(this.examId);
  @override
  List<Object?> get props => [examId];
}

final class MonitorCheatingMethodsFetched extends MonitorEvent {
  const MonitorCheatingMethodsFetched();
}

final class MonitorCheatingMethodUpdated extends MonitorEvent {
  final int sessionId;
  final String? cheatingMethod;
  const MonitorCheatingMethodUpdated({
    required this.sessionId,
    this.cheatingMethod,
  });
  @override
  List<Object?> get props => [sessionId, cheatingMethod];
}

// ─── States ───────────────────────────────────────────────────────────────────

sealed class MonitorState extends Equatable {
  const MonitorState();
  @override
  List<Object?> get props => [];
}

final class MonitorInitial extends MonitorState {}
final class MonitorLoading extends MonitorState {}

final class MonitorActiveSessionsLoaded extends MonitorState {
  final List<ActiveSession> sessions;
  const MonitorActiveSessionsLoaded(this.sessions);
  @override
  List<Object?> get props => [sessions];
}

final class MonitorSessionDetailLoaded extends MonitorState {
  final ExamSession session;
  const MonitorSessionDetailLoaded(this.session);
  @override
  List<Object?> get props => [session];
}

final class MonitorExamReportLoaded extends MonitorState {
  final ExamReport report;
  final ExamReportMetrics metrics;
  const MonitorExamReportLoaded(this.report, this.metrics);
  @override
  List<Object?> get props => [report, metrics];
}

final class MonitorStudentsReportLoaded extends MonitorState {
  final List<StudentReportEntry> students;
  final StudentReportFilter filter;
  const MonitorStudentsReportLoaded(this.students, this.filter);
  @override
  List<Object?> get props => [students, filter];
}

final class MonitorViolationsFeedLoaded extends MonitorState {
  final List<ViolationFeedEntry> violations;
  const MonitorViolationsFeedLoaded(this.violations);
  @override
  List<Object?> get props => [violations];
}

/// Holds the raw aggregated report map from
/// GET /monitor/exam-report/{examId}/report.
final class MonitorAggregatedReportLoaded extends MonitorState {
  final Map<String, dynamic> report;
  const MonitorAggregatedReportLoaded(this.report);
  @override
  List<Object?> get props => [report];
}

final class MonitorCheatingMethodsLoaded extends MonitorState {
  final List<String> methods;
  const MonitorCheatingMethodsLoaded(this.methods);
  @override
  List<Object?> get props => [methods];
}

final class MonitorCheatingMethodUpdateSuccess extends MonitorState {}

final class MonitorError extends MonitorState {
  final String message;
  const MonitorError(this.message);
  @override
  List<Object?> get props => [message];
}

// ─── Bloc ─────────────────────────────────────────────────────────────────────

class MonitorBloc extends Bloc<MonitorEvent, MonitorState> {
  final MonitorRepository _repo;

  MonitorBloc({required MonitorRepository monitorRepository})
      : _repo = monitorRepository,
        super(MonitorInitial()) {
    on<MonitorActiveSessionsFetched>(_onActiveSessions);
    on<MonitorSessionDetailFetched>(_onSessionDetail);
    on<MonitorExamReportFetched>(_onExamReport);
    on<MonitorStudentsReportFetched>(_onStudentsReport);
    on<MonitorViolationsFeedFetched>(_onViolationsFeed);
    on<MonitorAggregatedReportFetched>(_onAggregatedReport);
    on<MonitorCheatingMethodsFetched>(_onCheatingMethods);
    on<MonitorCheatingMethodUpdated>(_onUpdateCheatingMethod);
  }

  Future<void> _onActiveSessions(
    MonitorActiveSessionsFetched _,
    Emitter<MonitorState> emit,
  ) async {
    final isFirstLoad = state is! MonitorActiveSessionsLoaded;
    if (isFirstLoad) emit(MonitorLoading());
    final r = await _repo.getActiveSessions();
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (s) => emit(MonitorActiveSessionsLoaded(s)));
  }

  Future<void> _onSessionDetail(
    MonitorSessionDetailFetched event,
    Emitter<MonitorState> emit,
  ) async {
    emit(MonitorLoading());
    final r = await _repo.getSessionDetail(sessionId: event.sessionId);
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (s) => emit(MonitorSessionDetailLoaded(s)));
  }

  Future<void> _onExamReport(
    MonitorExamReportFetched event,
    Emitter<MonitorState> emit,
  ) async {
    final isFirstLoad = state is! MonitorExamReportLoaded;
    if (isFirstLoad) emit(MonitorLoading());

    final reportR = await _repo.getExamReport(examId: event.examId);
    final studentsR = await _repo.getStudentsReport(examId: event.examId);

    reportR.fold(
      (f) {
        if (!_handleSessionExpiry(f)) emit(MonitorError(f.message));
      },
      (report) {
        studentsR.fold(
          (f) {
            if (!_handleSessionExpiry(f)) {
              emit(MonitorExamReportLoaded(
                report,
                ExamReportMetrics.fromStudentEntries(const []),
              ));
            }
          },
          (studentsReport) => emit(MonitorExamReportLoaded(
            report,
            ExamReportMetrics.fromStudentEntries(studentsReport.students),
          )),
        );
      },
    );
  }

  Future<void> _onStudentsReport(
    MonitorStudentsReportFetched event,
    Emitter<MonitorState> emit,
  ) async {
    final isFirstLoad = switch (state) {
      MonitorStudentsReportLoaded(:final filter) => filter != event.filter,
      _ => true,
    };
    if (isFirstLoad) emit(MonitorLoading());
    final r = await _repo.getStudentsReport(
      examId: event.examId,
      filter: event.filter,
    );
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (s) => emit(MonitorStudentsReportLoaded(s.students, event.filter)));
  }

  Future<void> _onViolationsFeed(
    MonitorViolationsFeedFetched event,
    Emitter<MonitorState> emit,
  ) async {
    // Only show the loading spinner on the very first fetch (list is empty).
    // Background polls (every 5 s) skip MonitorLoading so the UI doesn't
    // flicker back to a spinner while the existing list is still valid.
    final isFirstLoad = state is! MonitorViolationsFeedLoaded;
    if (isFirstLoad) emit(MonitorLoading());
    final r = await _repo.getViolationsFeed(examId: event.examId);
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (v) => emit(MonitorViolationsFeedLoaded(v)));
  }

  Future<void> _onAggregatedReport(
    MonitorAggregatedReportFetched event,
    Emitter<MonitorState> emit,
  ) async {
    emit(MonitorLoading());
    final r = await _repo.getAggregatedReport(examId: event.examId);
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (data) => emit(MonitorAggregatedReportLoaded(data)));
  }

  Future<void> _onCheatingMethods(
    MonitorCheatingMethodsFetched _,
    Emitter<MonitorState> emit,
  ) async {
    emit(MonitorLoading());
    final r = await _repo.getCheatingMethods();
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (m) => emit(MonitorCheatingMethodsLoaded(m)));
  }

  Future<void> _onUpdateCheatingMethod(
    MonitorCheatingMethodUpdated event,
    Emitter<MonitorState> emit,
  ) async {
    emit(MonitorLoading());
    final r = await _repo.updateCheatingMethod(
      sessionId: event.sessionId,
      cheatingMethod: event.cheatingMethod,
    );
    r.fold((f) { if (!_handleSessionExpiry(f)) emit(MonitorError(f.message)); },
        (_) => emit(MonitorCheatingMethodUpdateSuccess()));
  }

  /// Routes session-expiry failures to the global login redirect instead of
  /// surfacing a generic error banner. Returns true if it handled the failure.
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
