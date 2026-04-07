import 'package:flutter/material.dart';

import '../../../data/models/device_asset_item.dart';
import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';
import '../../widgets/device_image_avatar.dart';

class DeviceStatusChangesScreen extends StatefulWidget {
  final List<DeviceAssetItem> devices;

  const DeviceStatusChangesScreen({
    super.key,
    required this.devices,
  });

  @override
  State<DeviceStatusChangesScreen> createState() =>
      _DeviceStatusChangesScreenState();
}

class _DeviceStatusChangesScreenState
    extends State<DeviceStatusChangesScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedRoomIndex = 0;
  DeviceAssetItem? _selectedDevice;
  String _selectedStatus = 'ON';

  final List<_DeviceCategory> _categories = const [
    _DeviceCategory(
      label: 'Lighting',
      icon: Icons.lightbulb_outline_rounded,
    ),
    _DeviceCategory(
      label: 'Cameras',
      icon: Icons.videocam_outlined,
    ),
    _DeviceCategory(
      label: 'Electrical',
      icon: Icons.electrical_services_outlined,
    ),
  ];

  List<DeviceAssetItem> get _devices => widget.devices;

  List<String> get _rooms {
    final uniqueRooms = _devices.map((e) => e.room).toSet().toList()..sort();
    return ['All Rooms', ...uniqueRooms];
  }

  List<DeviceAssetItem> get _filteredDevices {
    final selectedCategory = _categories[_selectedCategoryIndex].label;
    final roomLabel = _rooms[_selectedRoomIndex];

    return _devices.where((device) {
      final categoryMatch = device.category == selectedCategory;
      final roomMatch = roomLabel == 'All Rooms' ? true : device.room == roomLabel;
      return categoryMatch && roomMatch;
    }).toList();
  }

  List<String> get _statusOptions {
    if (_selectedDevice == null) return const [];

    final name = _selectedDevice!.name.toLowerCase();
    final category = _selectedDevice!.category.toLowerCase();

    if (category == 'Cameras' || name.contains('cctv') || name.contains('webcam')) {
      return const ['Motion Detected', 'Online', 'Offline'];
    }

    if (name.contains('router')) {
      return const ['Online', 'Offline'];
    }

    return const ['ON', 'OFF'];
  }

  @override
  void initState() {
    super.initState();
    _syncSelection();
  }

  void _syncSelection() {
    final devices = _filteredDevices;

    if (devices.isEmpty) {
      _selectedDevice = null;
      _selectedStatus = 'ON';
      return;
    }

    final stillExists = devices.any((d) => d.id == _selectedDevice?.id);

    if (!stillExists) {
      _selectedDevice = devices.first;
      _selectedStatus = _statusOptions.first;
      return;
    }

    if (!_statusOptions.contains(_selectedStatus)) {
      _selectedStatus = _statusOptions.first;
    }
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
        title: const Text('When Device Status Changes'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _selectedDevice == null ? null : _handleContinue,
            child: const Text('Continue'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCategoryRow(),
          const SizedBox(height: 14),
          _buildRoomChips(),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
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
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No devices found for this filter.'),
            )
                : Column(
              children: [
                ...devices.map(
                      (device) => RadioListTile<DeviceAssetItem>(
                    contentPadding: EdgeInsets.zero,
                    value: device,
                    groupValue: _selectedDevice,
                    title: Text(device.name),
                    subtitle: Text(device.room),
                    secondary: DeviceImageAvatar(
                      imagePath: device.imagePath,
                      fallbackIcon: device.fallbackIcon,
                      size: 52,
                      borderRadius: 14,
                    ),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDevice = value;
                          _selectedStatus = _statusOptions.first;
                        });
                      }
                    },
                  ),
                ),
                if (_selectedDevice != null) ...[
                  const Divider(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Status',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._statusOptions.map(
                        (status) => RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      value: status,
                      groupValue: _selectedStatus,
                      title: Text(status),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedStatus = value);
                        }
                      },
                    ),
                  ),
                ],
              ],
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

        final count = _devices.where((d) => d.category == category.label).length;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == _categories.length - 1 ? 0 : 10,
            ),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategoryIndex = index;
                  _syncSelection();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.28)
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
                      '$count devices',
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
          final room = _rooms[index];
          final selected = index == _selectedRoomIndex;

          final count = room == 'All Rooms'
              ? _devices.length
              : _devices.where((d) => d.room == room).length;

          return ChoiceChip(
            label: Text(room == 'All Rooms' ? 'All Rooms ($count)' : '$room ($count)'),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedRoomIndex = index;
                _syncSelection();
              });
            },
          );
        },
      ),
    );
  }

  void _handleContinue() {
    final device = _selectedDevice!;

    final condition = SceneConditionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneConditionType.deviceStatusChange,
      title: device.name,
      subtitle: 'Status: $_selectedStatus',
      payload: {
        'deviceId': device.id,
        'deviceName': device.name,
        'room': device.room,
        'status': _selectedStatus,
        'imagePath': device.imagePath,
      },
    );

    Navigator.pop(context, condition);
  }
}

class _DeviceCategory {
  final String label;
  final IconData icon;

  const _DeviceCategory({
    required this.label,
    required this.icon,
  });
}