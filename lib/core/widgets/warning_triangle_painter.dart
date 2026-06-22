import 'package:flutter/material.dart';

/// Draws a bold red outlined warning triangle with an exclamation mark.
/// Used on both the ErrorScreen and ExamTerminatedScreen.
class WarningTrianglePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const WarningTrianglePainter({
    this.color = const Color(0xFFE53935),
    this.strokeWidth = 3.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // Triangle
    final path = Path()
      ..moveTo(size.width / 2, strokeWidth)
      ..lineTo(size.width - strokeWidth, size.height - strokeWidth)
      ..lineTo(strokeWidth, size.height - strokeWidth)
      ..close();
    canvas.drawPath(path, paint);

    // Exclamation line
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    canvas.drawLine(
      Offset(cx, size.height * 0.30),
      Offset(cx, size.height * 0.60),
      linePaint,
    );

    // Dot
    canvas.drawCircle(
      Offset(cx, size.height * 0.75),
      strokeWidth * 0.85,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
