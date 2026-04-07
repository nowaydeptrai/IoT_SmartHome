import 'package:flutter/material.dart';

import 'auth_style.dart';

class RoomSelectTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  const RoomSelectTile({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: selected
              ? primary.withValues(alpha: 0.10)
              : AuthStyle.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? primary.withValues(alpha: 0.55) : AuthStyle.subtleBorder,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color:
                        selected ? primary : theme.iconTheme.color?.withValues(alpha: 0.85),
                  ),
                  const Spacer(),
                  if (selected)
                    Icon(Icons.check_circle, color: primary, size: 20),
                ],
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AuthStyle.darkText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

