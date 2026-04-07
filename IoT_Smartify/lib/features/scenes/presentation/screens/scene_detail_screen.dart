import 'package:flutter/material.dart';

import '../../data/models/enums/scene_condition_type.dart';
import '../../data/models/enums/scene_task_type.dart';
import '../../data/models/enums/smart_scene_type.dart';
import '../../data/models/scene_condition_model.dart';
import '../../data/models/scene_task_model.dart';
import '../../data/models/smart_scene_model.dart';
import '../../state/smart_scenes_controller.dart';
import '../widgets/device_image_avatar.dart';
import '../widgets/scene_summary_visual.dart';
class SceneDetailScreen extends StatefulWidget {
  final SmartScenesController controller;
  final String sceneId;
  final SmartSceneType type;

  const SceneDetailScreen({
    super.key,
    required this.controller,
    required this.sceneId,
    required this.type,
  });

  @override
  State<SceneDetailScreen> createState() => _SceneDetailScreenState();
}

class _SceneDetailScreenState extends State<SceneDetailScreen> {
  List<Widget> _buildHeaderVisuals(SmartSceneModel scene, bool isTapToRun) {
    final visuals = <SceneSummaryVisual>[];

    for (final condition in scene.conditions.take(2)) {
      final imagePath = condition.payload['imagePath'] as String?;
      if (imagePath != null && imagePath.trim().isNotEmpty) {
        visuals.add(SceneSummaryVisual.image(imagePath));
      } else {
        visuals.add(SceneSummaryVisual.icon(_conditionIcon(condition)));
      }
    }

    if (scene.conditions.isNotEmpty && scene.tasks.isNotEmpty) {
      visuals.add(const SceneSummaryVisual.arrow());
    }

    for (final task in scene.tasks.take(2)) {
      final imagePath = task.payload['imagePath'] as String?;
      if (imagePath != null && imagePath.trim().isNotEmpty) {
        visuals.add(SceneSummaryVisual.image(imagePath));
      } else {
        visuals.add(SceneSummaryVisual.icon(_taskIcon(task)));
      }
    }

    if (visuals.isEmpty) {
      visuals.add(SceneSummaryVisual.icon(
        isTapToRun ? Icons.play_arrow_rounded : Icons.bolt_rounded,
      ));
    }

    return visuals.take(4).map((visual) {
      if (visual.isArrow) {
        return Icon(
          Icons.arrow_forward_rounded,
          size: 18,
          color: isTapToRun ? Colors.white : Colors.black87,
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
          color: isTapToRun
              ? Colors.white.withValues(alpha: 0.16)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          visual.icon ?? Icons.devices_other_outlined,
          size: 18,
          color: isTapToRun ? Colors.white : Colors.black87,
        ),
      );
    }).toList();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final scene = widget.controller.getSceneById(
          sceneId: widget.sceneId,
          type: widget.type,
        );

        if (scene == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Scene Detail')),
            body: const Center(child: Text('Scene not found.')),
          );
        }

