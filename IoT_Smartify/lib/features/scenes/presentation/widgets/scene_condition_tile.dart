import 'package:flutter/material.dart';

import 'device_image_avatar.dart';

class SceneConditionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onDelete;
  final String? imagePath;

  const SceneConditionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onDelete,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: imagePath != null && imagePath!.trim().isNotEmpty
          ? DeviceImageAvatar(
        imagePath: imagePath!,
        fallbackIcon: icon,
        size: 48,
        borderRadius: 12,
      )
          : CircleAvatar(
        radius: 22,
        backgroundColor: Colors.black.withValues(alpha: 0.05),
        child: Icon(icon, color: Colors.black87),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.black54,
        ),
      ),
      trailing: onDelete == null
          ? null
          : IconButton(
        onPressed: onDelete,
        icon: const Icon(
          Icons.close_rounded,
          color: Color(0xFFFF5A5F),
        ),
      ),
    );
  }
}