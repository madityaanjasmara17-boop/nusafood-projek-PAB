import 'package:flutter/material.dart';

/// Screen classification for responsive design across mobile, tablet, laptop, and desktop.
enum DeviceScreenType {
  mobile,
  tablet,
  desktop,
}

/// Responsive utility methods and design tokens for multi-screen adaptation.
class ResponsiveUtils {
  ResponsiveUtils._();

  // --- Breakpoints ---
  static const double mobileBreakpoint = 650.0;
  static const double tabletBreakpoint = 1050.0;

  // --- Max Width Bounds ---
  static const double maxContentWidth = 1140.0;
  static const double maxDetailWidth = 980.0;
  static const double maxFormWidth = 500.0;
  static const double maxProfileWidth = 760.0;
  static const double maxNavBarWidth = 580.0;
  static const double maxBottomSheetWidth = 580.0;
  static const double maxOnboardingWidth = 620.0;

  /// Returns the current device category based on viewport width.
  static DeviceScreenType getDeviceType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < mobileBreakpoint) {
      return DeviceScreenType.mobile;
    } else if (width < tabletBreakpoint) {
      return DeviceScreenType.tablet;
    } else {
      return DeviceScreenType.desktop;
    }
  }

  /// True for smartphones and narrow viewports (< 650px).
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  /// True for tablets and medium viewports (650px - 1050px).
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  /// True for laptops, MacBooks, and desktop monitors (>= 1050px).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  /// True if the screen is wider than a standard phone (tablet, laptop, macbook, desktop).
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= mobileBreakpoint;

  /// Dynamic culinary grid crossAxisCount based on available screen width.
  static int getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return 2;
    } else if (width < 900) {
      return 3;
    } else if (width < 1250) {
      return 4;
    } else {
      return 5;
    }
  }

  /// Optimal childAspectRatio to keep culinary cards proportional and non-distorted.
  static double getGridChildAspectRatio(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return 0.72;
    } else if (width < 900) {
      return 0.74;
    } else {
      return 0.76;
    }
  }

  /// Dynamic carousel height scaling smoothly with viewport size.
  static double getCarouselHeight(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return 190.0;
    } else if (width < 1000) {
      return 230.0;
    } else {
      return 260.0;
    }
  }

  /// Dynamic carousel viewport fraction for scenic framing.
  static double getCarouselViewportFraction(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return 0.90;
    } else if (width < 1000) {
      return 0.82;
    } else {
      return 0.75;
    }
  }
}

/// Helper wrapper that centers content with a maximum width constraint on larger screens.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveUtils.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return content;
  }
}
