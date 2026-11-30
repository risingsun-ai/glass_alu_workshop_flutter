import 'package:flutter/material.dart';

/// Industrial form-factor breakpoints defined in `AGENT.md`:
/// - [phone]: `< 600 dp`
/// - [tabletNarrow]: `600 .. 899 dp`
/// - [tabletLandscape]: `900 .. 1199 dp`
/// - [desktop]: `>= 1200 dp`
enum ScreenSizeClass { phone, tabletNarrow, tabletLandscape, desktop }

abstract final class ScreenBreakpoints {
  static const double tabletNarrowMin = 600;
  static const double tabletLandscapeMin = 900;
  static const double desktopMin = 1200;

  static ScreenSizeClass ofWidth(double width) {
    if (width >= desktopMin) return ScreenSizeClass.desktop;
    if (width >= tabletLandscapeMin) return ScreenSizeClass.tabletLandscape;
    if (width >= tabletNarrowMin) return ScreenSizeClass.tabletNarrow;
    return ScreenSizeClass.phone;
  }
}

extension ResponsiveContextX on BuildContext {
  ScreenSizeClass get screenClass =>
      ScreenBreakpoints.ofWidth(MediaQuery.sizeOf(this).width);

  bool get isPhone => screenClass == ScreenSizeClass.phone;
  bool get isTabletNarrow => screenClass == ScreenSizeClass.tabletNarrow;
  bool get isTabletLandscape => screenClass == ScreenSizeClass.tabletLandscape;
  bool get isDesktop => screenClass == ScreenSizeClass.desktop;

  /// True when the docked side inspector should collapse into a drawer/sheet.
  bool get isCompactCockpit =>
      screenClass == ScreenSizeClass.phone ||
      screenClass == ScreenSizeClass.tabletNarrow;
}

/// Reusable adaptive layout builder for Phone, Tablet Narrow, Tablet Landscape,
/// and Desktop/Web form factors.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, ScreenSizeClass sizeClass) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ScreenBreakpoints.ofWidth(constraints.maxWidth);
        return builder(context, sizeClass);
      },
    );
  }
}
