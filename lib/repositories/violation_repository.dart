// lib/repositories/violation_repository.dart
//
// POST /ai/violation is an internal endpoint requiring x-internal-key.
// The Flutter client does NOT call it directly.
//
// Student frame analysis   → ExamRepository.analyzeFrame()
// Monitor classification   → MonitorRepository.updateCheatingMethod()
//
// This stub exists solely for DI compatibility.

import 'package:dartz/dartz.dart';

import '../core/errors/failures.dart';
import '../models/models.dart';

abstract interface class ViolationRepository {
  Future<Either<Failure, ViolationResponse>> logViolation({
    required int sessionId,
    required ViolationType type,
    String? evidenceUrl,
  });
}

class ViolationRepositoryImpl implements ViolationRepository {
  ViolationRepositoryImpl({required dynamic dioClient});

  @override
  Future<Either<Failure, ViolationResponse>> logViolation({
    required int sessionId,
    required ViolationType type,
    String? evidenceUrl,
  }) async {
    // Internal-only endpoint — not reachable without x-internal-key.
    return const Left(ForbiddenFailure());
  }
}
