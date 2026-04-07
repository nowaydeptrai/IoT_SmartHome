import 'package:flutter/material.dart';

import '../models/device_asset_item.dart';

class DeviceAssetMockData {
  static const devices = <DeviceAssetItem>[
    DeviceAssetItem(
      id: "1",
      name: 'Smart Lamp',
      room: 'Living Room',
      category: 'Lighting',
      imagePath: 'assets/images/devices/smart_lamp.png',
      functions: ['ON', 'OFF'],
      fallbackIcon: Icons.lightbulb_outline_rounded,
    ),
    DeviceAssetItem(
      id: "2",
      name: 'Lamp',
      room: 'Living Room',
      category: 'Lighting',
      imagePath: 'assets/images/devices/lamp.png',
      functions: ['ON', 'OFF'],
      fallbackIcon: Icons.lightbulb_outline_rounded,
    ),
    DeviceAssetItem(
      id: "3",
      name: 'Smart V1 CCTV',
      room: 'Living Room',
      category: 'Cameras',
      imagePath: 'assets/images/devices/cctv_v1.jpg',
      functions: ['Record', 'Stop'],
      fallbackIcon: Icons.videocam_outlined,
    ),
    DeviceAssetItem(
      id: "4",

      name: 'Smart V2 CCTV',
      room: 'Living Room',
      category: 'Cameras',
      imagePath: 'assets/images/devices/cctv_v2.jpg',
      functions: ['Record', 'Stop'],
      fallbackIcon: Icons.videocam_outlined,
    ),
    DeviceAssetItem(
      id: "5",

      name: 'Stereo Speaker',
      room: 'Living Room',
      category: 'Electrical',
      imagePath: 'assets/images/devices/speaker.jpg',
      functions: ['ON', 'OFF'],
      fallbackIcon: Icons.speaker_rounded,
    ),
    DeviceAssetItem(
      id: "6",

      name: 'Router',
      room: 'Living Room',
      category: 'Electrical',
      imagePath: 'assets/images/devices/router.jpg',
      functions: ['ON', 'OFF'],
      fallbackIcon: Icons.router_rounded,
    ),
    DeviceAssetItem(
      id: "7",

      name: 'Air Conditioner',
      room: 'Living Room',
      category: 'Electrical',
      imagePath: 'assets/images/devices/ac.jpg',
      functions: ['ON', 'OFF'],
      fallbackIcon: Icons.ac_unit_rounded,
    ),
    DeviceAssetItem(
      id: "8",

      name: 'Smart Webcam',
      room: 'Living Room',
      category: 'Cameras',
      imagePath: 'assets/images/devices/webcam.jpg',
      functions: ['Record', 'Stop'],
      fallbackIcon: Icons.camera_alt_outlined,
    ),
  ];
}