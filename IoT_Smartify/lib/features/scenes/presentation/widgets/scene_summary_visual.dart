import 'package:flutter/material.dart';

class SceneSummaryVisual {
  final IconData? icon;
  final String? imagePath;
  final bool isArrow;

  const SceneSummaryVisual.icon(this.icon)
      : imagePath = null,
        isArrow = false;

  const SceneSummaryVisual.image(this.imagePath)
      : icon = null,
        isArrow = false;

  const SceneSummaryVisual.arrow()
      : icon = Icons.arrow_forward_rounded,
        imagePath = null,
        isArrow = true;
}