import 'package:flutter/material.dart';

class DeviceImageAvatar extends StatelessWidget {
  final String imagePath;
  final IconData fallbackIcon;
  final double size;
  final double borderRadius;

  const DeviceImageAvatar({
    super.key,
    required this.imagePath,
    required this.fallbackIcon,
    this.size = 52,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(
              fallbackIcon,
              color: Colors.black54,
              size: size * 0.48,
            ),
          );
        },
      ),
    );
  }
}