import 'package:flutter/material.dart';

import '../../../../../core/models/device_model.dart';
import '../models/device_asset_item.dart';

class DeviceToSceneAdapter {
  static DeviceAssetItem map(DeviceModel device) {
    return DeviceAssetItem(
      id: device.id,
      name: device.name,
      room: device.room,
      category: _mapCategory(device.category, device.controlType),
      imagePath: device.imagePath,
      functions: _mapFunctions(device.controlType, device.category),
      fallbackIcon: _mapFallbackIcon(device.controlType, device.category),
    );
  }

  static String _mapCategory(String category, String controlType) {
    final c = category.toLowerCase();
    final t = controlType.toLowerCase();

    if (c == 'lighting' || t.contains('lamp')) return 'Lighting';
    if (c == 'camera' || t.contains('cctv') || t.contains('webcam')) {
      return 'Cameras';
    }
    return 'Electrical';
  }

  static List<String> _mapFunctions(String controlType, String category) {
    final t = controlType.toLowerCase();
    final c = category.toLowerCase();

    if (t.contains('cctv') || t.contains('webcam') || c == 'camera') {
      return const ['Record', 'Stop'];
    }
    return const ['ON', 'OFF'];
  }

  static IconData _mapFallbackIcon(String controlType, String category) {
    final t = controlType.toLowerCase();
    final c = category.toLowerCase();

    if (c == 'lighting' || t.contains('lamp')) {
      return Icons.lightbulb_outline_rounded;
    }
    if (c == 'camera' || t.contains('cctv')) {
      return Icons.videocam_outlined;
    }
    if (t.contains('webcam')) {
      return Icons.camera_alt_outlined;
    }
    if (t.contains('router') || c == 'network') {
      return Icons.router_rounded;
    }
    if (t.contains('speaker') || c == 'speaker') {
      return Icons.speaker_rounded;
    }
    if (t.contains('airconditioner') || c == 'climate') {
      return Icons.ac_unit_rounded;
    }
    return Icons.devices_other_outlined;
  }
}