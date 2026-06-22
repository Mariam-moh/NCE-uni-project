import 'package:flutter/material.dart';
import '../../../../core/constants/warning_constants.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/warning_triangle_painter.dart';

/// The main content card on the Exam Termination screen.
/// White rounded card containing:
///  • Large animated red warning triangle
///  • Termination message
///  • Contact administration instruction
///  • Warning count summary
class TerminationCard extends StatefulWidget {
  final int warningCount;

  const TerminationCard({super.key, required this.warningCount});

  @override
  State<TerminationCard> createState() => _TerminationCardState();
}

class _TerminationCardState extends State<TerminationCard> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    // Subtle pulsing animation on the warning icon to convey urgency
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);

    _pulse = Tween<double>(
      begin: 0.92,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 26),
      padding: const EdgeInsets.fromLTRB(26, 36, 26, 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.28), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Pulsing warning triangle ─────────────────────────────────
          ScaleTransition(
            scale: _pulse,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withValues(alpha: 0.06),
              ),
              child: const Center(
                child: CustomPaint(
                  size: Size(62, 56),
                  painter: WarningTrianglePainter(color: Color(0xFFE53935), strokeWidth: 3.5),
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ── Termination message ──────────────────────────────────────
          Text(
            WarningConstants.terminationMessage,
            textAlign: TextAlign.left,
            style: AppTextStyles.bodyText.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.darkText,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 20),

          // ── Divider ──────────────────────────────────────────────────
          Divider(color: AppColors.primary.withValues(alpha: 0.15), thickness: 1),

          const SizedBox(height: 18),

          // ── Warning count summary ────────────────────────────────────
          _WarningCountRow(warningCount: widget.warningCount),

          const SizedBox(height: 18),

          // ── Contact administration instruction ───────────────────────
          _ContactAdminBox(),
        ],
      ),
    );
  }
}

// ── Warning count summary row ─────────────────────────────────────────────

class _WarningCountRow extends StatelessWidget {
  final int warningCount;

  const _WarningCountRow({required this.warningCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.withValues(alpha: 0.18), width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Total Violations Recorded: $warningCount / ${WarningConstants.maxWarnings}',
              style: AppTextStyles.bodyText.copyWith(
                fontSize: 13,
                color: Colors.redAccent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Contact administration instruction box ────────────────────────────────

class _ContactAdminBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.18), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Please contact your exam administrator or faculty office '
              'to report this incident and discuss next steps.',
              style: AppTextStyles.bodyText.copyWith(
                fontSize: 13,
                color: AppColors.darkText,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
