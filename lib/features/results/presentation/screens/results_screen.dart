// lib/features/results/presentation/screens/results_screen.dart
//
// Wired: receives real SubmitResult from ExamScreen after POST /exam/submit.
//
// Route args expected (Map):
//   'submitResult'  : SubmitResult   — score, correctAnswers, totalQuestions
//   'warningCount'  : int
//   'examTitle'     : String?

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/models.dart';
import '../../../exam/presentation/widgets/exam_top_bar.dart';
import '../widgets/result_row_tile.dart';
import '../widgets/results_header.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeIn));

    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.10), end: Offset.zero)
        .animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));

    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  void _onExit() {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final SubmitResult? submitResult =
        args?['submitResult'] as SubmitResult?;
    final int warningCount = (args?['warningCount'] as int?) ?? 0;
    final String examTitle = (args?['examTitle'] as String?) ?? 'Exam';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onExit();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GradientBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExamTopBar(
                subject: examTitle,
                studentName: '',
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          const ResultsHeader(),
                          const SizedBox(height: 22),
                          if (submitResult != null) ...[
                            ResultRowTile(
                              label: 'Score',
                              value:
                                  '${submitResult.score.toStringAsFixed(1)}%',
                              valueColor: submitResult.score >= 50
                                  ? const Color(0xFF1A7A4A)
                                  : Colors.redAccent,
                            ),
                            ResultRowTile(
                              label: 'Total Questions',
                              value: '${submitResult.totalQuestions}',
                            ),
                            ResultRowTile(
                              label: 'Correct Answers',
                              value: '${submitResult.correctAnswers}',
                              valueColor: const Color(0xFF1A7A4A),
                            ),
                            ResultRowTile(
                              label: 'Wrong Answers',
                              value:
                                  '${submitResult.totalQuestions - submitResult.correctAnswers}',
                              valueColor:
                                  (submitResult.totalQuestions -
                                              submitResult.correctAnswers) >
                                          0
                                      ? Colors.redAccent
                                      : AppColors.darkText,
                            ),
                          ] else
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Exam submitted successfully.',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyText
                                    .copyWith(color: AppColors.subtitleText),
                              ),
                            ),
                          if (warningCount > 0)
                            ResultRowTile(
                              label: 'Warnings',
                              value: '$warningCount',
                              valueColor: Colors.orange,
                            ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _BottomNavBar(onExit: _onExit),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bottom nav bar ────────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  final VoidCallback onExit;
  const _BottomNavBar({required this.onExit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _NavArrow(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Exit',
              onPressed: onExit),
          Container(
            height: 48,
            width: 110,
            margin: const EdgeInsets.only(left: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                colors: [Color(0xFF1A5F6A), Color(0xFF2E7D8A)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.32),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: ElevatedButton(
              onPressed: onExit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: Text('Exit',
                  style: AppTextStyles.buttonLabel.copyWith(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _NavArrow(
      {required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onPressed,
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
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.28),
                blurRadius: 9,
                offset: const Offset(0, 3),
              )
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
