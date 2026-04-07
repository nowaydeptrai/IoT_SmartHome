import 'package:flutter/material.dart';

class AuthStyle {
  AuthStyle._();

  // Figma-like soft backgrounds
  static const Color pageBackground = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF2F4F8);
  static const Color subtleBorder = Color(0xFFE7EAF0);
  static const Color mutedText = Color(0xFF8E8E93);
  static const Color darkText = Color(0xFF1C1C1E);

  static const double radius = 18;
  static const double pillRadius = 999;

  static Color primary(BuildContext context) => Theme.of(context).colorScheme.primary;

  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: darkText,
            height: 1.12,
          ) ??
      const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: darkText,
        height: 1.12,
      );

  static TextStyle subtitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: mutedText,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ) ??
      const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: mutedText,
        height: 1.35,
      );
}

