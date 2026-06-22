import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/warning_constants.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../widgets/termination_card.dart';

/// Exam Termination Screen.
///
/// Shown when the student exceeds [WarningConstants.maxWarnings] violations.
/// The exam is fully locked — back navigation is blocked.
/// The only exit is the "Return to Home" button which goes back to Login,
/// clearing the entire navigation stack.
class ExamTerminatedScreen extends StatefulWidget {
  const ExamTerminatedScreen({super.key});

  @override
  State<ExamTerminatedScreen> createState() => _ExamTerminatedScreenState();
}

class _ExamTerminatedScreenState extends State<ExamTerminatedScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    // Restore system UI (unlock immersive mode)
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeIn));

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut));

    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  void _returnToHome() {
    // Clear entire navigation stack and go to login
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Read warning count passed via route arguments (defaults to max)
    final int warningCount =
        ModalRoute.of(context)?.settings.arguments as int? ?? WarningConstants.maxWarnings;

    return PopScope(
      canPop: false, // Fully locked
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                // ── Top spacer ────────────────────────────────────────
                const Spacer(flex: 3),

                // ── Animated termination card ─────────────────────────
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: TerminationCard(warningCount: warningCount),
                  ),
                ),

                const Spacer(flex: 2),

                // ── Bottom nav bar ────────────────────────────────────
                FadeTransition(
                  opacity: _fadeAnim,
                  child: _BottomNavBar(onReturn: _returnToHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Bottom Nav Bar ────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  final VoidCallback onReturn;
  const _BottomNavBar({required this.onReturn});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavArrow(icon: Icons.arrow_back_rounded, tooltip: 'Return Home', onPressed: onReturn),
          Container(
            height: 50,
            width: 160,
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
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: onReturn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              icon: const Icon(Icons.home_outlined, color: Colors.white, size: 18),
              label: Text('Return Home', style: AppTextStyles.buttonLabel.copyWith(fontSize: 14)),
            ),
          ),
          _NavArrow(icon: Icons.arrow_forward_rounded, tooltip: 'Return Home', onPressed: onReturn),
        ],
      ),
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _NavArrow({required this.icon, required this.tooltip, required this.onPressed});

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
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
