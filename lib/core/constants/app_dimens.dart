import 'package:flutter/material.dart';

/// Spacing, dimensions, border radii, elevations, and layout tokens for Nusa Food.
class AppDimens {
  AppDimens._();

  // --- Base Spacing Units ---
  static const double padding2xs = 2.0;
  static const double paddingXs = 4.0;
  static const double paddingSm = 8.0;
  static const double paddingMd = 16.0;
  static const double paddingLg = 24.0;
  static const double paddingXl = 32.0;
  static const double padding2xl = 48.0;

  // --- Pre-constructed EdgeInsets ---
  static const EdgeInsets edgeInsetsZero = EdgeInsets.zero;
  static const EdgeInsets edgeInsetsXs = EdgeInsets.all(paddingXs);
  static const EdgeInsets edgeInsetsSm = EdgeInsets.all(paddingSm);
  static const EdgeInsets edgeInsetsMd = EdgeInsets.all(paddingMd);
  static const EdgeInsets edgeInsetsLg = EdgeInsets.all(paddingLg);
  static const EdgeInsets edgeInsetsXl = EdgeInsets.all(paddingXl);

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: paddingMd,
    vertical: paddingSm,
  );

  static const EdgeInsets screenPaddingHorizontal = EdgeInsets.symmetric(
    horizontal: paddingMd,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(paddingMd);
  static const EdgeInsets cardPaddingSmall = EdgeInsets.all(paddingSm);

  static const EdgeInsets chipPadding = EdgeInsets.symmetric(
    horizontal: 14.0,
    vertical: 8.0,
  );

  static const EdgeInsets buttonPaddingSm = EdgeInsets.symmetric(
    horizontal: 14.0,
    vertical: 8.0,
  );

  static const EdgeInsets buttonPaddingMd = EdgeInsets.symmetric(
    horizontal: 20.0,
    vertical: 12.0,
  );

  static const EdgeInsets buttonPaddingLg = EdgeInsets.symmetric(
    horizontal: 24.0,
    vertical: 16.0,
  );

  // --- Border Radii ---
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusCard = radiusLg;
  static const double radiusXl = 24.0;
  static const double radius2xl = 28.0;
  static const double radiusPill = 999.0;

  // --- Pre-constructed BorderRadius ---
  static const BorderRadius borderRadiusXs = BorderRadius.all(Radius.circular(radiusXs));
  static const BorderRadius borderRadiusSm = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius borderRadiusMd = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius borderRadiusLg = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius borderRadiusXl = BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius borderRadius2xl = BorderRadius.all(Radius.circular(radius2xl));
  static const BorderRadius borderRadiusPill = BorderRadius.all(Radius.circular(radiusPill));

  // --- Component Specific Heights & Sizes ---
  static const double buttonHeightSm = 36.0;
  static const double buttonHeightMd = 48.0;
  static const double buttonHeightLg = 54.0;

  static const double inputHeight = 52.0;
  static const double navBarHeight = 72.0;
  static const double carouselHeight = 190.0;
  static const double foodCardAspectRatio = 4 / 3;
  static const double detailHeaderHeight = 340.0;
  static const double heartButtonSize = 48.0;
  static const double avatarSize = 44.0;
  static const double avatarSizeLarge = 80.0;

  // --- Icon Sizes ---
  static const double iconXs = 14.0;
  static const double iconSm = 18.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  // --- Micro-interaction Tokens ---
  static const double buttonPressedScale = 0.96;
  static const Duration buttonScaleDuration = Duration(milliseconds: 120);
  static const Curve buttonScaleCurve = Curves.easeInOut;

  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration heartBeatDuration = Duration(milliseconds: 350);

  // --- Shadows ---
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x1F000000), // 12% black
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> floatingNavShadow = [
    BoxShadow(
      color: Color(0x4D000000), // 30% black
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> buttonPrimaryShadow = [
    BoxShadow(
      color: Color(0x40E07A5F), // 25% Terracotta glow
      blurRadius: 14,
      offset: Offset(0, 5),
    ),
  ];

  static const List<BoxShadow> modalShadow = [
    BoxShadow(
      color: Color(0x66000000), // 40% black
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}
