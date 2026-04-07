import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/enums/scene_task_type.dart';
import '../../../data/models/enums/smart_scene_type.dart';
import '../../../data/models/scene_condition_model.dart';
import '../../../data/models/scene_style_model.dart';
import '../../../data/models/scene_task_model.dart';
import '../../../state/scene_draft.dart';
import '../../../state/smart_scenes_controller.dart';
import '../../widgets/scene_condition_tile.dart';
import '../../widgets/scene_task_tile.dart';
import '../conditions/alarm_triggered_condition_screen.dart';
import '../conditions/arm_mode_condition_screen.dart';
import '../conditions/device_status_changes_screen.dart';
import '../conditions/humidity_condition_screen.dart';
import '../conditions/location_changes_screen.dart';
import '../conditions/schedule_time_screen.dart';
import '../conditions/sunrise_sunset_condition_screen.dart';
import '../conditions/temperature_condition_screen.dart';
import '../conditions/weather_condition_screen.dart';
import '../conditions/wind_speed_condition_screen.dart';
import '../tasks/change_arm_mode_task_screen.dart';
import '../tasks/control_single_device_screen.dart';
import '../tasks/delay_action_screen.dart';
import '../tasks/select_smart_scene_screen.dart';
import '../tasks/send_notification_task_screen.dart';
import '../../../../../core/state/device_state.dart';
import '../../../data/adapter/device_to_scene_adapter.dart';
import '../../../data/models/device_asset_item.dart';
class CreateSceneEditorScreen extends StatefulWidget {
  final SmartScenesController controller;
  final SceneDraft draft;

  const CreateSceneEditorScreen({
    super.key,
    required this.controller,
    required this.draft,
  });

  @override
  State<CreateSceneEditorScreen> createState() =>
      _CreateSceneEditorScreenState();
}

class _CreateSceneEditorScreenState extends State<CreateSceneEditorScreen> {
  late SceneDraft draft;

  @override
  void initState() {
    super.initState();
    draft = widget.draft;
  }

