import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/routes/route_names.dart';

class CategoryDetailScreen extends StatelessWidget {
  const CategoryDetailScreen({super.key});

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

  String _routeForDevice(DeviceModel device) {
    switch (device.controlType) {
      case 'lamp':
        return RouteNames.deviceControlLamp;
      case 'cctv':
        return RouteNames.deviceControlCctv;
      case 'speaker':
        return RouteNames.deviceControlSpeaker;
      case 'airConditioner':
        return RouteNames.deviceControlAc;
      default:
        return RouteNames.deviceControlLamp;
    }
  }

  Widget _buildDeviceVisual(BuildContext context, DeviceModel device) {
    if (device.imagePath.isNotEmpty) {
      return Image.asset(
        device.imagePath,
        height: 56,
        width: 56,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) {
          return Icon(
            _iconForDevice(device),
            size: 42,
            color: Theme.of(context).primaryColor,
          );
        },
      );
    }

    return Icon(
      _iconForDevice(device),
      size: 42,
      color: Theme.of(context).primaryColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final category = (args is String ? args : 'Lighting').trim();

    final allDevices = DeviceState().devicesNotifier.value;

    List<DeviceModel> filteredDevices;
    switch (category.toLowerCase()) {
      case 'lighting':
        filteredDevices = allDevices
            .where((d) =>
        d.controlType == 'lamp' ||
            d.category.toLowerCase() == 'lighting')
            .toList();
        break;
      case 'cameras':
        filteredDevices = allDevices
            .where((d) =>
        d.controlType == 'cctv' ||
            d.controlType == 'webcam' ||
            d.category.toLowerCase() == 'camera')
            .toList();
        break;
      case 'electrical':
        filteredDevices = allDevices
            .where((d) =>
        d.controlType == 'speaker' ||
            d.controlType == 'router' ||
            d.controlType == 'airConditioner')
            .toList();
        break;
      default:
        filteredDevices = allDevices;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          category,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.builder(
          itemCount: filteredDevices.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final device = filteredDevices[index];

            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  _routeForDevice(device),
                  arguments: device,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(22),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildDeviceVisual(context, device),
                        Switch(
                          value: device.isOn,
                          onChanged: (value) {
                            DeviceState().toggleDevice(device.id, value);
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
                      device.connectionType,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      device.room,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}