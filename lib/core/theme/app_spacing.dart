import 'dart:ui';

import 'package:flutter/material.dart';

/// ThemeExtension providing consistent spacing and corner radii across the app.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.cardRadius,
    required this.chipRadius,
    required this.iconTileRadius,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double cardRadius;
  final double chipRadius;
  final double iconTileRadius;

  static const AppSpacing standard = AppSpacing(
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    cardRadius: 16,
    chipRadius: 999,
    iconTileRadius: 12,
  );

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? cardRadius,
    double? chipRadius,
    double? iconTileRadius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      cardRadius: cardRadius ?? this.cardRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      iconTileRadius: iconTileRadius ?? this.iconTileRadius,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t) ?? xs,
      sm: lerpDouble(sm, other.sm, t) ?? sm,
      md: lerpDouble(md, other.md, t) ?? md,
      lg: lerpDouble(lg, other.lg, t) ?? lg,
      xl: lerpDouble(xl, other.xl, t) ?? xl,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t) ?? cardRadius,
      chipRadius: lerpDouble(chipRadius, other.chipRadius, t) ?? chipRadius,
      iconTileRadius:
          lerpDouble(iconTileRadius, other.iconTileRadius, t) ?? iconTileRadius,
    );
  }
}

extension AppSpacingContext on BuildContext {
  AppSpacing get spacing =>
      Theme.of(this).extension<AppSpacing>() ?? AppSpacing.standard;
}
