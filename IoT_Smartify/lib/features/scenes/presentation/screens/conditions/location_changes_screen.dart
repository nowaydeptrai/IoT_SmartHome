import 'package:flutter/material.dart';

import '../../../data/models/scene_condition_model.dart';
import 'arrive_location_screen.dart';
import 'leave_location_screen.dart';

class LocationChangesScreen extends StatelessWidget {
  const LocationChangesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('When Location Changes'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LocationOptionCard(
            icon: Icons.login_rounded,
            iconColor: const Color(0xFF52B266),
            title: '“Arrive at” a Preset Location',
            subtitle: 'Example: When I come home, turn on all the lights in the house.',
            onTap: () async {
              final result = await Navigator.push<SceneConditionModel>(
                context,
                MaterialPageRoute(
                  builder: (_) => const ArriveLocationScreen(),
                ),
              );

              if (result != null && context.mounted) {
                Navigator.pop(context, result);
              }
            },
          ),
          const SizedBox(height: 12),
          _LocationOptionCard(
            icon: Icons.logout_rounded,
            iconColor: const Color(0xFFFF6B57),
            title: '“Leave” a Preset Location',
            subtitle: 'Example: When I leave the house, turn off all devices.',
            onTap: () async {
              final result = await Navigator.push<SceneConditionModel>(
                context,
                MaterialPageRoute(
                  builder: (_) => const LeaveLocationScreen(),
                ),
              );

              if (result != null && context.mounted) {
                Navigator.pop(context, result);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _LocationOptionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LocationOptionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.03),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: iconColor.withValues(alpha: 0.12),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}