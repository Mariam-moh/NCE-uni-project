import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/camera_service.dart';
import '../../../../core/theme/theme.dart';

/// Live camera preview shown in the bottom-right corner of the exam screen.
///
/// Attempts to use the real front camera via [CameraService].
/// Falls back to a placeholder UI if the camera is not available or
/// permission was denied.
class CameraPreviewBox extends StatefulWidget {
  const CameraPreviewBox({super.key});

  @override
  State<CameraPreviewBox> createState() => _CameraPreviewBoxState();
}

class _CameraPreviewBoxState extends State<CameraPreviewBox> {
  final _service = CameraService.instance;
  bool _loading = true;
  static const double _boxWidth = 178;
  static const double _boxHeight = 142;

  @override
  void initState() {
    super.initState();
    // Camera is opened once on the instructions screen before navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _boxWidth,
      height: _boxHeight,
      decoration: BoxDecoration(
        color: const Color(0xFFD9E8EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.primaryDark.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: _loading
                  ? _buildPlaceholder()
                  : _service.isInitialized && _service.controller != null
                      ? _buildLiveFeed()
                      : _buildPlaceholder(),
            ),
          ),
          Positioned(top: 7, right: 7, child: _PulsingDot()),
          if (!_loading && _service.isInitialized)
            Center(
              child: CustomPaint(
                  size: const Size(60, 72), painter: _FaceOvalPainter()),
            ),
        ],
      ),
    );
  }

  Widget _buildLiveFeed() {
    final controller = _service.controller;
    if (controller == null || !controller.value.isInitialized) {
      return _buildPlaceholder();
    }

    return ValueListenableBuilder<CameraValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (!value.isInitialized) return _buildPlaceholder();

        final previewSize = value.previewSize;
        if (previewSize == null) {
          return SizedBox(
            width: _boxWidth,
            height: _boxHeight,
            child: CameraPreview(controller),
          );
        }

        return SizedBox(
          width: _boxWidth,
          height: _boxHeight,
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(controller),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    final (IconData icon, String label) = switch (_service.state) {
      CameraInitState.permissionDenied =>
        (Icons.no_photography, 'No permission'),
      CameraInitState.noCamera => (Icons.videocam_off, 'No camera'),
      CameraInitState.failed => (Icons.error_outline, 'Camera error'),
      _ => (Icons.face_outlined, 'Starting...'),
    };

    return SizedBox(
      width: _boxWidth,
      height: _boxHeight,
      child: Container(
        color: const Color(0xFFCBDDE3),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 28,
                  color: AppColors.primaryDark.withValues(alpha: 0.55)),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.bodyText.copyWith(
                  fontSize: 9.5,
                  color: AppColors.primaryDark.withValues(alpha: 0.75),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 8,
        height: 8,
        decoration:
            const BoxDecoration(shape: BoxShape.circle, color: Colors.red),
      ),
    );
  }
}

class _FaceOvalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryDark.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawOval(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
