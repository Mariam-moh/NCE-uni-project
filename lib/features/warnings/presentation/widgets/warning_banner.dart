import 'package:flutter/material.dart';
import '../../../../core/constants/warning_constants.dart';
import '../../../../core/theme/theme.dart';
import '../../../../models/models.dart';

/// Animated warning banner that slides down from the top of the screen.
/// Shown as an overlay on the exam screen when a cheating attempt is detected.
///
/// Displays: warning number, violation type, message, and a dismiss indicator.
class WarningBanner extends StatefulWidget {
  final int warningCount;
  final int maxWarnings;
  final VoidCallback onDismissed;
  final ViolationType? violationType;

  const WarningBanner({
    super.key,
    required this.warningCount,
    required this.maxWarnings,
    required this.onDismissed,
    this.violationType,
  });

  @override
  State<WarningBanner> createState() => _WarningBannerState();
}

class _WarningBannerState extends State<WarningBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));

    _slide = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));

    _fade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));

    _ctrl.forward();
    Future.delayed(WarningConstants.bannerDuration, _dismiss);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _ctrl.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFinal = widget.warningCount >= widget.maxWarnings;

    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _BannerCard(
              warningCount: widget.warningCount,
              maxWarnings: widget.maxWarnings,
              isFinal: isFinal,
              onDismiss: _dismiss,
              violationType: widget.violationType,
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final int warningCount;
  final int maxWarnings;
  final bool isFinal;
  final VoidCallback onDismiss;
  final ViolationType? violationType;

  const _BannerCard({
    required this.warningCount,
    required this.maxWarnings,
    required this.isFinal,
    required this.onDismiss,
    this.violationType,
  });

  String _violationLabel(ViolationType type) => switch (type) {
        ViolationType.noFace        => 'No face detected',
        ViolationType.multipleFaces => 'Multiple faces detected',
        ViolationType.tabSwitch     => 'Tab switch detected',
        ViolationType.headMovement  => 'Suspicious head movement',
        ViolationType.lookingLeft   => 'Looking left',
        ViolationType.lookingRight  => 'Looking right',
        ViolationType.lookingDown   => 'Looking down',
        ViolationType.cameraOff     => 'Camera turned off',
      };

  @override
  Widget build(BuildContext context) {
    final typeLabel = violationType != null
        ? _violationLabel(violationType!)
        : 'Suspicious activity detected';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isFinal ? const Color(0xFFB71C1C) : const Color(0xFFC62828),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Icon ──────────────────────────────────────────────────
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 26),
          ),

          const SizedBox(width: 12),

          // ── Text block ────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isFinal
                      ? '⚠ Exam Will Be Terminated'
                      : '⚠ Warning $warningCount / $maxWarnings',
                  style: AppTextStyles.bodyText.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isFinal
                      ? 'Maximum integrity warnings reached.'
                      : typeLabel,
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // ── Dismiss button ────────────────────────────────────────
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close_rounded,
                color: Colors.white.withValues(alpha: 0.80), size: 20),
          ),
        ],
      ),
    );
  }
}
