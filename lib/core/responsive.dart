import 'package:flutter/material.dart';

class Breakpoints {
  Breakpoints._();
  static const double sm = 480;
  static const double md = 800;
  static const double lg = 1100;
}

bool isMobile(BuildContext context) =>
    MediaQuery.sizeOf(context).width < Breakpoints.sm;

bool isTablet(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w >= Breakpoints.sm && w < Breakpoints.md;
}

bool isDesktop(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= Breakpoints.md;

EdgeInsets responsivePadding(BuildContext context, {double mobile = 16, double desktop = 24}) {
  return EdgeInsets.all(isMobile(context) ? mobile : desktop);
}

class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 960,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

int responsiveColumns(double width, {int small = 1, int medium = 2, int large = 3, int xlarge = 4}) {
  if (width >= Breakpoints.lg) return xlarge;
  if (width >= Breakpoints.md) return large;
  if (width >= Breakpoints.sm) return medium;
  return small;
}
