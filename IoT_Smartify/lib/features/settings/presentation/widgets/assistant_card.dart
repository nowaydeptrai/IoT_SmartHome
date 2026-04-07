import 'package:flutter/material.dart';

class AssistantCard extends StatelessWidget {
  final Widget child;

  const AssistantCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(child: child);
  }
}

