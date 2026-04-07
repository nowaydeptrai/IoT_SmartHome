import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_task_type.dart';
import '../../../data/models/enums/smart_scene_type.dart';
import '../../../data/models/scene_task_model.dart';
import '../../../data/models/smart_scene_model.dart';
import '../../../state/smart_scenes_controller.dart';

class SelectSmartSceneScreen extends StatefulWidget {
  final SmartScenesController controller;

  const SelectSmartSceneScreen({
    super.key,
    required this.controller,
  });

  @override
  State<SelectSmartSceneScreen> createState() => _SelectSmartSceneScreenState();
}

class _SelectSmartSceneScreenState extends State<SelectSmartSceneScreen> {
  int _tabIndex = 0; // 0 automation, 1 tap-to-run
  String? _selectedSceneId;

  SmartSceneType get _currentType =>
      _tabIndex == 0 ? SmartSceneType.automation : SmartSceneType.tapToRun;

  List<SmartSceneModel> get _currentScenes {
    final state = widget.controller.state;
    return _currentType == SmartSceneType.automation
        ? state.automationScenes
        : state.tapToRunScenes;
  }

  @override
  void initState() {
    super.initState();
    final scenes = _currentScenes;
    if (scenes.isNotEmpty) {
      _selectedSceneId = scenes.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenes = _currentScenes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Smart Scene'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: scenes.isEmpty ? null : _handleConfirm,
          child: const Text('OK'),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSegmentedTabs(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: scenes.isEmpty
                ? const _EmptyState()
                : _tabIndex == 0
                ? _buildAutomationList(scenes)
                : _buildTapToRunList(scenes),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Automation',
              selected: _tabIndex == 0,
              onTap: () {
                setState(() {
                  _tabIndex = 0;
                  final scenes = _currentScenes;
                  _selectedSceneId = scenes.isNotEmpty ? scenes.first.id : null;
                });
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _SegmentTab(
              label: 'Tap-to-Run',
              selected: _tabIndex == 1,
              onTap: () {
                setState(() {
                  _tabIndex = 1;
                  final scenes = _currentScenes;
                  _selectedSceneId = scenes.isNotEmpty ? scenes.first.id : null;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutomationList(List<SmartSceneModel> scenes) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: scenes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final scene = scenes[index];
        final selected = _selectedSceneId == scene.id;

        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            title: Text(scene.name),
            subtitle: const Text('Automation: Enable'),
            trailing: Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.black45,
            ),
            onTap: () {
              setState(() => _selectedSceneId = scene.id);
            },
          ),
        );
      },
    );
  }

  Widget _buildTapToRunList(List<SmartSceneModel> scenes) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: scenes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final scene = scenes[index];
        final selected = _selectedSceneId == scene.id;
        final color = _colorFromHex(scene.style?.colorHex ?? '#2596E8');

        return Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _selectedSceneId = scene.id);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      scene.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleConfirm() {
    final scenes = _currentScenes;
    if (scenes.isEmpty) return;

    final scene = scenes.firstWhere(
          (e) => e.id == _selectedSceneId,
      orElse: () => scenes.first,
    );

    final task = SceneTaskModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneTaskType.selectSmartScene,
      title: scene.name,
      subtitle: scene.type == SmartSceneType.automation
          ? 'Automation: Enable'
          : 'Tap-to-Run: Run',
      payload: {
        'targetSceneId': scene.id,
        'targetSceneName': scene.name,
        'targetSceneType':
        scene.type == SmartSceneType.automation ? 'automation' : 'tapToRun',
        'action':
        scene.type == SmartSceneType.automation ? 'enable' : 'run',
      },
    );

    Navigator.pop(context, task);
  }

  Color _colorFromHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final buffer = StringBuffer();
    if (cleaned.length == 6) buffer.write('FF');
    buffer.write(cleaned);
    return Color(int.parse(buffer.toString(), radix: 16));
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
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No smart scenes available.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}