import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../const/app_colors.dart';
import 'app_spacing.dart';

/// Light and Dark Material 3 themes for Notice 101.
///
/// Uses `Plus Jakarta Sans` for crisp Latin typography with `Hind Siliguri`
/// as the Bangla fallback, plus `AppSpacing` for consistent layout tokens.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = isDark
        ? const ColorScheme.dark(
            primary: AppColors.primaryDark,
            onPrimary: AppColors.darkInk,
            primaryContainer: AppColors.softSurfaceDark,
            onPrimaryContainer: AppColors.primaryDark,
            secondary: AppColors.primary,
            onSecondary: Colors.white,
            surface: AppColors.darkCardUnread,
            onSurface: AppColors.lightInk,
            surfaceContainerHighest: AppColors.darkCardRead,
            onSurfaceVariant: AppColors.mutedLightInk,
            outlineVariant: AppColors.darkBorder,
            error: AppColors.danger,
            onError: Colors.white,
            errorContainer: AppColors.dangerSoftDark,
            onErrorContainer: AppColors.danger,
          )
        : const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            primaryContainer: AppColors.softSurface,
            onPrimaryContainer: AppColors.primary,
            secondary: AppColors.darkInk,
            onSecondary: Colors.white,
            surface: AppColors.lightCardUnread,
            onSurface: AppColors.darkInk,
            surfaceContainerHighest: AppColors.lightCardRead,
            onSurfaceVariant: AppColors.mutedInk,
            outlineVariant: AppColors.lightBorder,
            error: AppColors.danger,
            onError: Colors.white,
            errorContainer: AppColors.dangerSoft,
            onErrorContainer: AppColors.danger,
          );

    final baseText = isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    final bodyFontFallback = [GoogleFonts.hindSiliguri().fontFamily!];

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseText).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
      fontFamilyFallback: bodyFontFallback,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkScaffold
          : AppColors.lightScaffold,
      textTheme: textTheme,
      extensions: const [AppSpacing.standard],
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? AppColors.darkScaffold
            : AppColors.lightScaffold,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.snackbarBg,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: AppColors.snackbarRetryOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
