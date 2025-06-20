import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 650;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 650 &&
      MediaQuery.of(context).size.width < 1100;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1100;

  static T mobile<T>(BuildContext context, T mobile) =>
      isMobile(context) ? mobile : null as T;
  static T tablet<T>(BuildContext context, T tablet) =>
      isTablet(context) ? tablet : null as T;
  static T desktop<T>(BuildContext context, T desktop) =>
      isDesktop(context) ? desktop : null as T;

  static Widget builder(
    BuildContext context, {
    required Widget mobile,
    Widget? tablet,
    Widget? desktop,
  }) {
    if (isDesktop(context) && desktop != null) return desktop;
    if (isTablet(context) && tablet != null) return tablet;
    return mobile;
  }
}
