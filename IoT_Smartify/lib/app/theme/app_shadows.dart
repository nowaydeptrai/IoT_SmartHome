import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  // A very soft, modern floating shadow for main cards
  static final BoxShadow primaryCard = BoxShadow(
    color: Colors.black.withValues(alpha: 0.04),
    blurRadius: 16,
    offset: const Offset(0, 4),
  );

  // A slightly stronger shadow for prominent floating action buttons or elevated components
  static final BoxShadow elevated = BoxShadow(
    color: Colors.black.withValues(alpha: 0.08),
    blurRadius: 24,
    offset: const Offset(0, 8),
  );

  // An inner inset-like shadow (subtle drop) occasionally used for pressed states
  static final BoxShadow subtle = BoxShadow(
    color: Colors.black.withValues(alpha: 0.02),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );
}
