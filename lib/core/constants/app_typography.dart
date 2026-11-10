import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography system for Nusa Food.
///
/// Harmonious pairing of:
/// - Playfair Display: Classical editorial serif for culinary titles, headers, and hero headlines.
/// - Plus Jakarta Sans: Highly legible modern geometric sans-serif for UI, body, buttons, and captions.
class AppTypography {
  AppTypography._();

  // --- Font Family Getters ---
  static String get headlineFontFamily =>
      GoogleFonts.playfairDisplay().fontFamily ?? 'Playfair Display';

  static String get bodyFontFamily =>
      GoogleFonts.plusJakartaSans().fontFamily ?? 'Plus Jakarta Sans';

  // --- Base Display Styles (Playfair Display) ---
  static TextStyle displayLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 32.0,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle displayMedium({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 28.0,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle displaySmall({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 24.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  // --- Headline Styles ---
  static TextStyle headlineLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 22.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  static TextStyle headlineMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: color,
      );

  static TextStyle headlineSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  // --- Title Styles ---
  static TextStyle titleLarge({Color? color}) => GoogleFonts.playfairDisplay(
        fontSize: 20.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color,
      );

  static TextStyle titleMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  static TextStyle titleSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: color,
      );

  // --- Body Styles (Plus Jakarta Sans) ---
  static TextStyle bodyLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16.0,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color,
      );

  // --- Label Styles (Buttons, Chips, Badges) ---
  static TextStyle labelLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.3,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12.0,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.5,
        color: color,
      );

  // --- Shorthand Getters for Clean Presentation Access ---
  static TextStyle get heading1 => displayLarge(color: AppColors.textDarkPrimary);
  static TextStyle get heading2 => displayMedium(color: AppColors.textDarkPrimary);
  static TextStyle get heading3 => titleLarge(color: AppColors.textDarkPrimary);
  static TextStyle get button => labelLarge(color: Colors.white);
  static TextStyle get caption => bodySmall(color: AppColors.textDarkSecondary);

  // --- Material 3 TextTheme Generators ---
  static TextTheme createTextTheme({
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    return TextTheme(
      displayLarge: displayLarge(color: primaryTextColor),
      displayMedium: displayMedium(color: primaryTextColor),
      displaySmall: displaySmall(color: primaryTextColor),
      headlineLarge: headlineLarge(color: primaryTextColor),
      headlineMedium: headlineMedium(color: primaryTextColor),
      headlineSmall: headlineSmall(color: primaryTextColor),
      titleLarge: titleLarge(color: primaryTextColor),
      titleMedium: titleMedium(color: primaryTextColor),
      titleSmall: titleSmall(color: secondaryTextColor),
      bodyLarge: bodyLarge(color: primaryTextColor),
      bodyMedium: bodyMedium(color: secondaryTextColor),
      bodySmall: bodySmall(color: secondaryTextColor),
      labelLarge: labelLarge(color: primaryTextColor),
      labelMedium: labelMedium(color: secondaryTextColor),
      labelSmall: labelSmall(color: secondaryTextColor),
    );
  }

  static TextTheme get darkTextTheme => createTextTheme(
        primaryTextColor: AppColors.textDarkPrimary,
        secondaryTextColor: AppColors.textDarkSecondary,
      );

  static TextTheme get lightTextTheme => createTextTheme(
        primaryTextColor: AppColors.textLightPrimary,
        secondaryTextColor: AppColors.textLightSecondary,
      );
}
