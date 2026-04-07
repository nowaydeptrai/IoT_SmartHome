import 'package:flutter/material.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

class NearbyDeviceCard extends StatelessWidget {
  final String deviceName;
  final String deviceType;
  final IconData icon;
  final VoidCallback onConnect;

  const NearbyDeviceCard({
    super.key,
    required this.deviceName,
    required this.deviceType,
    required this.icon,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deviceName, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(deviceType, style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
          TextButton(
            onPressed: onConnect,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.primaryLight.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
}
