import 'package:flutter/material.dart';

import 'auth_style.dart';

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hintText;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? prefix;
  final Widget? suffix;
  final bool enabled;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.prefix,
    this.suffix,
    this.enabled = true,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AuthStyle.primary(context);

    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: prefix,
        suffixIcon: suffix,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: AuthStyle.mutedText.withValues(alpha: 0.9),
          fontWeight: FontWeight.w500,
        ),
        labelStyle: theme.textTheme.bodyMedium?.copyWith(
          color: AuthStyle.mutedText,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: AuthStyle.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthStyle.radius),
          borderSide: BorderSide(color: AuthStyle.subtleBorder.withValues(alpha: 0.0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthStyle.radius),
          borderSide: BorderSide(color: AuthStyle.subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthStyle.radius),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.55), width: 1.2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthStyle.radius),
          borderSide: BorderSide(color: AuthStyle.subtleBorder.withValues(alpha: 0.7)),
        ),
      ),
    );
  }
}

