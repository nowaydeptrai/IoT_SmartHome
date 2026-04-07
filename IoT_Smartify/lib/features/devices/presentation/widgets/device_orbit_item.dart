import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../app/theme/app_colors.dart';

class DeviceOrbitItem extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback onTap;

  const DeviceOrbitItem({
    super.key,
    required this.device,
    required this.onTap,
  });

  IconData _iconForDevice(String type) {
    switch (type) {
      case 'lamp':
        return Icons.lightbulb_outline;
      case 'cctv':
        return Icons.videocam_outlined;
      case 'speaker':
        return Icons.speaker_outlined;
      case 'airConditioner':
        return Icons.ac_unit_rounded;
      case 'webcam':
        return Icons.camera_alt_outlined;
      case 'router':
        return Icons.router_outlined;
      default:
        return Icons.devices_other_rounded;
    }
  }

  Widget _buildDeviceVisual() {
    if (device.imagePath.isNotEmpty) {
      return ClipOval(
        child: Image.asset(
          device.imagePath,
          height: 40,
          width: 40,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) {
            return Icon(
              _iconForDevice(device.controlType),
              size: 24,
              color: AppColors.primary,
            );
          },
        ),
      );
    }
    return Icon(_iconForDevice(device.controlType), size: 24, color: AppColors.primary);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _buildDeviceVisual(),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 80,
            child: Text(
              device.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
