import 'package:flutter/material.dart';

import 'device_image_avatar.dart';
import 'scene_summary_visual.dart';

class TapToRunSceneCard extends StatelessWidget {
  final String title;
  final String taskCountText;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;
  final List<SceneSummaryVisual> summaryVisuals;

  const TapToRunSceneCard({
    super.key,
    required this.title,
    required this.taskCountText,
    required this.color,
    required this.icon,
    this.onTap,
    this.summaryVisuals = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const Spacer(),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (summaryVisuals.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _buildSummaryVisuals(),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  taskCountText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSummaryVisuals() {
    return summaryVisuals.take(3).map((visual) {
      if (visual.isArrow) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: Colors.white,
          ),
        );
      }

      if (visual.imagePath != null && visual.imagePath!.trim().isNotEmpty) {
        return DeviceImageAvatar(
          imagePath: visual.imagePath!,
          fallbackIcon: visual.icon ?? Icons.devices_other_outlined,
          size: 34,
          borderRadius: 10,
        );
      }

      return Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          visual.icon ?? Icons.play_arrow_rounded,
          size: 18,
          color: Colors.white,
        ),
      );
    }).toList();
  }
}