        final isTapToRun = scene.type == SmartSceneType.tapToRun;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F8),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF5F5F8),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: const Text('Scene Detail'),
            actions: [
              IconButton(
                onPressed: () => _renameScene(scene),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                onPressed: () => _deleteScene(scene),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: isTapToRun
                ? FilledButton.icon(
              onPressed: () {
                widget.controller.addExecutionLog(
                  sceneId: scene.id,
                  sceneName: scene.name,
                  success: true,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Running "${scene.name}"...')),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Run Scene'),
            )
                : FilledButton.icon(
              onPressed: () {
                widget.controller.toggleAutomation(
                  scene.id,
                  !scene.enabled,
                );
              },
              icon: Icon(
                scene.enabled
                    ? Icons.toggle_on_rounded
                    : Icons.toggle_off_rounded,
              ),
              label: Text(
                scene.enabled ? 'Disable Automation' : 'Enable Automation',
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _buildHeader(scene),
              const SizedBox(height: 16),
              _buildIfSection(scene),
              const SizedBox(height: 16),
              _buildThenSection(scene),
              if (isTapToRun) ...[
                const SizedBox(height: 16),
                _buildStyleSection(scene),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(SmartSceneModel scene) {
    final isTapToRun = scene.type == SmartSceneType.tapToRun;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isTapToRun
            ? _colorFromHex(scene.style?.colorHex ?? '#2596E8')
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: Colors.black.withValues(alpha: isTapToRun ? 0 : 0.03),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor:
            isTapToRun ? Colors.white : Colors.black.withValues(alpha: 0.05),
            child: Icon(
              isTapToRun
                  ? _iconFromKey(scene.style?.iconKey ?? 'sun')
                  : Icons.auto_awesome_motion_outlined,
              color: isTapToRun
                  ? _colorFromHex(scene.style?.colorHex ?? '#2596E8')
                  : Colors.black87,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scene.name,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isTapToRun ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${scene.tasks.length} ${scene.tasks.length == 1 ? 'task' : 'tasks'}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isTapToRun
                        ? Colors.white.withValues(alpha: 0.85)
                        : Colors.black54,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _buildHeaderVisuals(scene, isTapToRun),
                ),
              ],
            ),
          ),
          if (!isTapToRun)
            Switch(
              value: scene.enabled,
              onChanged: (value) {
                widget.controller.toggleAutomation(scene.id, value);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildIfSection(SmartSceneModel scene) {
    return _SectionCard(
      title: 'If',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'When any condition is met',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (scene.conditions.isEmpty)
            const _EmptyText('No conditions.')
          else
            ...scene.conditions.map(
                  (condition) => _DetailTile(
                    icon: _conditionIcon(condition),
                    title: condition.title,
                    subtitle: condition.subtitle,
                    imagePath: condition.payload['imagePath'] as String?,
                  ),
            ),
        ],
      ),
    );
  }

  Widget _buildThenSection(SmartSceneModel scene) {
    return _SectionCard(
      title: 'Then',
      child: scene.tasks.isEmpty
          ? const _EmptyText('No tasks.')
          : Column(
        children: scene.tasks
            .map(
              (task) => _DetailTile(
            icon: _taskIcon(task),
            title: task.title,
            subtitle: task.subtitle,
                imagePath: task.payload['imagePath'] as String?,
          ),
        )
            .toList(),
      ),
    );
  }

  Widget _buildStyleSection(SmartSceneModel scene) {
    return _SectionCard(
      title: 'Style',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: _colorFromHex(scene.style?.colorHex ?? '#2596E8'),
          child: Icon(
            _iconFromKey(scene.style?.iconKey ?? 'sun'),
            color: Colors.white,
          ),
        ),
        title: const Text('Tap-to-Run Style'),
        subtitle: Text(
          'Color: ${scene.style?.colorHex ?? '#2596E8'} · Icon: ${scene.style?.iconKey ?? 'sun'}',
        ),
      ),
    );
  }

  Future<void> _renameScene(SmartSceneModel scene) async {
    final controller = TextEditingController(text: scene.name);

    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Rename Scene',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Enter new scene name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.pop(context, controller.text.trim()),
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (result == null || result.trim().isEmpty) return;

    widget.controller.renameScene(
      sceneId: scene.id,
      type: scene.type,
      newName: result.trim(),
    );
  }

  Future<void> _deleteScene(SmartSceneModel scene) async {
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Delete Smart Scene',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFF5A5F),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Are you sure you want to delete "${scene.name}"?',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Yes, Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirm != true) return;

    widget.controller.deleteScene(scene.id, scene.type);

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scene "${scene.name}" deleted')),
    );
  }

  IconData _conditionIcon(SceneConditionModel condition) {
    switch (condition.type) {
      case SceneConditionType.tapToRunLaunch:
        return Icons.touch_app_rounded;
      case SceneConditionType.weatherTemperature:
        return Icons.thermostat_rounded;
      case SceneConditionType.weatherHumidity:
        return Icons.water_drop_outlined;
      case SceneConditionType.weatherState:
        return Icons.wb_cloudy_outlined;
      case SceneConditionType.sunriseSunset:
        return Icons.wb_sunny_outlined;
      case SceneConditionType.windSpeed:
        return Icons.air_rounded;
      case SceneConditionType.locationArrive:
        return Icons.login_rounded;
      case SceneConditionType.locationLeave:
        return Icons.logout_rounded;
      case SceneConditionType.scheduleTime:
        return Icons.schedule_rounded;
      case SceneConditionType.deviceStatusChange:
        return Icons.sensors_outlined;
      case SceneConditionType.armModeChange:
        return Icons.shield_outlined;
      case SceneConditionType.alarmTriggered:
        return Icons.notifications_active_outlined;
    }
  }

  IconData _taskIcon(SceneTaskModel task) {
    switch (task.type) {
      case SceneTaskType.controlSingleDevice:
        return Icons.devices_other_outlined;
      case SceneTaskType.selectSmartScene:
        return Icons.auto_awesome_motion_outlined;
      case SceneTaskType.changeArmMode:
        return Icons.shield_outlined;
      case SceneTaskType.sendNotification:
        return Icons.notifications_outlined;
      case SceneTaskType.delayAction:
        return Icons.hourglass_bottom_rounded;
    }
  }

  Color _colorFromHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final buffer = StringBuffer();
    if (cleaned.length == 6) buffer.write('FF');
    buffer.write(cleaned);
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  IconData _iconFromKey(String key) {
    switch (key) {
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'moon':
        return Icons.nightlight_round;
      case 'home':
        return Icons.home_rounded;
      case 'book':
        return Icons.menu_book_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'party':
        return Icons.celebration_rounded;
      case 'briefcase':
        return Icons.work_rounded;
      case 'plant':
        return Icons.local_florist_rounded;
      case 'clock':
        return Icons.schedule_rounded;
      case 'play':
        return Icons.play_circle_fill_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.03),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? imagePath;

  const _DetailTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: imagePath != null && imagePath!.trim().isNotEmpty
          ? DeviceImageAvatar(
        imagePath: imagePath!,
        fallbackIcon: icon,
        size: 48,
        borderRadius: 12,
      )
          : CircleAvatar(
        backgroundColor: Colors.black.withValues(alpha: 0.05),
        child: Icon(icon, color: Colors.black87),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle),
    );
  }
}

class _EmptyText extends StatelessWidget {
  final String text;

  const _EmptyText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Colors.black54,
      ),
    );
  }
}