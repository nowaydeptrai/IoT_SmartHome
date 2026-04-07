import 'package:flutter/material.dart';

class MemberListTile extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const MemberListTile({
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

