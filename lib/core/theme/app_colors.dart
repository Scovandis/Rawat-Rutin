import 'package:material_ui/material_ui.dart';

/// Palet warna konsisten berdasarkan aturan 60-30-10 (/designer) & WCAG 2.1 AA.
abstract final class AppColors {
  // Light Mode (60% Canvas, 30% Surface/Card, 10% Navy Primary CTA)
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightPrimaryCta = Color(0xFF0F172A);
  static const Color lightOnPrimaryCta = Color(0xFFFFFFFF);

  // Dark Mode (Hindari #000000 murni; gunakan #121212 & #1E1E1E untuk kenyamanan mata)
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkSurfaceSubtle = Color(0xFF282C34);
  static const Color darkBorder = Color(0xFF333942);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkPrimaryCta = Color(0xFF38BDF8);
  static const Color darkOnPrimaryCta = Color(0xFF082F49);

  // Semantic Health Colors (Light)
  static const Color safeGreen = Color(0xFF10B981);
  static const Color safeGreenBg = Color(0xFFECFDF5);
  static const Color safeGreenText = Color(0xFF047857);

  static const Color soonAmber = Color(0xFFF59E0B);
  static const Color soonAmberBg = Color(0xFFFFFBEB);
  static const Color soonAmberText = Color(0xFFB45309);

  static const Color criticalRed = Color(0xFFEF4444);
  static const Color criticalRedBg = Color(0xFFFEF2F2);
  static const Color criticalRedText = Color(0xFFB91C1C);

  // Semantic Health Colors (Dark)
  static const Color safeGreenDarkBg = Color(0xFF064E3B);
  static const Color safeGreenDarkText = Color(0xFF6EE7B7);

  static const Color soonAmberDarkBg = Color(0xFF78350F);
  static const Color soonAmberDarkText = Color(0xFFFCD34D);

  static const Color criticalRedDarkBg = Color(0xFF7F1D1D);
  static const Color criticalRedDarkText = Color(0xFFFCA5A5);
}
