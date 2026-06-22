// lib/features/dean/presentation/screens/dean_course_detail_screen.dart
//
// Wired: receives API Course model, auto-navigates to DeanExamTypeScreen.

import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../models/models.dart';

class DeanCourseDetailScreen extends StatelessWidget {
  const DeanCourseDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final course = ModalRoute.of(context)?.settings.arguments as Course?;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.deanExamType,
        arguments: course,
      );
    });

    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: GradientBackground(
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryDark,
            strokeWidth: 2.5,
          ),
        ),
      ),
    );
  }
}
