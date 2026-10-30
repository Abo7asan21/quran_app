import 'package:flutter/material.dart';

/// Centralized Responsive Breakpoints and Layout Utilities for the app.
/// Supports phones, foldables, tablets, iPads, and desktop screens.
enum DeviceScreenType { mobile, tablet, desktop }

extension ResponsiveContext on BuildContext {
  /// Screen width from MediaQuery
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Screen height from MediaQuery
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Whether current orientation is landscape
  bool get isLandscape => MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Device classification based on width & orientation
  DeviceScreenType get deviceType {
    final width = screenWidth;
    if (width >= 1200) {
      return DeviceScreenType.desktop;
    }
    if (width >= 840 || (isLandscape && width >= 720)) {
      return DeviceScreenType.tablet;
    }
    return DeviceScreenType.mobile;
  }

  /// True if current screen is tablet or iPad class
  bool get isTablet => deviceType == DeviceScreenType.tablet || deviceType == DeviceScreenType.desktop;

  /// True if current screen is phone class
  bool get isMobile => deviceType == DeviceScreenType.mobile;

  /// True if current screen is desktop class
  bool get isDesktop => deviceType == DeviceScreenType.desktop;

  /// Returns recommended padding based on screen size
  EdgeInsets get responsiveHorizontalPadding {
    if (isDesktop) {
      return const EdgeInsets.symmetric(horizontal: 48.0);
    }
    if (isTablet) {
      return const EdgeInsets.symmetric(horizontal: 28.0);
    }
    return const EdgeInsets.symmetric(horizontal: 16.0);
  }
}

/// Helper to show adaptive modals:
/// - On Phones: Draggable Modal Bottom Sheet.
/// - On Tablets / Desktops: Centered, constrained modal dialog (`maxWidth: 600`).
Future<T?> showAdaptiveModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  Color? backgroundColor,
  ShapeBorder? shape,
  double maxWidth = 600,
  double maxHeightFactor = 0.88,
  bool useRootNavigator = false,
}) {
  if (context.isTablet) {
    return showDialog<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: ctx.screenHeight * maxHeightFactor,
            ),
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.0),
                child: builder(ctx),
              ),
            ),
          ),
        );
      },
    );
  } else {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: isScrollControlled,
      backgroundColor: backgroundColor ?? Colors.transparent,
      shape: shape,
      builder: builder,
    );
  }
}

/// A wrapper widget that constrains width on ultra-wide screens
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1200.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}

