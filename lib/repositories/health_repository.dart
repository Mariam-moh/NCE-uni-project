import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/errors/failures.dart';
import '../core/network/dio_client.dart';
abstract interface class HealthRepository {
  Future<Either<Failure, bool>> checkHealth();
}
class HealthRepositoryImpl implements HealthRepository {
  final Dio _dio;
  HealthRepositoryImpl({required DioClient dioClient}) : _dio = dioClient.dio;
  @override
  Future<Either<Failure, bool>> checkHealth() async {
    try {
      final res = await safeRequest(() => _dio.get(ApiConstants.health), isGet: true);
      final body = res.data;
      final isOk = body is Map<String, dynamic> ? body['status']?.toString().toLowerCase() == 'ok' : false;
      return Right(isOk);
    } on Failure catch (f) {
      return Left(f);
    }
  }
}
