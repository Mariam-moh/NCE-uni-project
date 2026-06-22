import 'package:flutter/material.dart';
import 'app_colors.dart';

/// App-wide text styles.
/// Uses fontFamily strings directly so styles are const-compatible.
/// Google Fonts (Rajdhani + Inter) are loaded via AppTheme.lightTheme
/// using GoogleFonts.rajdhaniTextTheme() — no per-widget runtime calls needed.
class AppTextStyles {
  AppTextStyles._();

  // ── Splash ──────────────────────────────────────────────────────────────

  static const TextStyle splashTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
    letterSpacing: 3.0,
    fontFamily: 'Rajdhani',
  );

  static const TextStyle splashSubtitle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
    letterSpacing: 4.5,
    fontFamily: 'Rajdhani',
  );

  // ── Headings ─────────────────────────────────────────────────────────────

  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.darkText,
    letterSpacing: 1.2,
    fontFamily: 'Rajdhani',
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
    letterSpacing: 0.8,
    fontFamily: 'Rajdhani',
  );

  // ── Body ─────────────────────────────────────────────────────────────────
  // Slightly lighter color applied here for better readability on gradient bg

  static const TextStyle bodyText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,    // bumped from w400 → w500 for visibility
    color: Color(0xFF1E3A40),       // same as AppColors.darkText (lighter than original)
    fontFamily: 'Inter',
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Color(0xFF4A8A94),       // same as AppColors.subtitleText (more visible)
    fontFamily: 'Inter',
  );

  // ── Button ───────────────────────────────────────────────────────────────

  static const TextStyle buttonLabel = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
    letterSpacing: 1.5,
    fontFamily: 'Rajdhani',
  );
}
