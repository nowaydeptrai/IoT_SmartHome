import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';
import '../../../state/scene_draft.dart';
import '../../../state/smart_scenes_controller.dart';
import 'create_scene_editor_screen.dart';

class CreateSceneTypeScreen extends StatelessWidget {
  final SmartScenesController controller;

  const CreateSceneTypeScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final items = <_CreateSceneTypeItem>[
      const _CreateSceneTypeItem(
        title: 'Tap-to-Run',
        subtitle: 'One tap to execute commands',
        icon: Icons.touch_app_rounded,
        color: Color(0xFFF5A623),
        type: _CreateSceneFlowType.tapToRun,
      ),
      const _CreateSceneTypeItem(
        title: 'When Weather Changes',
        subtitle: 'Temperature, humidity, weather and more',
        icon: Icons.cloud_outlined,
        color: Color(0xFF4A90E2),
        type: _CreateSceneFlowType.weather,
      ),
      const _CreateSceneTypeItem(
        title: 'When Location Changes',
        subtitle: 'Arrive at or leave a preset location',
        icon: Icons.location_on_outlined,
        color: Color(0xFF7B61FF),
        type: _CreateSceneFlowType.location,
      ),
      const _CreateSceneTypeItem(
        title: 'Schedule Time',
        subtitle: 'Run scenes at a specific time',
        icon: Icons.schedule_rounded,
        color: Color(0xFF2ECC71),
        type: _CreateSceneFlowType.schedule,
      ),
      const _CreateSceneTypeItem(
        title: 'When Device Status Changes',
        subtitle: 'Trigger from device state updates',
        icon: Icons.sensors_outlined,
        color: Color(0xFFFF8A65),
        type: _CreateSceneFlowType.deviceStatus,
      ),
      const _CreateSceneTypeItem(
        title: 'Change Arm Mode',
        subtitle: 'Trigger based on arm mode changes',
        icon: Icons.shield_outlined,
        color: Color(0xFF26A69A),
        type: _CreateSceneFlowType.armMode,
      ),
      const _CreateSceneTypeItem(
        title: 'When Alarm Triggered',
        subtitle: 'Run actions when alarm is triggered',
        icon: Icons.notifications_active_outlined,
        color: Color(0xFFFF5A5F),
        type: _CreateSceneFlowType.alarmTriggered,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Create Scene'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];

          return _CreateSceneTypeCard(
            item: item,
            onTap: () {
              final draft = _buildDraftFromType(controller, item.type);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateSceneEditorScreen(
                    controller: controller,
                    draft: draft,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  SceneDraft _buildDraftFromType(
      SmartScenesController controller,
      _CreateSceneFlowType type,
      ) {
    switch (type) {
      case _CreateSceneFlowType.tapToRun:
        return controller.buildTapToRunDraft();

      case _CreateSceneFlowType.weather:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_weather_entry',
              type: SceneConditionType.weatherTemperature,
              title: 'Temperature: > 20°C',
              subtitle: 'New York City',
              payload: {
                'location': 'New York City',
                'operator': '>',
                'value': 20,
                'unit': 'celsius',
              },
            ),
          );

      case _CreateSceneFlowType.location:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_location_entry',
              type: SceneConditionType.locationArrive,
              title: 'Arrive at',
              subtitle: '701 7th Ave, New York, 10036, USA',
              payload: {
                'address': '701 7th Ave, New York, 10036, USA',
                'mode': 'arrive',
              },
            ),
          );

      case _CreateSceneFlowType.schedule:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_schedule_entry',
              type: SceneConditionType.scheduleTime,
              title: 'Schedule Time: 21:45 PM',
              subtitle: 'Every Day',
              payload: {
                'time': '21:45',
                'repeat': 'every_day',
              },
            ),
          );

      case _CreateSceneFlowType.deviceStatus:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_device_status_entry',
              type: SceneConditionType.deviceStatusChange,
              title: 'Device Status Changes',
              subtitle: 'Smart Lamp status changed',
              payload: {
                'deviceName': 'Smart Lamp',
              },
            ),
          );

      case _CreateSceneFlowType.armMode:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_arm_mode_entry',
              type: SceneConditionType.armModeChange,
              title: 'Change Arm Mode',
              subtitle: 'Away Mode',
              payload: {
                'mode': 'away',
              },
            ),
          );

      case _CreateSceneFlowType.alarmTriggered:
        return SceneDraft.automation()
          ..conditions.add(
            const SceneConditionModel(
              id: 'draft_alarm_entry',
              type: SceneConditionType.alarmTriggered,
              title: 'When Alarm Triggered',
              subtitle: 'Security alarm was triggered',
              payload: {},
            ),
          );
    }
  }
}

enum _CreateSceneFlowType {
  tapToRun,
  weather,
  location,
  schedule,
  deviceStatus,
  armMode,
  alarmTriggered,
}

class _CreateSceneTypeItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final _CreateSceneFlowType type;

  const _CreateSceneTypeItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.type,
  });
}

class _CreateSceneTypeCard extends StatelessWidget {
  final _CreateSceneTypeItem item;
  final VoidCallback onTap;

  const _CreateSceneTypeCard({
    required this.item,
    required this.onTap,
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
          padding: const EdgeInsets.all(18),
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
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: item.color.withValues(alpha: 0.12),
                child: Icon(item.icon, color: item.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}