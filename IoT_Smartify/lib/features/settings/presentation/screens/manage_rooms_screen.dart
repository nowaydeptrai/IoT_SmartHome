import 'package:flutter/material.dart';

import '../bottom_sheets/delete_room_sheet.dart';
import '../bottom_sheets/success_sheet.dart';
import '../widgets/settings_card.dart';

class ManageRoomsScreen extends StatefulWidget {
  const ManageRoomsScreen({super.key});

  @override
  State<ManageRoomsScreen> createState() => _ManageRoomsScreenState();
}

class _ManageRoomsScreenState extends State<ManageRoomsScreen> {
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
          'Manage Rooms',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
                    _ManageRoomRow(
                      title: _rooms[i],
                      onDelete: () => _onDeleteTap(context, _rooms[i]),
                    ),
                    if (i != _rooms.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 56),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDeleteTap(BuildContext context, String roomName) async {
    final confirmed = await showDeleteRoomSheet(
      context,
      roomName: roomName,
    );
    if (!confirmed) return;

    setState(() {
      _rooms.remove(roomName);
    });

    await showSuccessSheet(
      context,
      message: 'Room deleted successfully',
    );
  }
}

class _ManageRoomRow extends StatelessWidget {
  final String title;
  final VoidCallback onDelete;

  const _ManageRoomRow({
    required this.title,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const SizedBox(
            width: 32,
            child: Icon(
              Icons.drag_handle_rounded,
              color: Colors.black38,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFE53935),
            ),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }
}

