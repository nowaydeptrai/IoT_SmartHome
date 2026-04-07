import 'package:flutter/material.dart';

import 'auth_style.dart';

class AuthProgressHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String? title;
  final VoidCallback? onBack;

  const AuthProgressHeader({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (totalSteps <= 0) ? 0.0 : currentStep / totalSteps;
    final primary = AuthStyle.primary(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              splashRadius: 22,
            ),
            const Spacer(),
            Text(
              '$currentStep / $totalSteps',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AuthStyle.mutedText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AuthStyle.pillRadius),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AuthStyle.subtleBorder.withValues(alpha: 0.85),
                valueColor: AlwaysStoppedAnimation<Color>(primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

