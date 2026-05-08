import 'package:flutter/material.dart';

/// Breakpoint constants for the GrubPlan app.
///
/// Mobile  : width < 600
/// Tablet  : 600 ≤ width < 1100
/// Desktop : width ≥ 1100
class Responsive {
  static const double _mobileBreakpoint = 600;
  static const double _desktopBreakpoint = 1100;

  static double _width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  /// Returns `true` when the viewport width is below 600px.
  static bool isMobile(BuildContext context) =>
      _width(context) < _mobileBreakpoint;

  /// Returns `true` when the viewport width is between 600px and 1099px.
  static bool isTablet(BuildContext context) {
    final w = _width(context);
    return w >= _mobileBreakpoint && w < _desktopBreakpoint;
  }

  /// Returns `true` when the viewport width is 1100px or above.
  static bool isDesktop(BuildContext context) =>
      _width(context) >= _desktopBreakpoint;

  /// Returns a value based on the current breakpoint.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet ?? mobile;
    return mobile;
  }
}
