import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/demo_session.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_colors.dart';

class DeviceConnectedScreen extends StatelessWidget {
  const DeviceConnectedScreen({super.key});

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
        height: 170,
        width: 170,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _iconForDevice(device),
            size: 150,
            color: device.controlType == 'lamp'
                ? const Color(0xFFF0C84B)
                : AppColors.primary,
          );
        },
      );
    }

    return Icon(
      _iconForDevice(device),
      size: 150,
      color: device.controlType == 'lamp'
          ? const Color(0xFFF0C84B)
          : AppColors.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = _resolveDevice(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const CircleAvatar(
                radius: 42,
                backgroundColor: Color(0xFF4C66EE),
                child: Icon(Icons.check, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 32),
              const Text(
                'Connected!',
                style: TextStyle(
                  fontSize: 32, 
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'You have connected to ${device.name}.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade500, 
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const Spacer(),
              _buildDeviceVisual(device),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4FF),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextButton(
                        onPressed: () {
                          DemoSession.currentDevice = device;
                          Navigator.pop(context, {
                            'device': device,
                            'openControl': false,
                          });
                        },
                        child: const Text(
                          'Go to Homepage',
                          style: TextStyle(
                            color: Color(0xFF4C66EE),
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4C66EE),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          DemoSession.currentDevice = device;
                          Navigator.pop(context, {
                            'device': device,
                            'openControl': true,
                          });
                        },
                        child: const Text(
                          'Control Device',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}