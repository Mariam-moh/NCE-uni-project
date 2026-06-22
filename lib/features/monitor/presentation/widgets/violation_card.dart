import 'package:flutter/material.dart';
import '../../../../core/models/violation_entry.dart';
import '../../../../core/theme/theme.dart';

/// A single violation entry card in the monitor's real-time feed.
///
/// Displays:
///   • Warning icon (colour scales with warning count)
///   • Student name + ID
///   • Warning count badge
///   • Relative timestamp
///   • "NEW" badge when the event is less than 60 seconds old
class ViolationCard extends StatelessWidget {
  final ViolationEntry entry;

  const ViolationCard({super.key, required this.entry});

  Color get _warningColor {
    if (entry.warningCount >= 4) return const Color(0xFFB71C1C);
    if (entry.warningCount == 3) return const Color(0xFFD32F2F);
    if (entry.warningCount == 2) return const Color(0xFFE53935);
    return const Color(0xFFEF5350);
  }

  bool get _isNew => DateTime.now().difference(entry.detectedAt).inSeconds < 60;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isNew
              ? _warningColor.withValues(alpha: 0.45)
              : AppColors.primaryDark.withValues(alpha: 0.18),
          width: _isNew ? 1.8 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (_isNew ? _warningColor : AppColors.primary).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Warning icon ──────────────────────────────────────────
              _WarningIcon(color: _warningColor),

              const SizedBox(width: 14),

              // ── Name + ID + count ─────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Student name row with optional NEW badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.studentName,
                            style: AppTextStyles.bodyText.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_isNew) ...[const SizedBox(width: 6), _NewBadge()],
                      ],
                    ),

                    const SizedBox(height: 2),

                    // Student ID
                    if (entry.studentId.isNotEmpty)
                      Text(
                        'ID: ${entry.studentId}',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          color: AppColors.subtitleText,
                        ),
                      ),

                    const SizedBox(height: 4),

                    // Warning count
                    Row(
                      children: [
                        Text(
                          'Warnings: ',
                          style: AppTextStyles.bodyText.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.subtitleText,
                          ),
                        ),
                        // Warning count pills
                        Row(
                          children: List.generate(
                            entry.warningCount.clamp(0, 5),
                            (i) => Padding(
                              padding: const EdgeInsets.only(right: 3),
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _warningColor.withValues(
                                    alpha: i < entry.warningCount ? 0.85 : 0.15,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: i < entry.warningCount ? Colors.white : _warningColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Violation type chip
                    if (entry.violationTypeLabel != null) ...[
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _warningColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: _warningColor.withValues(alpha: 0.35),
                              width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.visibility_off_outlined,
                                size: 10, color: _warningColor),
                            const SizedBox(width: 4),
                            Text(
                              entry.violationTypeLabel!,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _warningColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ── Timestamp ──────────────────────────────────────────────────
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 11,
                  color: AppColors.subtitleText.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 3),
                Text(
                  entry.relativeTime,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.subtitleText.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Warning icon ──────────────────────────────────────────────────────────

class _WarningIcon extends StatelessWidget {
  final Color color;
  const _WarningIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(28, 25),
          painter: _TrianglePainter(color: color),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    const sw = 2.2;
    final path = Path()
      ..moveTo(size.width / 2, sw)
      ..lineTo(size.width - sw, size.height - sw)
      ..lineTo(sw, size.height - sw)
      ..close();
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
    final line = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    canvas.drawLine(Offset(cx, size.height * 0.28), Offset(cx, size.height * 0.58), line);
    canvas.drawCircle(Offset(cx, size.height * 0.73), 1.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── NEW badge ─────────────────────────────────────────────────────────────

class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'NEW',
        style: AppTextStyles.caption.copyWith(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
