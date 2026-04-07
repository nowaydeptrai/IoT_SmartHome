import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_task_type.dart';
import '../../../data/models/scene_task_model.dart';

class DelayActionScreen extends StatefulWidget {
  const DelayActionScreen({super.key});

  @override
  State<DelayActionScreen> createState() => _DelayActionScreenState();
}

class _DelayActionScreenState extends State<DelayActionScreen> {
  int _hours = 0;
  int _minutes = 15;
  int _seconds = 30;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delay the Action'),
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
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DelayPickerColumn(
                    title: 'Hours',
                    value: _hours,
                    min: 0,
                    max: 23,
                    onChanged: (value) => setState(() => _hours = value),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DelayPickerColumn(
                    title: 'Minutes',
                    value: _minutes,
                    min: 0,
                    max: 59,
                    onChanged: (value) => setState(() => _minutes = value),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DelayPickerColumn(
                    title: 'Seconds',
                    value: _seconds,
                    min: 0,
                    max: 59,
                    onChanged: (value) => setState(() => _seconds = value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleContinue() {
    final subtitle = _formatDuration(_hours, _minutes, _seconds);

    final task = SceneTaskModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneTaskType.delayAction,
      title: 'Delay the Action',
      subtitle: subtitle,
      payload: {
        'hours': _hours,
        'minutes': _minutes,
        'seconds': _seconds,
      },
    );

    Navigator.pop(context, task);
  }

  String _formatDuration(int h, int m, int s) {
    final parts = <String>[];
    if (h > 0) parts.add('$h h');
    if (m > 0) parts.add('$m mins');
    if (s > 0) parts.add('$s secs');
    if (parts.isEmpty) return '0 secs';
    return parts.join(' ');
  }
}

class _DelayPickerColumn extends StatelessWidget {
  final String title;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _DelayPickerColumn({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(title),
          const SizedBox(height: 8),
          Text(
            value.toString().padLeft(2, '0'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          IconButton(
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.keyboard_arrow_up_rounded),
          ),
          IconButton(
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
        ],
      ),
    );
  }
}