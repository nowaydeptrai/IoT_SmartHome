import 'package:flutter/material.dart';

import '../bottom_sheets/add_room_sheet.dart';
import '../bottom_sheets/delete_room_sheet.dart';
import '../widgets/outline_button.dart';
import '../widgets/settings_card.dart';
import 'manage_rooms_screen.dart';

class RoomManagementScreen extends StatefulWidget {
  const RoomManagementScreen({super.key});

  @override
  State<RoomManagementScreen> createState() => _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  final List<String> _rooms = [
    'Living Room',
    'Bedroom',
    'Bathroom',
    'Kitchen',
    'Dining Room',
    'Backyard',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        centerTitle: true,
        title: const Text(
          'Room Management',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ManageRoomsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < _rooms.length; i++) ...[
                    _RoomRow(
                      title: _rooms[i],
                      onTap: () => _onRoomTap(context, _rooms[i]),
                    ),
                    if (i != _rooms.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlineButton(
              text: 'Add Room',
              onTap: () => _onAddRoomTap(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onAddRoomTap(BuildContext context) async {
    final result = await showAddRoomSheet(context);
    final name = result?.trim();
    if (name == null || name.isEmpty) {
      return;
    }
    final lower = name.toLowerCase();
    if (_rooms.any((r) => r.toLowerCase() == lower)) {
      return;
    }
    setState(() {
      _rooms.add(name);
    });
  }

  Future<void> _onRoomTap(BuildContext context, String roomName) async {
    final shouldDelete = await showDeleteRoomSheet(
      context,
      roomName: roomName,
    );
    if (!shouldDelete) {
      return;
    }
    setState(() {
      _rooms.remove(roomName);
    });
  }
}

class _RoomRow extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _RoomRow({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}

