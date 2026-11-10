import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../constants/app_typography.dart';

/// AppTheme manages the dark (default OLED) and light theme definitions
/// tailored for Nusa Food.
class AppTheme {
  AppTheme._();

  // ==========================================
  // DARK THEME (Default Michelin-star OLED)
  // ==========================================
  static ThemeData get darkTheme {
    final textTheme = AppTypography.darkTextTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkCharcoal,
      primaryColor: AppColors.primaryTerracotta,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.primaryTerracotta,
        onPrimary: Colors.white,
        primaryContainer: Color(0x26E07A5F),
        onPrimaryContainer: AppColors.primaryTerracottaLight,
        secondary: AppColors.deepNavySlate,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.deepNavySlateDark,
        onSecondaryContainer: AppColors.deepNavySlateLight,
        tertiary: AppColors.forestEmerald,
        onTertiary: Colors.white,
        tertiaryContainer: Color(0x2681B29A),
        onTertiaryContainer: AppColors.forestEmeraldLight,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.cardObsidian,
        onSurface: AppColors.textDarkPrimary,
        surfaceContainerHighest: AppColors.elevatedObsidian,
        outline: AppColors.borderDark,
      ),
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkCharcoal,
        foregroundColor: AppColors.textDarkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: AppTypography.titleLarge(color: AppColors.textDarkPrimary),
        iconTheme: const IconThemeData(
          color: AppColors.textDarkPrimary,
          size: AppDimens.iconMd,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardObsidian,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusLg,
          side: BorderSide(color: AppColors.borderDark, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cardObsidian,
        selectedColor: AppColors.primaryTerracotta,
        disabledColor: AppColors.cardObsidian.withValues(alpha: 0.5),
        labelStyle: AppTypography.labelMedium(color: AppColors.textDarkSecondary),
        secondaryLabelStyle: AppTypography.labelMedium(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusPill,
          side: BorderSide(color: AppColors.borderDark, width: 1.0),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardObsidian,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTypography.bodyMedium(color: AppColors.textDarkTertiary),
        labelStyle: AppTypography.bodyMedium(color: AppColors.textDarkSecondary),
        border: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.borderDark),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.primaryTerracotta, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.elevatedObsidian,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusXl,
          side: BorderSide(color: AppColors.borderDark),
        ),
        titleTextStyle: AppTypography.headlineSmall(color: AppColors.textDarkPrimary),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textDarkSecondary),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardObsidian,
        modalBackgroundColor: AppColors.cardObsidian,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimens.radiusXl)),
        ),
        elevation: 16,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.elevatedObsidian,
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textDarkPrimary),
        actionTextColor: AppColors.primaryTerracotta,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusMd,
          side: BorderSide(color: AppColors.borderDark),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDark,
        thickness: 1,
        space: 1,
      ),
    );
  }

  // ==========================================
  // LIGHT THEME (Warm Sand Canvas)
  // ==========================================
  static ThemeData get lightTheme {
    final textTheme = AppTypography.lightTextTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.warmSand,
      primaryColor: AppColors.primaryTerracotta,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primaryTerracotta,
        onPrimary: Colors.white,
        primaryContainer: Color(0x26E07A5F),
        onPrimaryContainer: AppColors.primaryTerracottaDark,
        secondary: AppColors.deepNavySlate,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.deepNavySlateLight,
        onSecondaryContainer: AppColors.deepNavySlateDark,
        tertiary: AppColors.forestEmerald,
        onTertiary: Colors.white,
        tertiaryContainer: Color(0x2681B29A),
        onTertiaryContainer: AppColors.forestEmeraldDark,
        error: AppColors.error,
        onError: Colors.white,
        surface: AppColors.surfaceLight,
        onSurface: AppColors.textLightPrimary,
        surfaceContainerHighest: AppColors.surfaceLightSecondary,
        outline: AppColors.borderLight,
      ),
      textTheme: textTheme,
      fontFamily: AppTypography.bodyFontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmSand,
        foregroundColor: AppColors.textLightPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        titleTextStyle: AppTypography.titleLarge(color: AppColors.textLightPrimary),
        iconTheme: const IconThemeData(
          color: AppColors.textLightPrimary,
          size: AppDimens.iconMd,
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surfaceLight,
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusLg,
          side: BorderSide(color: AppColors.borderLight, width: 1.0),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceLightSecondary,
        selectedColor: AppColors.primaryTerracotta,
        disabledColor: AppColors.surfaceLight.withValues(alpha: 0.5),
        labelStyle: AppTypography.labelMedium(color: AppColors.textLightSecondary),
        secondaryLabelStyle: AppTypography.labelMedium(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusPill,
          side: BorderSide(color: AppColors.borderLight, width: 1.0),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: AppTypography.bodyMedium(color: AppColors.textLightTertiary),
        labelStyle: AppTypography.bodyMedium(color: AppColors.textLightSecondary),
        border: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.primaryTerracotta, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppDimens.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surfaceLight,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusXl,
          side: BorderSide(color: AppColors.borderLight),
        ),
        titleTextStyle: AppTypography.headlineSmall(color: AppColors.textLightPrimary),
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.textLightSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepNavySlate,
        contentTextStyle: AppTypography.bodyMedium(color: Colors.white),
        actionTextColor: AppColors.kunyitGold,
        shape: const RoundedRectangleBorder(
          borderRadius: AppDimens.borderRadiusMd,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
