import 'package:flutter/material.dart';

import 'auth_style.dart';

class AuthSocialButton extends StatelessWidget {
  final String label;
  final String assetPath;
  final VoidCallback? onPressed;

  const AuthSocialButton({
    super.key,
    required this.label,
    required this.assetPath,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = AuthStyle.subtleBorder;

    return SizedBox(
      width: double.infinity,
      child: SizedBox(
        height: 52,
        child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.onSurface,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthStyle.pillRadius),
          ),
          backgroundColor: AuthStyle.surface,
        ),
        child: Row(
          children: [
            Image.asset(
              assetPath,
              width: 22,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.public,
                size: 22,
                color: AuthStyle.primary(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AuthStyle.darkText,
                ),
              ),
            ),
            const SizedBox(width: 22), // balance icon width so text looks centered
          ],
        ),
      ),
      ),
    );
  }
}

