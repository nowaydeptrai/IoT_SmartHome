import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/demo_session.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/routes/route_names.dart';

class DevicePairingProgressScreen extends StatefulWidget {
  const DevicePairingProgressScreen({super.key});

  @override
  State<DevicePairingProgressScreen> createState() =>
      _DevicePairingProgressScreenState();
}

class _DevicePairingProgressScreenState
    extends State<DevicePairingProgressScreen> {
  double _progress = 0.0;
  bool _started = false;
  DeviceModel? _device;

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

  IconData _deviceIcon(String controlType) {
    switch (controlType) {
      case 'lamp':
        return Icons.lightbulb_outline;
      case 'speaker':
        return Icons.speaker;
      case 'airConditioner':
        return Icons.ac_unit_rounded;
      case 'cctv':
        return Icons.videocam_outlined;
      default:
        return Icons.devices_other_outlined;
    }
  }

  Widget _buildDeviceVisual(DeviceModel device) {
    if (device.imagePath.isNotEmpty) {
      return Image.asset(
        device.imagePath,
        height: 150,
        width: 150,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _deviceIcon(device.controlType),
            size: 120,
            color: Colors.black26,
          );
        },
      );
    }

    return Icon(
      _deviceIcon(device.controlType),
      size: 120,
      color: Colors.black26,
    );
  }

  Future<void> _simulatePairing(DeviceModel device) async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _progress = 0.4);

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _progress = 0.75);

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _progress = 1.0);

    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    DemoSession.currentDevice = device;

    final result = await Navigator.pushNamed(
      context,
      RouteNames.deviceConnected,
      arguments: device,
    );

    if (!mounted) return;
    if (result != null) {
      Navigator.pop(context, result);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;

    final device = _resolveDevice(context);
    _device = device;
    _started = true;
    _simulatePairing(device);
  }

  @override
  Widget build(BuildContext context) {
    final device = _device ?? _resolveDevice(context);
    final percent = (_progress * 100).clamp(0, 100).toInt();

    return AppScaffold(
      title: device.controlType == 'speaker' ? 'Device Detected' : 'Add Device',
      leading: const SizedBox.shrink(),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text(
              'Connect to device',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.wifi, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Icon(Icons.bluetooth, color: AppColors.primary, size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Turn on your Wi-Fi & Bluetooth to connect',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  device.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: SizedBox(
                  width: 300,
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 280,
                        height: 280,
                        child: CircularProgressIndicator(
                          value: 1,
                          strokeWidth: 8,
                          color: Colors.grey.shade200,
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        height: 280,
                        child: CircularProgressIndicator(
                          value: _progress,
                          strokeWidth: 8,
                          color: AppColors.primary,
                        ),
                      ),
                      _buildDeviceVisual(device),
                    ],
                  ),
                ),
              ),
            ),
            const Text(
              'Connecting...',
              style: TextStyle(
                fontSize: 18, 
                color: Colors.black45,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$percent%',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4C66EE), // More vibrant blue
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 22),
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