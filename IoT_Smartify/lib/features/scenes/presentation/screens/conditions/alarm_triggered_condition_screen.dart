import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class AlarmTriggeredConditionScreen extends StatefulWidget {
  const AlarmTriggeredConditionScreen({super.key});

  @override
  State<AlarmTriggeredConditionScreen> createState() =>
      _AlarmTriggeredConditionScreenState();
}

class _AlarmTriggeredConditionScreenState
    extends State<AlarmTriggeredConditionScreen> {
  String _selectedAlarm = 'Security Alarm';

  final List<_AlarmOption> _options = const [
    _AlarmOption(
      title: 'Security Alarm',
      subtitle: 'Trigger when intrusion alarm is activated',
      icon: Icons.security_rounded,
    ),
    _AlarmOption(
      title: 'Fire Alarm',
      subtitle: 'Trigger when fire alarm is activated',
      icon: Icons.local_fire_department_rounded,
    ),
    _AlarmOption(
      title: 'Emergency Alarm',
      subtitle: 'Trigger when emergency alarm is activated',
      icon: Icons.warning_amber_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('When Alarm Triggered'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _handleContinue,
            child: const Text('Continue'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _options.map((option) {
          final selected = option.title == _selectedAlarm;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () {
                  setState(() => _selectedAlarm = option.title);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: selected
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.06)
                        : Colors.white,
                    border: Border.all(
                      color: selected
                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.28)
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: selected
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                            : Colors.black.withValues(alpha: 0.05),
                        child: Icon(
                          option.icon,
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              option.subtitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.black38,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _handleContinue() {
    final condition = SceneConditionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneConditionType.alarmTriggered,
      title: 'When Alarm Triggered',
      subtitle: _selectedAlarm,
      payload: {
        'alarmType': _selectedAlarm,
      },
    );

    Navigator.pop(context, condition);
  }
}

class _AlarmOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _AlarmOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}