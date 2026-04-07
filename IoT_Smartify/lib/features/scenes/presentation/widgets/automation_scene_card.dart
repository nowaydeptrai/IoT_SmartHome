import 'package:flutter/material.dart';

import 'device_image_avatar.dart';
import 'scene_summary_visual.dart';

class AutomationSceneCard extends StatelessWidget {
  final String title;
  final String taskCountText;
  final bool enabled;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final List<SceneSummaryVisual> summaryVisuals;

  const AutomationSceneCard({
    super.key,
    required this.title,
    required this.taskCountText,
    required this.enabled,
    this.onToggle,
    this.onTap,
    this.summaryVisuals = const [
      SceneSummaryVisual.icon(Icons.wb_sunny_outlined),
      SceneSummaryVisual.arrow(),
      SceneSummaryVisual.icon(Icons.lightbulb_outline_rounded),
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.03),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                taskCountText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _buildSummaryChips(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Switch(
                    value: enabled,
                    onChanged: onToggle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSummaryChips() {
    return summaryVisuals.map((visual) {
      if (visual.isArrow) {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Icon(Icons.arrow_forward_rounded, size: 18),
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
          color: Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          visual.icon ?? Icons.devices_other_outlined,
          size: 18,
          color: Colors.black87,
        ),
      );
    }).toList();
  }
}