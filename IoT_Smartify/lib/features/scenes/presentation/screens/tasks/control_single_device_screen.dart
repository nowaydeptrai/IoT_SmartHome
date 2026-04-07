import 'package:flutter/material.dart';

import '../../../data/mock/device_asset_mock_data.dart';
import '../../../data/models/device_asset_item.dart';
import '../../../data/models/enums/scene_task_type.dart';
import '../../../data/models/scene_task_model.dart';
import '../../widgets/device_image_avatar.dart';
import 'select_device_function_screen.dart';

class ControlSingleDeviceScreen extends StatefulWidget {
  final List<DeviceAssetItem> devices;

  const ControlSingleDeviceScreen({
    super.key,
    required this.devices,
  });

  @override
  State<ControlSingleDeviceScreen> createState() =>
      _ControlSingleDeviceScreenState();
}

class _ControlSingleDeviceScreenState extends State<ControlSingleDeviceScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedRoomIndex = 1;

  final List<_DeviceCategory> _categories = const [
    _DeviceCategory(
      label: 'Lighting',
      countText: '12 lights',
      icon: Icons.lightbulb_outline_rounded,
    ),
    _DeviceCategory(
      label: 'Cameras',
      countText: '8 cameras',
      icon: Icons.videocam_outlined,
    ),
    _DeviceCategory(
      label: 'Electrical',
      countText: '6 devices',
      icon: Icons.electrical_services_outlined,
    ),
  ];

  final List<String> _rooms = const [
    'All Rooms (37)',
    'Living Room (8)',
    'Bedroom',
  ];

  List<DeviceAssetItem> get _devices => widget.devices;

  List<DeviceAssetItem> get _filteredDevices {
    final selectedCategory = _categories[_selectedCategoryIndex].label;
    final roomLabel = _rooms[_selectedRoomIndex];
    final selectedRoom = roomLabel.replaceAll(RegExp(r' \(\d+\)$'), '');

    return _devices.where((device) {
      final categoryMatch = device.category == selectedCategory;
      final roomMatch =
      roomLabel.startsWith('All Rooms') ? true : device.room == selectedRoom;
      return categoryMatch && roomMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final devices = _filteredDevices;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Control Single Device'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildCategoryRow(),
          const SizedBox(height: 14),
          _buildRoomChips(),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: devices.isEmpty
                ? const Padding(
              padding: EdgeInsets.all(20),
              child: Text('No devices found.'),
            )
                : Column(
              children: List.generate(devices.length, (index) {
                final device = devices[index];
                final isLast = index == devices.length - 1;

                return Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: DeviceImageAvatar(
                        imagePath: device.imagePath,
                        fallbackIcon: device.fallbackIcon,
                        size: 52,
                        borderRadius: 14,
                      ),
                      title: Text(
                        device.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(device.room),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _openSelectFunction(device),
                    ),
                    if (!isLast)
                      Divider(
                        height: 1,
                        indent: 80,
                        endIndent: 14,
                        color: Colors.black.withValues(alpha: 0.06),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow() {
    return Row(
      children: List.generate(_categories.length, (index) {
        final category = _categories[index];
        final selected = index == _selectedCategoryIndex;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == _categories.length - 1 ? 0 : 10,
            ),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategoryIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected
                        ? Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.28)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(category.icon),
                    const SizedBox(height: 12),
                    Text(
                      category.label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.countText,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildRoomChips() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _rooms.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final selected = index == _selectedRoomIndex;
          return ChoiceChip(
            label: Text(_rooms[index]),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedRoomIndex = index;
              });
            },
          );
        },
      ),
    );
  }

  Future<void> _openSelectFunction(DeviceAssetItem device) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectDeviceFunctionScreen(device: device),
      ),
    );

    if (!mounted || result == null) return;

    final task = SceneTaskModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneTaskType.controlSingleDevice,
      title: result['deviceName'] as String,
      subtitle: '${result['room']} - Function: ${result['function']}',
      payload: {
        'deviceName': result['deviceName'],
        'room': result['room'],
        'function': result['function'],
        'imagePath': result['imagePath'],
      },
    );

    Navigator.pop(context, task);
  }
}

class _DeviceCategory {
  final String label;
  final String countText;
  final IconData icon;

  const _DeviceCategory({
    required this.label,
    required this.countText,
    required this.icon,
  });
}