import 'package:flutter/material.dart';

class DeviceAssetItem {
  final String id;
  final String name;
  final String room;
  final String category;
  final String imagePath;
  final List<String> functions;
  final IconData fallbackIcon;

  const DeviceAssetItem({
    required this.id,
    required this.name,
    required this.room,
    required this.category,
    required this.imagePath,
    required this.functions,
    required this.fallbackIcon,
  });
}