// lib/features/exam/presentation/screens/exam_instructions_screen.dart
//
// Wired to AuthBloc — reads the authenticated student name from state.
// Exam start navigates to ExamScreen passing the examId from DashboardScreen
// route args (key: 'examId') so ExamScreen can call POST /exam/start.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/services/camera_service.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/models.dart';
import '../widgets/greeting_bar.dart';
import '../widgets/instructions_card.dart';

class ExamInstructionsScreen extends StatefulWidget {
  const ExamInstructionsScreen({super.key});

  @override
  State<ExamInstructionsScreen> createState() =>
      _ExamInstructionsScreenState();
}

class _ExamInstructionsScreenState extends State<ExamInstructionsScreen>
    with WidgetsBindingObserver {
  bool _cameraConsent = false;
  bool _examStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_examStarted && state == AppLifecycleState.paused) {
      SystemChannels.platform
          .invokeMethod<void>('SystemNavigator.pop')
          .catchError((_) {});
    }
  }

  void _onStartExam(int? examId) async {
    if (!_cameraConsent) return;

    if (examId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No exam selected. Go back and choose an exam first.'),
        backgroundColor: Color(0xFFB71C1C),
      ));
      return;
    }

    final ok = await CameraService.instance.init();
    if (!ok) {
      _showCameraInitError();
      return;
    }

    setState(() => _examStarted = true);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    if (mounted) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.exam,
        arguments: {'examId': examId},
      );
    }
  }

  void _showCameraInitError() {
    final service = CameraService.instance;
    final fallback = switch (service.state) {
      CameraInitState.permissionDenied =>
        'Camera permission is required before starting the exam.',
      CameraInitState.noCamera => 'No usable camera detected on this device.',
      _ => 'Could not start camera. Please try again.',
    };

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(service.errorMessage ?? fallback),
      backgroundColor: const Color(0xFFB71C1C),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<bool> _onWillPop() async {
    if (!_examStarted) return true;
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
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final examId = args is Map ? args['examId'] as int? : null;
    final examTitle = args is Map ? args['examTitle'] as String? : null;

    final authState = context.watch<AuthBloc>().state;
    final UserProfile? user =
        authState is AuthAuthenticated ? authState.user : null;
    final String studentName = user?.name ?? user?.nationalId ?? 'Student';

    return PopScope(
      canPop: !_examStarted,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onWillPop();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GradientBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GreetingBar(studentName: studentName),
              if (examTitle != null && examTitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primaryDark.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      'Exam: $examTitle',
                      style: AppTextStyles.bodyText.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const _CameraAccessNotice(),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: InstructionsCard(
                    cameraConsent: _cameraConsent,
                    onConsentChanged: (val) {
                      setState(() => _cameraConsent = val ?? false);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _BottomNavRow(
                cameraConsent: _cameraConsent,
                onStart: () => _onStartExam(examId),
                onBack: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraAccessNotice extends StatelessWidget {
  const _CameraAccessNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3CD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6A817), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.videocam_outlined,
              color: Color(0xFFB07800), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You are not allowed to enter the exam unless you allow camera access. '
              'Please enable your camera to proceed.',
              style: AppTextStyles.bodyText.copyWith(
                fontSize: 12.5,
                color: const Color(0xFF7A5200),
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavRow extends StatelessWidget {
  final bool cameraConsent;
  final VoidCallback onStart;
  final VoidCallback onBack;

  const _BottomNavRow(
      {required this.cameraConsent,
      required this.onStart,
      required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _NavArrowButton(
              icon: Icons.arrow_back_rounded,
              onPressed: onBack,
              tooltip: 'Back',
              enabled: true),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16),
              child:
                  _StartExamButton(enabled: cameraConsent, onPressed: onStart),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool enabled;

  const _NavArrowButton(
      {required this.icon,
      required this.onPressed,
      required this.tooltip,
      required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: enabled ? onPressed : null,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.35,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF1A5F6A), Color(0xFF2E8B8B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}

class _StartExamButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const _StartExamButton({required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: enabled ? 1.0 : 0.45,
      duration: const Duration(milliseconds: 250),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: LinearGradient(
            colors: enabled
                ? [const Color(0xFF1A5F6A), const Color(0xFF2E7D8A)]
                : [AppColors.subtitleText, AppColors.subtitleText],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  )
                ]
              : [],
        ),
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30)),
          ),
          child: Text('Start Exam',
              style: AppTextStyles.buttonLabel.copyWith(fontSize: 17)),
        ),
      ),
    );
  }
}
