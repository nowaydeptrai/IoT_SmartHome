import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class RoomFilterRow extends StatelessWidget {
  final List<String> rooms;
  final String selectedRoom;
  final ValueChanged<String> onSelected;
  final Map<String, int>? roomCounts;

  const RoomFilterRow({
    super.key,
    required this.rooms,
    required this.selectedRoom,
    required this.onSelected,
    this.roomCounts,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: rooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final room = rooms[index];
          final selected = room == selectedRoom;
          final count = roomCounts?[room];

          final label = count != null ? '$room ($count)' : room;

          return GestureDetector(
            onTap: () => onSelected(room),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: selected ? null : Border.all(color: AppColors.divider),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}