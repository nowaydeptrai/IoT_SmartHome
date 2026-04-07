import 'package:flutter/material.dart';

class SettingsSectionLabel extends StatelessWidget {
  final String title;

  const SettingsSectionLabel({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
          color: const Color(0xFF9CA3AF).withOpacity(0.85),
          fontWeight: FontWeight.w500,
          fontSize: 11,
          letterSpacing: 0.15,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 7),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: style),
      ),
    );
  }
}

