// lib/repositories/course_repository.dart

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/dio_client.dart';
import '../models/models.dart';

abstract interface class CourseRepository {
  /// GET /courses/my  — Student role
  Future<Either<Failure, List<Course>>> getMyCourses();

  /// GET /courses/  — Dean / Monitor role
  Future<Either<Failure, List<Course>>> getAllCourses();

  /// GET /courses/:courseId/exams
  Future<Either<Failure, List<CourseExam>>> getCourseExams(int courseId);
}

class CourseRepositoryImpl implements CourseRepository {
  final Dio _dio;
  CourseRepositoryImpl({required DioClient dioClient}) : _dio = dioClient.dio;

  @override
  Future<Either<Failure, List<Course>>> getMyCourses() async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.myCourses),
        isGet: true,
      );
      return Right(
        (res.data as List<dynamic>)
            .map((e) => Course.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, List<Course>>> getAllCourses() async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.allCourses),
        isGet: true,
      );
      return Right(
        (res.data as List<dynamic>)
            .map((e) => Course.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }

  @override
  Future<Either<Failure, List<CourseExam>>> getCourseExams(int courseId) async {
    try {
      final res = await safeRequest(
        () => _dio.get(ApiConstants.courseExams(courseId)),
        isGet: true,
      );
      return Right(
        (res.data as List<dynamic>)
            .map((e) => CourseExam.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on Failure catch (f) {
      return Left(f);
    }
  }
}
