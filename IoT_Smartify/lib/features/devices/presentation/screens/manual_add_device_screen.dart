import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/device_model.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/routes/route_names.dart';

class ManualAddDeviceScreen extends StatefulWidget {
  const ManualAddDeviceScreen({super.key});

  @override
  State<ManualAddDeviceScreen> createState() => _ManualAddDeviceScreenState();
}

class _ManualAddDeviceScreenState extends State<ManualAddDeviceScreen> {
  String _selectedCategory = 'Popular';

  final List<String> _categories = [
    'Popular',
    'Lighting',
    'Camera',
    'Electrical',
    'Climate',
  ];

  Future<void> _openConnect(DeviceModel device) async {
    final result = await Navigator.pushNamed(
      context,
      RouteNames.deviceConnect,
      arguments: device,
    );

    if (!mounted) return;

    if (result != null) {
      Navigator.pop(context, result);
    }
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
        height: 72,
        width: 72,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _iconForDevice(device),
            size: 56,
            color: AppColors.primary,
          );
        },
      );
    }

    return Icon(
      _iconForDevice(device),
      size: 56,
      color: AppColors.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final allDevices = [
      DeviceModel.demoCamera().copyWith(name: 'Smart V1 CCTV'),
      const DeviceModel(
        id: 'cam_002',
        name: 'Smart Webcam',
        category: 'camera',
        room: 'Living Room',
        imagePath: 'assets/images/devices/webcam.jpg',
        connectionType: 'Wi-Fi',
        isOn: true,
        controlType: 'webcam',
      ),
      const DeviceModel(
        id: 'cam_003',
        name: 'Smart V2 CCTV',
        category: 'camera',
        room: 'Outdoor',
        imagePath: 'assets/images/devices/cctv_v2.jpg',
        connectionType: 'Wi-Fi',
        isOn: true,
        controlType: 'cctv',
      ),
      DeviceModel.demoBulb(),
      DeviceModel.demoSpeaker(),
      const DeviceModel(
        id: 'router_001',
        name: 'Router',
        category: 'electrical',
        room: 'Living Room',
        imagePath: 'assets/images/devices/router.jpg',
        connectionType: 'Wi-Fi',
        isOn: true,
        controlType: 'router',
      ),
      const DeviceModel(
        id: 'ac_001',
        name: 'Air Conditioner',
        category: 'climate',
        room: 'Living Room',
        imagePath: 'assets/images/devices/ac.jpg',
        connectionType: 'Wi-Fi',
        isOn: true,
        controlType: 'airConditioner',
      ),
      const DeviceModel(
        id: 'cam_004',
        name: 'Smart V3 CCTV',
        category: 'camera',
        room: 'Garage',
        imagePath: 'assets/images/devices/cctv_v1.jpg',
        connectionType: 'Wi-Fi',
        isOn: true,
        controlType: 'cctv',
      ),
    ];

    List<DeviceModel> displayDevices = allDevices;

    if (_selectedCategory == 'Lighting') {
      displayDevices =
          allDevices.where((d) => d.controlType == 'lamp').toList();
    } else if (_selectedCategory == 'Camera') {
      displayDevices =
          allDevices
              .where((d) => d.controlType == 'cctv' || d.controlType == 'webcam')
              .toList();
    } else if (_selectedCategory == 'Electrical') {
      displayDevices =
          allDevices
              .where(
                (d) =>
            d.controlType == 'router' || d.controlType == 'speaker',
          )
              .toList();
    } else if (_selectedCategory == 'Climate') {
      displayDevices =
          allDevices.where((d) => d.controlType == 'airConditioner').toList();
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                        isSelected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border:
                        isSelected
                            ? null
                            : Border.all(color: AppColors.divider),
                      ),
                      child: Text(
                        cat,
                        style: TextStyle(
                          color:
                          isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayDevices.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemBuilder: (context, index) {
                  final device = displayDevices[index];

                  return GestureDetector(
                    onTap: () => _openConnect(device),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            spreadRadius: 0,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildDeviceVisual(device),
                          const SizedBox(height: 16),
                          Text(
                            device.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}