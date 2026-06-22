// lib/features/exam/presentation/screens/exam_screen.dart
//
// Wired to ExamBloc:
//   • On init  : POST /exam/start  (examId from route args)
//   • Questions: ExamSession.questions — MCQ when options[] is present
//   • Timer    : session.exam.duration × 60 seconds
//   • Submit   : POST /exam/submit  → navigates to ResultsScreen
//   • Terminate: navigates to ExamTerminatedScreen on max warnings
//
// Route args expected: Map { 'examId': int }

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/exam/exam_bloc.dart';
import '../../../../core/constants/warning_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/camera_service.dart';
import '../../../../core/services/exam_lock_service.dart';
import '../../../../core/services/violation_ws_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../di/injection.dart';
import '../../../../models/models.dart';
import '../../../warnings/presentation/widgets/warning_banner.dart';
import '../../../warnings/presentation/widgets/warning_dots_indicator.dart';
import '../widgets/answer_choice_tile.dart';
import '../widgets/exam_bottom_bar.dart';
import '../widgets/exam_progress_bar.dart';
import '../widgets/exam_timer.dart';
import '../widgets/exam_top_bar.dart';
import '../widgets/question_card.dart';

// ── Thin wrapper that provides the blocs ─────────────────────────────────────

class ExamScreen extends StatelessWidget {
  const ExamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final examId = args is Map ? (args['examId'] as int?) : null;

    return BlocProvider(
      create: (_) {
        final bloc = getIt<ExamBloc>();
        if (examId != null) bloc.add(ExamStartRequested(examId));
        return bloc;
      },
      child: _ExamView(examId: examId),
    );
  }
}

// ── Main exam view ────────────────────────────────────────────────────────────

class _ExamView extends StatefulWidget {
  final int? examId;
  const _ExamView({this.examId});

  @override
  State<_ExamView> createState() => _ExamViewState();
}

