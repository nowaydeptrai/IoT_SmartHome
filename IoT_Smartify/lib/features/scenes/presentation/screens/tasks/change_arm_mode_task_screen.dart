import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_task_type.dart';
import '../../../data/models/scene_task_model.dart';

class ChangeArmModeTaskScreen extends StatefulWidget {
  const ChangeArmModeTaskScreen({super.key});

  @override
  State<ChangeArmModeTaskScreen> createState() =>
      _ChangeArmModeTaskScreenState();
}

class _ChangeArmModeTaskScreenState extends State<ChangeArmModeTaskScreen> {
  String _selectedMode = 'Arm Away';

  final List<_ArmModeOption> _options = const [
    _ArmModeOption(
      title: 'Disarmed',
      subtitle: 'Disable arm mode',
      icon: Icons.shield_outlined,
    ),
    _ArmModeOption(
      title: 'Arm Stay',
      subtitle: 'Protect while staying home',
      icon: Icons.home_outlined,
    ),
    _ArmModeOption(
      title: 'Arm Away',
      subtitle: 'Full protection when away',
      icon: Icons.logout_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change Arm Mode'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _handleContinue,
          child: const Text('Continue'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _options.map((option) {
          final selected = option.title == _selectedMode;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() => _selectedMode = option.title);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: selected
                        ? Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.06)
                        : Colors.white,
                    border: Border.all(
                      color: selected
                          ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.28)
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
                            ? Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.12)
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
    final task = SceneTaskModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneTaskType.changeArmMode,
      title: 'Change Arm Mode',
      subtitle: _selectedMode,
      payload: {
        'mode': _selectedMode,
      },
    );

    Navigator.pop(context, task);
  }
}

class _ArmModeOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ArmModeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}