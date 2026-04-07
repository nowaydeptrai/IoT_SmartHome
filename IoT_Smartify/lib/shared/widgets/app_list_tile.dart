import 'package:flutter/material.dart';
import '../../app/theme/app_text_styles.dart';
import 'app_card.dart';

class AppListTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool useCard; // Wraps inside an AppCard if true

  const AppListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.useCard = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget tile = ListTile(
      onTap: onTap,
      leading: leading,
      title: Text(title, style: AppTextStyles.bodyLarge),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.bodyMedium)
          : null,
      trailing: trailing,
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );

    if (useCard) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: tile,
      );
    }

    return tile;
  }
}