  bool get _isTapToRun => draft.type == SmartSceneType.tapToRun;
  List<DeviceAssetItem> get _availableDevices {
    return DeviceState()
        .devices
        .map(DeviceToSceneAdapter.map)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Create Scene'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: _canSave() ? _handleSave : null,
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildIfSection(),
          const SizedBox(height: 16),
          _buildThenSection(),
          if (_isTapToRun) ...[
            const SizedBox(height: 16),
            _buildStyleSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildIfSection() {
    return _BuilderSectionCard(
      title: 'If',
      badgeText: 'Condition',
      badgeColor: const Color(0xFF4A90E2),
      trailing: _RoundIconButton(
        icon: Icons.add_rounded,
        onTap: _showAddConditionMenu,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'When any condition is met',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          if (draft.conditions.isEmpty)
            const _EmptyBlockText('No conditions yet. Add a trigger to begin.')
          else
            ...draft.conditions.map(
                  (condition) => _DetailTileWrapper(
                    child: SceneConditionTile(
                      icon: _conditionIcon(condition),
                      title: condition.title,
                      subtitle: condition.subtitle,
                      imagePath: condition.payload['imagePath'] as String?,
                      onDelete: () => _removeCondition(condition.id),
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildThenSection() {
    return _BuilderSectionCard(
      title: 'Then',
      badgeText: 'Action',
      badgeColor: const Color(0xFF2ECC71),
      trailing: _RoundIconButton(
        icon: Icons.add_rounded,
        onTap: _showAddTaskMenu,
      ),
      child: draft.tasks.isEmpty
          ? Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: _showAddTaskMenu,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Task'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      )
          : Column(
        children: draft.tasks
            .map(
              (task) => _DetailTileWrapper(
                child: SceneTaskTile(
                  icon: _taskIcon(task),
                  title: task.title,
                  subtitle: task.subtitle,
                  imagePath: task.payload['imagePath'] as String?,
                  onDelete: () => _removeTask(task.id),
                ),
          ),
        )
            .toList(),
      ),
    );
  }

  Widget _buildStyleSection() {
    final style = draft.style;

    return _BuilderSectionCard(
      title: 'Style',
      badgeText: 'Tap-to-Run',
      badgeColor: const Color(0xFFF5A623),
      trailing: _RoundIconButton(
        icon: Icons.edit_outlined,
        onTap: _pickStyle,
      ),
      child: Material(
        color: Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _pickStyle,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            leading: CircleAvatar(
              backgroundColor: _colorFromHex(style?.colorHex ?? '#2596E8'),
              child: Icon(
                _iconFromKey(style?.iconKey ?? 'sun'),
                color: Colors.white,
              ),
            ),
            title: const Text(
              'Tap-to-Run Style',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Color: ${style?.colorHex ?? '#2596E8'} · Icon: ${style?.iconKey ?? 'sun'}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddConditionMenu() async {
    if (_isTapToRun) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tap-to-Run keeps a fixed launch condition.'),
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final items = [
          ('Temperature', Icons.thermostat_rounded),
          ('Humidity', Icons.water_drop_outlined),
          ('Weather', Icons.wb_cloudy_outlined),
          ('Sunrise / Sunset', Icons.wb_sunny_outlined),
          ('Wind Speed', Icons.air_rounded),
          ('When Location Changes', Icons.location_on_outlined),
          ('Schedule Time', Icons.schedule_rounded),
          ('When Device Status Changes', Icons.sensors_outlined),
          ('Change Arm Mode', Icons.shield_outlined),
          ('When Alarm Triggered', Icons.notifications_active_outlined),
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return Material(
                  color: Colors.black.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(18),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(item.$2),
                    ),
                    title: Text(item.$1),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(context, item.$1),
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    if (result == null || !mounted) return;

    Future<void> pushConditionScreen(Widget screen) async {
      final condition = await Navigator.push<SceneConditionModel>(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );

      if (condition != null) {
        setState(() {
          draft.conditions.add(condition);
        });
      }
    }

    switch (result) {
      case 'Temperature':
        await pushConditionScreen(const TemperatureConditionScreen());
        return;
      case 'Humidity':
        await pushConditionScreen(const HumidityConditionScreen());
        return;
      case 'Weather':
        await pushConditionScreen(const WeatherConditionScreen());
        return;
      case 'Sunrise / Sunset':
        await pushConditionScreen(const SunriseSunsetConditionScreen());
        return;
      case 'Wind Speed':
        await pushConditionScreen(const WindSpeedConditionScreen());
        return;
      case 'When Location Changes':
        await pushConditionScreen(const LocationChangesScreen());
        return;
      case 'Schedule Time':
        await pushConditionScreen(const ScheduleTimeScreen());
        return;
      case 'When Device Status Changes':
        await pushConditionScreen(
          DeviceStatusChangesScreen(devices: _availableDevices),
        );
        return;
      case 'Change Arm Mode':
        await pushConditionScreen(const ArmModeConditionScreen());
        return;
      case 'When Alarm Triggered':
        await pushConditionScreen(const AlarmTriggeredConditionScreen());
        return;
    }
  }

  Future<void> _showAddTaskMenu() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        final items = [
          ('Control Single Device', Icons.devices_other_outlined),
          ('Select Smart Scene', Icons.auto_awesome_motion_outlined),
          ('Change Arm Mode', Icons.shield_outlined),
          ('Send Notification', Icons.notifications_outlined),
          ('Delay the Action', Icons.hourglass_bottom_rounded),
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return Material(
                  color: Colors.black.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(18),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(item.$2),
                    ),
                    title: Text(item.$1),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.pop(context, item.$1),
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    if (result == null || !mounted) return;

    Future<void> pushTaskScreen(Widget screen) async {
      final task = await Navigator.push<SceneTaskModel>(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );

      if (task != null) {
        setState(() {
          draft.tasks.add(task);
        });
      }
    }

    switch (result) {
      case 'Control Single Device':
        await pushTaskScreen(
          ControlSingleDeviceScreen(devices: _availableDevices),
        );
        return;
      case 'Select Smart Scene':
        await pushTaskScreen(
          SelectSmartSceneScreen(controller: widget.controller),
        );
        return;
      case 'Change Arm Mode':
        await pushTaskScreen(const ChangeArmModeTaskScreen());
        return;
      case 'Send Notification':
        await pushTaskScreen(const SendNotificationScreen());
        return;
      case 'Delay the Action':
        await pushTaskScreen(const DelayActionScreen());
        return;
    }
  }

  Future<void> _pickStyle() async {
    String selectedColor = draft.style?.colorHex ?? '#F5A623';
    String selectedIcon = draft.style?.iconKey ?? 'sun';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final colors = <String>[
              '#F5A623',
              '#2596E8',
              '#8E44AD',
              '#2ECC71',
              '#E74C3C',
              '#34495E',
            ];

            final icons = <String>[
              'sun',
              'moon',
              'home',
              'book',
              'flame',
              'party',
              'briefcase',
              'plant',
              'clock',
              'play',
            ];

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Style',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Color',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: colors.map((hex) {
                        final selected = selectedColor == hex;
                        final color = _colorFromHex(hex);

                        return GestureDetector(
                          onTap: () => setModalState(() => selectedColor = hex),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? Colors.black : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: selected
                                ? const Icon(Icons.check, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Icon',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: icons.map((key) {
                        final selected = selectedIcon == key;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedIcon = key),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                                  : Colors.black.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.transparent,
                              ),
                            ),
                            child: Icon(_iconFromKey(key)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            draft.style = SceneStyleModel(
                              colorHex: selectedColor,
                              iconKey: selectedIcon,
                            );
                          });
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('OK'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _removeCondition(String id) {
    if (_isTapToRun) return;
    setState(() {
      draft.conditions.removeWhere((e) => e.id == id);
    });
  }

  void _removeTask(String id) {
    setState(() {
      draft.tasks.removeWhere((e) => e.id == id);
    });
  }

  bool _canSave() {
    if (_isTapToRun) {
      return draft.tasks.isNotEmpty && draft.style != null;
    }
    return draft.conditions.isNotEmpty && draft.tasks.isNotEmpty;
  }

  Future<void> _handleSave() async {
    final textController = TextEditingController(text: draft.name ?? '');

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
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
                  'Scene Name',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Enter scene name',
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.03),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(context, textController.text.trim());
                        },
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text('Save'),
                      ),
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

    draft.name = result.trim();
    widget.controller.createScene(draft);

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scene "$result" created successfully')),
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

class _BuilderSectionCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final Color badgeColor;
  final Widget child;
  final Widget? trailing;

  const _BuilderSectionCard({
    required this.title,
    required this.badgeText,
    required this.badgeColor,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.05),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

class _DetailTileWrapper extends StatelessWidget {
  final Widget child;

  const _DetailTileWrapper({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

class _EmptyBlockText extends StatelessWidget {
  final String text;

  const _EmptyBlockText(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Colors.black54,
        height: 1.4,
      ),
    );
  }
}