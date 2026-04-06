import 'package:flutter/material.dart';
import 'app_constants.dart';

/// Utility class for responsive design helpers
class ResponsiveUtils {
  /// Returns true if the screen is mobile-sized (< 600px)
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < AppConstants.mobileBreakpoint;

  /// Returns true if the screen is tablet-sized (600-900px)
  static bool isTablet(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w >= AppConstants.mobileBreakpoint &&
        w < AppConstants.tabletBreakpoint;
  }

  /// Returns true if the screen is desktop-sized (>= 900px)
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= AppConstants.tabletBreakpoint;

  /// Returns true if the screen is extra wide (>= 1200px)
  static bool isExtraWide(BuildContext context) =>
      MediaQuery.of(context).size.width >= AppConstants.desktopBreakpoint;

  /// Returns grid column count based on screen width
  static int gridColumns(BuildContext context) {
    if (isExtraWide(context)) return 4;
    if (isDesktop(context)) return 3;
    if (isTablet(context)) return 3;
    return 2;
  }

  /// Returns grid aspect ratio based on screen width
  static double gridAspectRatio(BuildContext context) {
    if (isDesktop(context)) return 1.1;
    if (isTablet(context)) return 1.0;
    return 0.95;
  }

  /// Returns horizontal padding scaled to screen width
  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (w >= AppConstants.desktopBreakpoint) return w * 0.08;
    if (w >= AppConstants.tabletBreakpoint) return w * 0.05;
    if (w >= AppConstants.mobileBreakpoint) return 20.0;
    return AppConstants.defaultPadding;
  }
}

/// A wrapper widget that constrains its child to a maximum width,
/// centering it on wide screens. Useful for forms, detail pages, etc.
class ResponsiveConstraint extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveConstraint({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child:
            padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}

/// A scaffold wrapper that adds responsive max-width constraint to body content
/// and provides consistent structure across screens
class ResponsiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final double maxWidth;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.maxWidth = AppConstants.maxContentWidth,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      backgroundColor: backgroundColor,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: body,
        ),
      ),
    );
  }
}
