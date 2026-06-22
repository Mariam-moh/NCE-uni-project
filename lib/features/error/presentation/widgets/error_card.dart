import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

/// The white card displayed on the ErrorScreen.
/// Contains a warning icon, message text, and action button.
class ErrorCard extends StatelessWidget {
  final String message;
  final String buttonLabel;
  final VoidCallback onButtonPressed;

  const ErrorCard({
    super.key,
    required this.message,
    required this.buttonLabel,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryDark.withValues(alpha: 0.30), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Warning icon ──────────────────────────────────────────────
          _WarningIcon(),

          const SizedBox(height: 28),

          // ── Message ───────────────────────────────────────────────────
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppColors.darkText,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 28),

          // ── Try Again button ──────────────────────────────────────────
          _TryAgainButton(label: buttonLabel, onPressed: onButtonPressed),
        ],
      ),
    );
  }
}

/// Red outlined triangle warning icon matching the design.
class _WarningIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red.withValues(alpha: 0.06)),
      child: Center(
        child: CustomPaint(size: const Size(58, 52), painter: _TriangleWarningPainter()),
      ),
    );
  }
}

/// Draws a red outlined triangle with an exclamation mark inside.
class _TriangleWarningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Triangle path
    final path = Path()
      ..moveTo(size.width / 2, 4)
      ..lineTo(size.width - 4, size.height - 4)
      ..lineTo(4, size.height - 4)
      ..close();

    canvas.drawPath(path, paint);

    // Exclamation mark — body
    final dotPaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.fill;

    // Line part of "!"
    final linePaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    canvas.drawLine(Offset(cx, size.height * 0.30), Offset(cx, size.height * 0.60), linePaint);

    // Dot part of "!"
    canvas.drawCircle(Offset(cx, size.height * 0.74), 2.2, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TryAgainButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _TryAgainButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5F6A), Color(0xFF2E7D8A)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.30),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(label, style: AppTextStyles.buttonLabel.copyWith(fontSize: 16)),
      ),
    );
  }
}
