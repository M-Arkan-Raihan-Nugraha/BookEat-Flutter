import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary — Merah BookEat ───────────────────────────────────────────────
  static const Color primary     = Color(0xFFD32F2F); // Red 700
  static const Color primaryDark = Color(0xFFB71C1C); // Red 900
  static const Color primaryLight= Color(0xFFEF5350); // Red 400

  // ── Background & Surface — Putih & abu sangat muda ───────────────────────
  static const Color background     = Color(0xFFFAFAFA); // Grey 50
  static const Color surface        = Color(0xFFFFFFFF); // White
  static const Color surfaceVariant = Color(0xFFF5F5F5); // Grey 100
  static const Color surfaceLight   = Color(0xFFEEEEEE); // Grey 200

  // ── Text ─────────────────────────────────────────────────────────────────
  static const Color onSurface         = Color(0xFF1A1A1A); // Hampir hitam
  static const Color onSurfaceMuted    = Color(0xFF757575); // Grey 600
  static const Color onSurfaceDisabled = Color(0xFFBDBDBD); // Grey 400
  static const Color onPrimary         = Color(0xFFFFFFFF); // Putih

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color success      = Color(0xFF388E3C); // Green 700
  static const Color successLight = Color(0xFFE8F5E9); // Green 50
  static const Color warning      = Color(0xFFF57C00); // Orange 700
  static const Color warningLight = Color(0xFFFFF3E0); // Orange 50
  static const Color error        = Color(0xFFC62828); // Red 900
  static const Color errorLight   = Color(0xFFFFEBEE); // Red 50

  // ── Table Map Colors ─────────────────────────────────────────────────────
  static const Color tableAvailable = Color(0xFF388E3C);
  static const Color tableBooked    = Color(0xFFD32F2F);
  static const Color tableSelected  = Color(0xFFB71C1C);
  static const Color tableDisabled  = Color(0xFFBDBDBD);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF5350), Color(0xFFD32F2F)],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFAFA)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF5350), Color(0xFFD32F2F), Color(0xFFB71C1C)],
  );

  // ── Border ───────────────────────────────────────────────────────────────
  static const Color border     = Color(0xFFE0E0E0); // Grey 300
  static const Color borderFocus= Color(0xFFD32F2F); // Primary
}
