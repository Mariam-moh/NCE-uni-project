// lib/core/models/course_model.dart
//
// CourseModel is the UI representation of a course card on the Dean dashboard.
// It is mapped from the API Course model in DeanDashboardScreen.
// MockDeanData has been removed — all data comes from GET /courses.

import 'package:flutter/material.dart';

/// UI model for a single course card on the Dean's Course Selection screen.
class CourseModel {
  final String   id;
  final String   name;
  final String   instructorName;
  final IconData icon;
  final Color    iconColor;
  final Color    iconBgColor;

  const CourseModel({
    required this.id,
    required this.name,
    required this.instructorName,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
  });
}
