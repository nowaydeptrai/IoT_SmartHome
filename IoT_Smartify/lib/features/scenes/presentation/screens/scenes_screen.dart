import 'package:flutter/material.dart';

import '../../data/models/enums/scene_condition_type.dart';
import '../../data/models/enums/scene_task_type.dart';
import '../../data/models/enums/smart_scene_type.dart';
import '../../data/models/smart_scene_model.dart';
import '../../state/smart_scenes_controller.dart';
import '../widgets/automation_scene_card.dart';
import '../widgets/scene_summary_visual.dart';
import '../widgets/tap_to_run_scene_card.dart';
import 'create_scene/create_scene_type_screen.dart';
import 'logs_screen.dart';
import 'manage_smart_scenes_screen.dart';
import 'scene_detail_screen.dart';

class ScenesScreen extends StatefulWidget {
  const ScenesScreen({super.key});

  @override
  State<ScenesScreen> createState() => _ScenesScreenState();
}

class _ScenesScreenState extends State<ScenesScreen> {
  final SmartScenesController _controller = SmartScenesController();
  int _tabIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F8),
          appBar: AppBar(
            backgroundColor: const Color(0xFFF5F5F8),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            titleSpacing: 16,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'My Home',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down_rounded),
              ],
            ),
            actions: [
              _HeaderIconButton(
                icon: Icons.description_outlined,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LogsScreen(controller: _controller),
                    ),
                  );
                },
              ),
              const SizedBox(width: 4),
              _HeaderIconButton(
                icon: Icons.grid_view_outlined,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ManageSmartScenesScreen(controller: _controller),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
            ],
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateSceneTypeScreen(
                      controller: _controller,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.add, size: 30),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildSegmentedTabs(),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: _tabIndex == 0
                      ? _buildAutomationList()
                      : _buildTapToRunGrid(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8E8ED),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Automation',
              selected: _tabIndex == 0,
              onTap: () => setState(() => _tabIndex = 0),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SegmentTab(
              label: 'Tap-to-Run',
              selected: _tabIndex == 1,
              onTap: () => setState(() => _tabIndex = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutomationList() {
    final scenes = _controller.state.automationScenes;

    if (scenes.isEmpty) {
      return const _EmptyState(
        icon: Icons.auto_awesome_motion_outlined,
        title: 'No automation scenes yet',
        subtitle: 'Tap + to create your first automation.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      itemCount: scenes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final scene = scenes[index];

        return AutomationSceneCard(
          title: scene.name,
          taskCountText: _taskCountText(scene.tasks.length),
          enabled: scene.enabled,
          summaryVisuals: _buildAutomationSummaryVisuals(scene),
          onToggle: (value) {
            _controller.toggleAutomation(scene.id, value);
          },
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SceneDetailScreen(
                  controller: _controller,
                  sceneId: scene.id,
                  type: scene.type,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTapToRunGrid() {
    final scenes = _controller.state.tapToRunScenes;

    if (scenes.isEmpty) {
      return const _EmptyState(
        icon: Icons.touch_app_outlined,
        title: 'No tap-to-run scenes yet',
        subtitle: 'Tap + to create your first tap-to-run scene.',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.9,
      ),
      itemCount: scenes.length,
      itemBuilder: (context, index) {
        final scene = scenes[index];
        final color = _colorFromHex(scene.style?.colorHex ?? '#2596E8');
        final icon = _iconFromKey(scene.style?.iconKey ?? 'bolt');

        return TapToRunSceneCard(
          title: scene.name,
          taskCountText: _taskCountText(scene.tasks.length),
          color: color,
          icon: icon,
          summaryVisuals: _buildTapToRunSummaryVisuals(scene),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SceneDetailScreen(
                  controller: _controller,
                  sceneId: scene.id,
                  type: scene.type,
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<SceneSummaryVisual> _buildAutomationSummaryVisuals(SmartSceneModel scene) {
    final conditionVisuals = scene.conditions
        .map(_conditionVisual)
        .whereType<SceneSummaryVisual>()
        .take(2)
        .toList();

    final taskVisuals = scene.tasks
        .map(_taskVisual)
        .whereType<SceneSummaryVisual>()
        .take(2)
        .toList();

    final result = <SceneSummaryVisual>[];
    result.addAll(conditionVisuals);
    if (conditionVisuals.isNotEmpty && taskVisuals.isNotEmpty) {
      result.add(const SceneSummaryVisual.arrow());
    }
    result.addAll(taskVisuals);

    if (result.isEmpty) {
      return const [
        SceneSummaryVisual.icon(Icons.bolt_rounded),
        SceneSummaryVisual.arrow(),
        SceneSummaryVisual.icon(Icons.play_arrow_rounded),
      ];
    }

    return result;
  }

  List<SceneSummaryVisual> _buildTapToRunSummaryVisuals(SmartSceneModel scene) {
    final taskVisuals = scene.tasks
        .map(_taskVisual)
        .whereType<SceneSummaryVisual>()
        .take(3)
        .toList();

    if (taskVisuals.isEmpty) {
      return const [
        SceneSummaryVisual.icon(Icons.play_arrow_rounded),
      ];
    }

    return taskVisuals;
  }

  SceneSummaryVisual? _conditionVisual(dynamic condition) {
    final imagePath = condition.payload['imagePath'] as String?;
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      return SceneSummaryVisual.image(imagePath);
    }

    return SceneSummaryVisual.icon(_conditionIcon(condition.type));
  }

  SceneSummaryVisual? _taskVisual(dynamic task) {
    final imagePath = task.payload['imagePath'] as String?;
    if (imagePath != null && imagePath.trim().isNotEmpty) {
      return SceneSummaryVisual.image(imagePath);
    }

    return SceneSummaryVisual.icon(_taskIcon(task.type));
  }

  IconData _conditionIcon(SceneConditionType type) {
    switch (type) {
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

  IconData _taskIcon(SceneTaskType type) {
    switch (type) {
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

  String _taskCountText(int count) {
    return '$count ${count == 1 ? 'task' : 'tasks'}';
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

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon),
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? Theme.of(context).colorScheme.primary : Colors.transparent;
    final fg = selected ? Colors.white : Theme.of(context).colorScheme.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [
            BoxShadow(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}