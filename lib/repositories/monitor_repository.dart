// lib/repositories/monitor_repository.dart

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/dio_client.dart';
import '../models/models.dart';

enum StudentReportFilter { all, suspicious, normal }

extension StudentReportFilterX on StudentReportFilter {
  String? get queryParam => switch (this) {
        StudentReportFilter.all        => null,
        StudentReportFilter.suspicious => 'suspicious',
        StudentReportFilter.normal     => 'normal',
      };
}

abstract interface class MonitorRepository {
  Future<Either<Failure, List<ActiveSession>>>    getActiveSessions();
  Future<Either<Failure, ExamSession>>            getSessionDetail({required int sessionId});
  Future<Either<Failure, ExamReport>>             getExamReport({required int examId});
  Future<Either<Failure, StudentsReport>>         getStudentsReport({
    required int examId,
    StudentReportFilter filter = StudentReportFilter.all,
  });
  Future<Either<Failure, List<ViolationFeedEntry>>> getViolationsFeed({required int examId});
  Future<Either<Failure, Map<String, dynamic>>>   getAggregatedReport({required int examId});
  Future<Either<Failure, List<String>>>           getCheatingMethods();
  Future<Either<Failure, void>>                   updateCheatingMethod({
    required int sessionId,
    required String? cheatingMethod,
  });
}

class MonitorRepositoryImpl implements MonitorRepository {
  final Dio _dio;
  MonitorRepositoryImpl({required DioClient dioClient}) : _dio = dioClient.dio;

  @override
  Future<Either<Failure, List<ActiveSession>>> getActiveSessions() async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.activeSessions),
        isGet: true,
      );
      return Right(
        (res.data as List<dynamic>)
            .map((e) => ActiveSession.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, ExamSession>> getSessionDetail({
    required int sessionId,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.monitorSession(sessionId)),
        isGet: true,
      );
      return Right(ExamSession.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, ExamReport>> getExamReport({
    required int examId,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.examReport(examId)),
        isGet: true,
      );
      return Right(ExamReport.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, StudentsReport>> getStudentsReport({
    required int examId,
    StudentReportFilter filter = StudentReportFilter.all,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(
          ApiConstants.studentsReport(examId),
          queryParameters: filter.queryParam != null
              ? {'type': filter.queryParam}
              : null,
        ),
        isGet: true,
      );
      return Right(
        StudentsReport.fromJson(res.data as Map<String, dynamic>),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, List<ViolationFeedEntry>>> getViolationsFeed({
    required int examId,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.violationsFeed(examId)),
        isGet: true,
      );
      final body = res.data as Map<String, dynamic>;
      return Right(
        (body['violations'] as List<dynamic>? ?? [])
            .map((e) => ViolationFeedEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getAggregatedReport({
    required int examId,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.aggregatedReport(examId)),
        isGet: true,
      );
      return Right((res.data as Map<String, dynamic>?) ?? {});
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, List<String>>> getCheatingMethods() async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.cheatingMethods),
        isGet: true,
      );
      // API returns: [ { "value": "LOOKING_LEFT", "label": "Looking left" }, ... ]
      final list = (res.data as List<dynamic>)
          .map((e) {
            if (e is Map<String, dynamic>) {
              return e['value']?.toString() ?? '';
            }
            return e.toString();
          })
          .where((s) => s.isNotEmpty)
          .toList();
      return Right(list);
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, void>> updateCheatingMethod({
    required int sessionId,
    required String? cheatingMethod,
  }) async {
    try {
      await safeRequest(
        // PATCH — not idempotent-retried.
        () => _dio.patch(
          ApiConstants.updateCheatingMethod(sessionId),
          data: {'cheatingMethod': cheatingMethod},
        ),
      );
      return const Right(null);
    } on Failure catch (f) {
      return Left(f);
    }
  }
}
