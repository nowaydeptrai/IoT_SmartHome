import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/demo_session.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/routes/route_names.dart';

class DeviceConnectScreen extends StatelessWidget {
  const DeviceConnectScreen({super.key});

  DeviceModel _resolveDevice(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is DeviceModel) {
      DemoSession.currentDevice = args;
      return args;
    }

    if (DemoSession.currentDevice != null) {
      return DemoSession.currentDevice!;
    }

    final fallback = DeviceModel.demoBulb();
    DemoSession.currentDevice = fallback;
    return fallback;
  }

  IconData _iconForDevice(DeviceModel device) {
    switch (device.controlType) {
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

  Widget _buildDeviceVisual(DeviceModel device) {
    if (device.imagePath.isNotEmpty) {
      return Image.asset(
        device.imagePath,
        height: 180,
        width: 180,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _iconForDevice(device),
            size: 120,
            color: AppColors.primary,
          );
        },
      );
    }

    return Icon(
      _iconForDevice(device),
      size: 120,
      color: AppColors.primary,
    );
  }

  String _instructionText(DeviceModel device) {
    if (device.controlType == 'lamp') {
      return 'Turn on the light and confirm whether the light blinks rapidly.';
    }
    return 'Turn on your Wi-Fi & Bluetooth to connect.';
  }

  @override
  Widget build(BuildContext context) {
    final device = _resolveDevice(context);

    return AppScaffold(
      title: device.controlType == 'speaker' ? 'Device Detected' : 'Add Device',
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Text(
              'Connect to device',
              style: AppTextStyles.heading2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.wifi, color: AppColors.primary, size: 16),
                  SizedBox(width: 8),
                  Icon(Icons.bluetooth, color: AppColors.primary, size: 16),
                  SizedBox(width: 10),
                  Text(
                    'Turn on your Wi-Fi & Bluetooth to connect',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (device.controlType == 'lamp') ...[
              Text(
                _instructionText(device),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  device.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: Container(
                  height: 220,
                  width: 220,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: _buildDeviceVisual(device),
                  ),
                ),
              ),
            ),
            AppPrimaryButton(
              text: 'Connect',
              onPressed: () async {
                DemoSession.currentDevice = device;

                final result = await Navigator.pushNamed(
                  context,
                  RouteNames.devicePairingProgress,
                  arguments: device,
                );

                if (!context.mounted) return;

                if (result is Map) {
                  final selectedDevice =
                      result['device'] as DeviceModel? ?? device;
                  final openControl = result['openControl'] == true;

                  DemoSession.currentDevice = selectedDevice;

                  if (!openControl) {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      RouteNames.mainShell,
                          (route) => false,
                    );
                    return;
                  }

                  switch (selectedDevice.controlType) {
                    case 'speaker':
                      Navigator.pushReplacementNamed(
                        context,
                        RouteNames.deviceControlSpeaker,
                        arguments: selectedDevice,
                      );
                      break;

                    case 'lamp':
                      Navigator.pushReplacementNamed(
                        context,
                        RouteNames.deviceControlLamp,
                        arguments: selectedDevice,
                      );
                      break;

                    case 'cctv':
                      Navigator.pushReplacementNamed(
                        context,
                        RouteNames.deviceControlCctv,
                        arguments: selectedDevice,
                      );
                      break;

                    case 'airConditioner':
                      Navigator.pushReplacementNamed(
                        context,
                        RouteNames.deviceControlAc,
                        arguments: selectedDevice,
                      );
                      break;

                    default:
                      Navigator.pushReplacementNamed(
                        context,
                        RouteNames.deviceControlLamp,
                        arguments: selectedDevice,
                      );
                  }
                }
              },
            ),
            const SizedBox(height: 18),
            Text(
              "Can't connect with your devices?",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('Learn more'),
            ),
          ],
        ),
      ),
    );
  }
}