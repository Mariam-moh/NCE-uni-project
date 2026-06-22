// lib/repositories/exam_repository.dart

import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/dio_client.dart';
import '../models/models.dart';

abstract interface class ExamRepository {
  /// GET /exam/all?courseId=[id]
  Future<Either<Failure, List<Exam>>> listExams({int? courseId});

  /// POST /exam/start
  Future<Either<Failure, ExamSession>> startExam({required int examId});

  /// GET /exam/session/:sessionId
  Future<Either<Failure, ExamSession>> getSessionStatus({
    required int sessionId,
  });

  /// POST /exam/submit
  Future<Either<Failure, SubmitResult>> submitExam({
    required int sessionId,
    required List<AnswerInput> answers,
  });

  /// POST /exam/analyze/:sessionId  (Content-Type: application/octet-stream)
  Future<Either<Failure, ViolationResponse>> analyzeFrame({
    required int sessionId,
    required Uint8List frameBytes,
  });
}

class ExamRepositoryImpl implements ExamRepository {
  final Dio _dio;
  ExamRepositoryImpl({required DioClient dioClient}) : _dio = dioClient.dio;

  @override
  Future<Either<Failure, List<Exam>>> listExams({int? courseId}) async {
    try {
      final res = await safeRequest(
        () => _dio.get(
          ApiConstants.allExams,
          queryParameters: courseId != null
              ? <String, dynamic>{'courseId': courseId}
              : null,
        ),
        isGet: true,
      );
      return Right(
        (res.data as List<dynamic>)
            .map((e) => Exam.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, ExamSession>> startExam({required int examId}) async {
    try {
      final res = await safeRequest(
        () => _dio.post(ApiConstants.startExam, data: {'examId': examId}),
      );
      return Right(ExamSession.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, ExamSession>> getSessionStatus({
    required int sessionId,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.sessionStatus(sessionId)),
        isGet: true,
      );
      return Right(ExamSession.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, SubmitResult>> submitExam({
    required int sessionId,
    required List<AnswerInput> answers,
  }) async {
    try {
      final res = await safeRequest(
        () => _dio.post(
          ApiConstants.submitExam,
          data: {
            'sessionId': sessionId,
            'answers':   answers.map((a) => a.toJson()).toList(),
          },
        ),
      );
      return Right(SubmitResult.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, ViolationResponse>> analyzeFrame({
    required int sessionId,
    required Uint8List frameBytes,
  }) async {
    try {
      final res = await safeRequest(
        // analyzeFrame is a POST with binary data — not auto-retried.
        () => _dio.post(
          ApiConstants.analyzeFrame(sessionId),
          data: Stream.fromIterable([frameBytes]),
          options: Options(headers: {
            'Content-Type':   'application/octet-stream',
            'Content-Length': frameBytes.length,
          }),
        ),
      );
      return Right(
          ViolationResponse.fromJson(res.data as Map<String, dynamic>));
    } on Failure catch (f) {
      return Left(f);
    }
  }
}
