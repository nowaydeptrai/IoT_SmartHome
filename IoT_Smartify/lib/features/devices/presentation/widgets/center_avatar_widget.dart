import 'package:flutter/material.dart';

class CenterAvatarWidget extends StatelessWidget {
  final double size;
  final String imagePath;
  final double borderWidth;

  const CenterAvatarWidget({
    super.key,
    this.size = 78.0,
    this.imagePath = 'assets/images/avatars/andrew.jpg',
    this.borderWidth = 3.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(
          color: Colors.white,
          width: borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person,
            color: Colors.grey,
            size: 40,
          ),
        ),
      ),
    );
  }
}
