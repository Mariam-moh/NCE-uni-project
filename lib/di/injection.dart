// lib/di/injection.dart

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../blocs/auth/auth_bloc.dart';
import '../blocs/dean/dean_bloc.dart';
import '../blocs/exam/exam_bloc.dart';
import '../blocs/monitor/monitor_bloc.dart';
import '../core/network/dio_client.dart';
import '../core/services/violation_ws_service.dart';
import '../core/storage/token_storage.dart';
import '../repositories/auth_repository.dart';
import '../repositories/course_repository.dart';
import '../repositories/exam_repository.dart';
import '../repositories/health_repository.dart';
import '../repositories/monitor_repository.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  // ── Storage ──────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  getIt.registerLazySingleton<TokenStorage>(
    () => SecureTokenStorage(storage: getIt<FlutterSecureStorage>()),
  );

  // ── Network ───────────────────────────────────────────────────────────────
  // Singleton so all repositories share one Dio instance and the
  // AuthInterceptor's refresh-lock is effective app-wide.
  getIt.registerLazySingleton<DioClient>(
    () => DioClient(tokenStorage: getIt<TokenStorage>()),
  );

  // ── Repositories ──────────────────────────────────────────────────────────
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      dioClient:    getIt<DioClient>(),
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  getIt.registerLazySingleton<CourseRepository>(
    () => CourseRepositoryImpl(dioClient: getIt<DioClient>()),
  );

  getIt.registerLazySingleton<ExamRepository>(
    () => ExamRepositoryImpl(dioClient: getIt<DioClient>()),
  );

  // ViolationRepository is intentionally NOT registered here.
  // POST /ai/violation requires an internal server key and is never called
  // from the Flutter client. The stub class in violation_repository.dart is
  // kept as documentation only. Student frame analysis goes through
  // ExamRepository.analyzeFrame(); monitor classification goes through
  // MonitorRepository.updateCheatingMethod().
  getIt.registerLazySingleton<HealthRepository>(
    () => HealthRepositoryImpl(dioClient: getIt<DioClient>()),
  );

  getIt.registerLazySingleton<MonitorRepository>(
    () => MonitorRepositoryImpl(dioClient: getIt<DioClient>()),
  );

  // ViolationSocketService is a hand-rolled singleton; expose it through getIt
  // so screens can resolve TokenStorage alongside it without knowing the type.
  getIt.registerLazySingleton<ViolationSocketService>(
    () => ViolationSocketService.instance,
  );

  // ── Blocs ─────────────────────────────────────────────────────────────────
  // AuthBloc is a SINGLETON: one instance for the whole app lifetime.
  // It is provided at the widget tree root via BlocProvider<AuthBloc> in
  // main.dart. Screens read it with context.read<AuthBloc>() and never call
  // getIt<AuthBloc>() directly. This guarantees that AuthSessionExpired and
  // token-refresh events are observed app-wide from a single source of truth.
  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(authRepository: getIt<AuthRepository>()),
  );

  // ExamBloc — factory: fresh instance per exam session.
  // Accepts an optional CourseRepository for the Dean flow
  // (fetching course-specific exams via GET /courses/{id}/exams).
  getIt.registerFactory<ExamBloc>(
    () => ExamBloc(
      examRepository:   getIt<ExamRepository>(),
      courseRepository: getIt<CourseRepository>(),
    ),
  );

  // MonitorBloc — factory: fresh instance per monitor screen.
  getIt.registerFactory<MonitorBloc>(
    () => MonitorBloc(monitorRepository: getIt<MonitorRepository>()),
  );

  // DeanBloc — factory: fresh instance per dean screen.
  getIt.registerFactory<DeanBloc>(
    () => DeanBloc(
      courseRepository:  getIt<CourseRepository>(),
      monitorRepository: getIt<MonitorRepository>(),
    ),
  );
}
