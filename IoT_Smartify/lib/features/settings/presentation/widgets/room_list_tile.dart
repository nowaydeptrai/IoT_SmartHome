import 'package:flutter/material.dart';

class RoomListTile extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const RoomListTile({
    super.key,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      onTap: onTap,
    );
  }
}

