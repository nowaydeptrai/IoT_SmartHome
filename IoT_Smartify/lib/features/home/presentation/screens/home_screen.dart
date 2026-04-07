import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/routes/route_names.dart';
import '../../../devices/data/device_api_service.dart';

import '../widgets/home_header.dart';
import '../widgets/weather_card.dart';
import '../widgets/room_filter_row.dart';
import '../widgets/home_empty_devices_section.dart';
import 'home_selector_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedHome = 'My Home';
  String _selectedRoom = 'All Rooms';

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  Future<void> _fetchDevices() async {
    final devices = await DeviceApiService.getMyDevices();
    DeviceState().setDevices(devices);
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
      case 'router':
        return Icons.router_outlined;
      case 'webcam':
        return Icons.camera_alt_outlined;
      default:
        return Icons.devices_other_rounded;
    }
  }

  Future<void> _openHomeSelector() async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.08),
      builder: (context) {
        return const HomeSelectorScreen();
      },
    );

    if (!mounted) return;

    if (result is String && result.isNotEmpty && result != 'Home Management') {
      setState(() {
        _selectedHome = result;
      });
    }
  }

  void _navigateToControlScreen(BuildContext context, DeviceModel device) {
    String routeName;
    switch (device.controlType) {
      case 'lamp':
        routeName = RouteNames.deviceControlLamp;
        break;
      case 'cctv':
        routeName = RouteNames.deviceControlCctv;
        break;
      case 'speaker':
        routeName = RouteNames.deviceControlSpeaker;
        break;
      case 'airConditioner':
        routeName = RouteNames.deviceControlAc;
        break;
      default:
        routeName = RouteNames.deviceControlLamp;
    }
    Navigator.pushNamed(context, routeName, arguments: device);
  }

  Future<void> _deleteDevice(DeviceModel device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Device'),
        content: Text('Are you sure you want to delete "${device.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await DeviceApiService.deleteDevice(device.id);
      if (success) {
        DeviceState().removeDevice(device.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${device.name} deleted')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete device')),
          );
        }
      }
    }
  }

  Widget _buildDeviceVisual(BuildContext context, DeviceModel device) {
    if (device.imagePath.isNotEmpty) {
      return Image.asset(
        device.imagePath,
        height: 58,
        width: 58,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _iconForDevice(device),
            size: 38,
            color: Theme.of(context).primaryColor,
          );
        },
      );
    }

    return Icon(
      _iconForDevice(device),
      size: 38,
      color: Theme.of(context).primaryColor,
    );
  }

  Widget _buildCategoryCard(
      BuildContext context,
      String title,
      String count,
      IconData icon,
      Color bgColor,
      Color iconColor,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, RouteNames.category, arguments: title);
      },
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            GestureDetector(
              onTap: _openHomeSelector,
              child: HomeHeader(title: _selectedHome),
            ),
            const SizedBox(height: AppSpacing.xl),
            const WeatherCard(
              temperature: '20 °C',
              weatherCondition: 'Today Cloudy',
              location: 'New York City, USA',
              humidity: '78.2%',
              aqi: '92',
              windSpeed: '2.0 m/s',
            ),
            const SizedBox(height: 24),
            ValueListenableBuilder<List<DeviceModel>>(
              valueListenable: DeviceState().devicesNotifier,
              builder: (context, devices, _) {
                if (devices.isEmpty) {
                  return HomeEmptyDevicesSection();
                }

                // Recalculate room list every time state changes
                final uniqueRooms = devices.map((d) => d.room).toSet().toList()..sort();
                final rooms = ['All Rooms', ...uniqueRooms];
                final roomCounts = <String, int>{
                  'All Rooms': devices.length,
                  for (final room in uniqueRooms)
                    room: devices.where((d) => d.room == room).length,
                };

                final filteredDevices = _selectedRoom == 'All Rooms'
                    ? devices
                    : devices.where((d) => d.room == _selectedRoom).toList();

                final lightingCount = devices
                    .where((d) =>
                d.controlType == 'lamp' ||
                    d.category.toLowerCase() == 'lighting')
                    .length;

                final cameraCount = devices
                    .where((d) =>
                d.controlType == 'cctv' ||
                    d.controlType == 'webcam' ||
                    d.category.toLowerCase() == 'camera')
                    .length;

                final electricalCount = devices
                    .where((d) =>
                d.controlType == 'speaker' ||
                    d.controlType == 'router' ||
                    d.controlType == 'airConditioner')
                    .length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 132,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildCategoryCard(
                            context,
                            'Lighting',
                            '$lightingCount devices',
                            Icons.lightbulb_outline,
                            const Color(0xFFFFF4E8),
                            Colors.orange,
                          ),
                          const SizedBox(width: 12),
                          _buildCategoryCard(
                            context,
                            'Cameras',
                            '$cameraCount devices',
                            Icons.videocam_outlined,
                            const Color(0xFFF7EDFF),
                            Colors.purple,
                          ),
                          const SizedBox(width: 12),
                          _buildCategoryCard(
                            context,
                            'Electrical',
                            '$electricalCount devices',
                            Icons.electrical_services_outlined,
                            const Color(0xFFFFF0EB),
                            Colors.deepOrange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    RoomFilterRow(
                      rooms: rooms,
                      selectedRoom: _selectedRoom,
                      roomCounts: roomCounts,
                      onSelected: (room) {
                        setState(() {
                          _selectedRoom = room;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'All Devices',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredDevices.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.86,
                      ),
                      itemBuilder: (context, index) {
                        final device = filteredDevices[index];

                        return GestureDetector(
                          onTap: () => _navigateToControlScreen(context, device),
                          onLongPress: () => _deleteDevice(device),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildDeviceVisual(context, device),
                                                                         Switch(
                                       value: device.isOn,
                                       onChanged: (val) async {
                                         DeviceState().toggleDevice(device.id, val);
                                         await DeviceApiService.toggleDevice(device.id, val);
                                       },
                                     ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  device.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  device.room,
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      device.connectionType.toLowerCase() ==
                                          'bluetooth'
                                          ? Icons.bluetooth
                                          : Icons.wifi,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      device.connectionType,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}