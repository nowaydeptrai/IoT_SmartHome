import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class PairingProgressCard extends StatelessWidget {
  final String statusText;
  final double progress; // 0.0 to 1.0

  const PairingProgressCard({
    super.key,
    required this.statusText,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 250,
              width: 250,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            Container(
              height: 180,
              width: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.lightbulb_outline,
                size: 80,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          statusText,
          style: AppTextStyles.heading2,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          '${(progress * 100).toInt()}% completed',
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }
}
