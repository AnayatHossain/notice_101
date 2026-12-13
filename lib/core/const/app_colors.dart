import 'package:flutter/material.dart';

/// Central color palette for Notice 101.
///
/// Follows the assessment brief's calm, scannable palette:
/// primary `#0891B2`, soft surface `#E6F6FA`, dark ink `#0F2530`,
/// and danger `#E5484D`, with balanced dark-mode equivalents.
class AppColors {
  const AppColors._();

  // ── Brand & Semantic Colors ───────────────────────────────────────────────
  static const Color primary = Color(0xFF0891B2);
  static const Color primaryDark = Color(0xFF22D3EE);
  static const Color softSurface = Color(0xFFE6F6FA);
  static const Color softSurfaceDark = Color(0xFF123440);

  static const Color darkInk = Color(0xFF0F2530);
  static const Color mutedInk = Color(0xFF5C727D);
  static const Color lightInk = Color(0xFFF1F7F9);
  static const Color mutedLightInk = Color(0xFF9FB4BF);

  static const Color danger = Color(0xFFE5484D);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color dangerSoftDark = Color(0xFF3A1A1D);

  static const Color snackbarBg = Color(0xFF111C22);
  static const Color snackbarRetryOrange = Color(0xFFFB923C);

  // ── Light Surfaces ────────────────────────────────────────────────────────
  static const Color lightScaffold = Color(0xFFF7FAFC);
  static const Color lightCardUnread = Color(0xFFFFFFFF);
  static const Color lightCardRead = Color(0xFFF3F6F8);
  static const Color lightBorder = Color(0xFFE2EBEF);
  static const Color lightSkeleton = Color(0xFFE4ECF0);

  // ── Dark Surfaces ─────────────────────────────────────────────────────────
  static const Color darkScaffold = Color(0xFF0B151B);
  static const Color darkCardUnread = Color(0xFF13222B);
  static const Color darkCardRead = Color(0xFF0E1A21);
  static const Color darkBorder = Color(0xFF1E3440);
  static const Color darkSkeleton = Color(0xFF1A2D38);

  // ── Category Accents ──────────────────────────────────────────────────────
  static const Color examsAccent = Color(0xFF0891B2);
  static const Color classesAccent = Color(0xFF0F766E);
  static const Color generalAccent = Color(0xFF64748B);
}
