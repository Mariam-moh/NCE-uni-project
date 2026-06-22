import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// A reusable gradient background widget used across the entire NCE application.
/// Wraps any child widget with the app's signature diagonal teal-to-white gradient.
class GradientBackground extends StatelessWidget {
  final Widget child;

  /// Optional custom gradient to override the default app gradient.
  final Gradient? customGradient;

  /// Optional padding applied inside the gradient container.
  final EdgeInsetsGeometry? padding;

  const GradientBackground({
    super.key,
    required this.child,
    this.customGradient,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: customGradient ?? AppColors.backgroundGradient,
      ),
      padding: padding,
      child: child,
    );
  }
}