class _ExamViewState extends State<_ExamView>
    with SingleTickerProviderStateMixin {
  // ── Session data ───────────────────────────────────────────────────────────
  ExamSession? _session;
  List<ExamQuestion> _questions = [];
  // questionId → selected option text (MCQ answer sent to POST /exam/submit)
  final Map<int, String> _answers = {};

  // ── State ──────────────────────────────────────────────────────────────────
  int _currentIndex = 0;
  int _remainingSeconds = 0;
  bool _isSubmitting = false;
  bool _lockTaskStarted = false;
  bool _timerStarted = false;

  // ── Warning state ──────────────────────────────────────────────────────────
  int _warningCount = 0;
  bool _bannerVisible = false;
  int _lastBannerCount = 0;
  ViolationType? _lastViolationType;

  // ── Timer ──────────────────────────────────────────────────────────────────
  Timer? _countdownTimer;
  Timer? _statusPollTimer;
  bool _frameAnalysisPending = false;
  bool _proctoringActive = false;
  bool _terminationScheduled = false;
  StreamSubscription<LiveViolationEvent>? _violationSub;
  StreamSubscription<SessionTerminatedEvent>? _terminatedSub;

  // ── Slide animation ────────────────────────────────────────────────────────
  late final AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;

  // ── Getters ────────────────────────────────────────────────────────────────
  ExamQuestion? get _current =>
      _questions.isNotEmpty ? _questions[_currentIndex] : null;
  String get _currentAnswer =>
      _current != null ? (_answers[_current!.id] ?? '') : '';
  bool get _isLastQuestion =>
      _questions.isNotEmpty && _currentIndex == _questions.length - 1;
  bool get _hasAnswer => _currentAnswer.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _tryStartLockTask();

    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _slideAnim = _buildSlide(forward: true);
    _slideCtrl.value = 1.0;
  }

  @override
  void dispose() {
    if (_lockTaskStarted) ExamLockService.stopLockTask();
    _countdownTimer?.cancel();
    _statusPollTimer?.cancel();
    _violationSub?.cancel();
    _terminatedSub?.cancel();
    getIt<ViolationSocketService>().disconnect();
    _slideCtrl.dispose();
    CameraService.instance.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _onSessionLoaded(ExamSession session) {
    if (_timerStarted) return;
    setState(() {
      _session = session;
      _questions = session.questions;
      _warningCount = session.warningCount;
      _remainingSeconds = (session.examDuration ?? 60) * 60;
      _timerStarted = true;
    });

    _statusPollTimer?.cancel();
    _statusPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final sid = _session?.id;
      if (!mounted || sid == null) return;
      if (_frameAnalysisPending) return;
      context.read<ExamBloc>().add(ExamSessionStatusRequested(sid));
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _autoSubmit();
        }
      });
    });

    _startProctoring(session);
  }

  /// Sends camera frames to POST /exam/analyze and listens for real-time
  /// violation events (look left/right, etc.) over Socket.IO.
  Future<void> _startProctoring(ExamSession session) async {
    if (!CameraService.instance.isInitialized) {
      final ok = await CameraService.instance.init();
      if (!ok) {
        if (mounted) setState(() => _proctoringActive = false);
        return;
      }
    }

    CameraService.instance.startMonitoring(
      sessionId: session.id,
      onFrameCaptured: (sessionId, frameBytes) {
        if (!mounted || _isSubmitting) return;
        setState(() {
          _frameAnalysisPending = true;
          _proctoringActive = true;
        });
        context.read<ExamBloc>().add(ExamFrameAnalysisRequested(
              sessionId: sessionId,
              frameBytes: frameBytes,
            ));
      },
    );

    if (mounted) {
      setState(() => _proctoringActive = CameraService.instance.isMonitoring);
    }

    await _connectViolationSocket(session.id);
  }

  Future<void> _connectViolationSocket(int sessionId) async {
    await _violationSub?.cancel();
    await _terminatedSub?.cancel();

    final ws = getIt<ViolationSocketService>();
    await ws.connect(
      tokenStorage: getIt<TokenStorage>(),
      sessionId: sessionId,
    );

    _violationSub = ws.violationStream.listen((event) {
      final type = event.violationType.isNotEmpty
          ? ViolationTypeX.fromString(event.violationType)
          : null;

      _handleViolationUpdate(
        warningCount: event.warningCount,
        violationType: type,
        terminated: event.warningCount >= WarningConstants.maxWarnings,
      );
    });

    _terminatedSub = ws.terminatedStream.listen((_) {
      _handleViolationUpdate(
        warningCount: WarningConstants.maxWarnings,
        terminated: true,
      );
    });
  }

  Future<void> _tryStartLockTask() async {
    final started = await ExamLockService.startLockTask();
    if (!mounted) return;
    _lockTaskStarted = started;
  }

  // ── Warning ────────────────────────────────────────────────────────────────

  void _triggerWarning({ViolationType? type}) {
    if (_isSubmitting) return;
    if (_warningCount <= _lastBannerCount) return;
    _lastBannerCount = _warningCount;
    setState(() {
      _lastViolationType = type;
      _bannerVisible = true;
    });
  }

  void _onBannerDismissed() {
    if (!mounted) return;
    setState(() => _bannerVisible = false);
  }

  void _handleViolationUpdate({
    required int warningCount,
    ViolationType? violationType,
    required bool terminated,
  }) {
    if (!mounted || _isSubmitting || _terminationScheduled) return;

    // Ignore stale websocket/analyze events that would lower the count.
    if (warningCount < _warningCount && !terminated) return;

    final increased = warningCount > _warningCount;
    setState(() {
      _warningCount = warningCount;
      if (violationType != null) _lastViolationType = violationType;
    });

    if (increased) {
      _triggerWarning(type: violationType);
    }

    if (terminated ||
        warningCount >= WarningConstants.maxWarnings ||
        _session?.status == SessionStatus.terminated) {
      _terminationScheduled = true;
      Future.delayed(
        WarningConstants.bannerDuration + const Duration(milliseconds: 400),
        _showLimitExceededAndTerminate,
      );
    }
  }

  void _showLimitExceededAndTerminate() {
    if (!mounted || _isSubmitting) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.block_rounded, color: Colors.white, size: 20),
        SizedBox(width: 10),
        Expanded(
          child: Text("You've exceeded the warning limit. Exam terminated.",
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white)),
        ),
      ]),
      backgroundColor: const Color(0xFFB71C1C),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 3),
    ));
    Future.delayed(const Duration(seconds: 2), _terminateExam);
  }

  void _terminateExam() {
    if (!mounted || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    _countdownTimer?.cancel();
    CameraService.instance.stopMonitoring();
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.examTerminated,
      arguments: _warningCount,
    );
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  Animation<Offset> _buildSlide({required bool forward}) =>
      Tween<Offset>(
        begin: Offset(forward ? 1.0 : -1.0, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));

  Future<void> _animateTo({required bool forward}) async {
    _slideAnim = _buildSlide(forward: forward);
    _slideCtrl.value = 0.0;
    await _slideCtrl.forward();
  }

  void _onAnswerChanged(int questionId, String text) {
    setState(() => _answers[questionId] = text);
  }

  void _clearAnswer() {
    if (_current == null) return;
    setState(() => _answers.remove(_current!.id));
  }

  Future<void> _goNext() async {
    if (_isLastQuestion) {
      _submitExam();
      return;
    }
    await _animateTo(forward: true);
    setState(() => _currentIndex++);
  }

  void _autoSubmit() {
    _countdownTimer?.cancel();
    _submitExam();
  }

  void _submitExam() {
    if (_isSubmitting || _session == null) return;
    setState(() => _isSubmitting = true);
    _countdownTimer?.cancel();
    CameraService.instance.stopMonitoring();

    final answerList = _answers.entries
        .map((e) => AnswerInput(questionId: e.key, answer: e.value))
        .toList();

    context.read<ExamBloc>().add(ExamSubmitRequested(
          sessionId: _session!.id,
          answers: answerList,
        ));
  }

  void _showLockedSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.lock_outline, color: Colors.white, size: 18),
        SizedBox(width: 10),
        Expanded(
            child: Text('You cannot leave the app during an active exam.',
                style: TextStyle(fontSize: 13))),
      ]),
      backgroundColor: AppColors.primaryDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 3),
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ExamBloc, ExamState>(
          listener: (context, state) {
            if (state is ExamSessionActive && !_timerStarted) {
              _onSessionLoaded(state.session);
            }
            if (state is ExamSessionActive && _timerStarted) {
              final newCount = state.session.warningCount;
              if (newCount != _warningCount ||
                  state.session.status == SessionStatus.terminated) {
                _handleViolationUpdate(
                  warningCount: newCount,
                  terminated: state.session.status == SessionStatus.terminated ||
                      newCount >= WarningConstants.maxWarnings,
                );
              }
            }
            if (state is ExamViolationAcknowledged) {
              if (mounted) {
                setState(() => _frameAnalysisPending = false);
                _handleViolationUpdate(
                  warningCount: state.warningCount,
                  violationType: state.violationType,
                  terminated: state.terminated ||
                      state.warningCount >= WarningConstants.maxWarnings,
                );
              }
            }
            if (state is ExamSubmitted) {
              Navigator.of(context).pushReplacementNamed(
                AppRoutes.results,
                arguments: {
                  'submitResult': state.result,
                  'warningCount': _warningCount,
                  'examTitle': _session?.examTitle ?? 'Exam',
                },
              );
            }
            if (state is ExamTerminatedByServer) {
              _terminateExam();
            }
            if (state is ExamError && !_isSubmitting) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ));
            }
          },
        ),
      ],
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _showLockedSnackBar();
        },
        child: BlocBuilder<ExamBloc, ExamState>(
          builder: (context, examState) {
            if (widget.examId == null) {
              return _ExamMessageScaffold(
                title: 'Exam unavailable',
                message: 'No exam was selected. Go back and choose an exam first.',
                onBack: () => Navigator.of(context).pop(),
              );
            }

            if (examState is ExamError) {
              return _ExamMessageScaffold(
                title: 'Could not start exam',
                message: examState.message,
                onBack: () => Navigator.of(context).pop(),
              );
            }

            if (examState is ExamLoading ||
                examState is ExamInitial ||
                (examState is ExamSessionActive && !_timerStarted)) {
              return Scaffold(
                backgroundColor: Colors.transparent,
                body: GradientBackground(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 16),
                        Text('Starting exam...',
                            style: AppTextStyles.bodyText
                                .copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              );
            }

            final String examTitle =
                _session?.examTitle ?? 'Exam #${_session?.examId ?? ''}';

            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                final studentName = authState is AuthAuthenticated
                    ? (authState.user.name ?? authState.user.nationalId)
                    : 'Student';

                return Scaffold(
                  backgroundColor: Colors.transparent,
                  body: Stack(
                    children: [
                      GradientBackground(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ExamTopBar(
                              subject: examTitle,
                              studentName: studentName,
                              isLive: _timerStarted,
                              proctoringActive: _proctoringActive,
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: _warningCount > 0
                                  ? WarningDotsIndicator(
                                      key: ValueKey(_warningCount),
                                      warningCount: _warningCount)
                                  : const SizedBox(height: 0),
                            ),
                            const SizedBox(height: 6),
                            ExamTimer(remainingSeconds: _remainingSeconds),
                            const SizedBox(height: 10),
                            ExamProgressBar(
                              currentQuestion: _questions.isNotEmpty
                                  ? _currentIndex + 1
                                  : 0,
                              totalQuestions: _questions.length,
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: _questions.isEmpty
                                  ? _ExamMessageScaffold(
                                      title: 'No questions loaded',
                                      message:
                                          'Exam "${_session?.examTitle ?? 'Unknown'}" has no questions on the server yet. '
                                          'Go back and choose "Proctor Test Exam" or ask the dean to add questions.',
                                      onBack: () =>
                                          Navigator.of(context).pop(),
                                      embedded: true,
                                    )
                                  : SlideTransition(
                                      position: _slideAnim,
                                      child: _QuestionBody(
                                        key: ValueKey(_currentIndex),
                                        question: _current!,
                                        selectedAnswer: _currentAnswer,
                                        questionNumber: _currentIndex + 1,
                                        totalQuestions: _questions.length,
                                        onAnswerSelected: (option) =>
                                            _onAnswerChanged(_current!.id, option),
                                      ),
                                    ),
                            ),
                            ExamBottomBar(
                              onNext: _goNext,
                              onClear: _clearAnswer,
                              isLastQuestion: _isLastQuestion,
                              hasSelection: _hasAnswer,
                            ),
                          ],
                        ),
                      ),
                      if (_bannerVisible)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: WarningBanner(
                            key: ValueKey(_warningCount),
                            warningCount: _warningCount,
                            maxWarnings: WarningConstants.maxWarnings,
                            onDismissed: _onBannerDismissed,
                            violationType: _lastViolationType,
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// ── Error / empty-state panel ─────────────────────────────────────────────────

class _ExamMessageScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onBack;
  final bool embedded;

  const _ExamMessageScaffold({
    required this.title,
    required this.message,
    required this.onBack,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: embedded ? AppColors.primaryDark : Colors.white,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading1.copyWith(
              fontSize: 18,
              color: embedded ? AppColors.primaryDark : Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText.copyWith(
              color: embedded ? AppColors.subtitleText : Colors.white70,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          NceButton(label: 'Go Back', onPressed: onBack),
        ],
      ),
    );

    if (embedded) return Center(child: content);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(child: Center(child: content)),
    );
  }
}

// ── Question body (MCQ) ───────────────────────────────────────────────────────

class _QuestionBody extends StatelessWidget {
  final ExamQuestion question;
  final String selectedAnswer;
  final int questionNumber;
  final int totalQuestions;
  final void Function(String option) onAnswerSelected;

  const _QuestionBody({
    super.key,
    required this.question,
    required this.selectedAnswer,
    required this.questionNumber,
    required this.totalQuestions,
    required this.onAnswerSelected,
  });

  static String _choiceLabel(int index) =>
      String.fromCharCode(65 + index); // A, B, C, D …

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuestionCard(
            questionText: question.text,
            questionNumber: questionNumber,
            totalQuestions: totalQuestions,
          ),
          const SizedBox(height: 12),
          if (question.options.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'No answer choices were loaded for this question.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyText.copyWith(
                  color: AppColors.subtitleText,
                ),
              ),
            )
          else
            ...List.generate(question.options.length, (index) {
              final option = question.options[index];
              return AnswerChoiceTile(
                label: _choiceLabel(index),
                text: option,
                isSelected: selectedAnswer == option,
                onTap: () => onAnswerSelected(option),
              );
            }),
        ],
      ),
    );
  }
}
