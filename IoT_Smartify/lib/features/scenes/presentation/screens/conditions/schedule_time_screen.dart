import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class ScheduleTimeScreen extends StatefulWidget {
  const ScheduleTimeScreen({super.key});

  @override
  State<ScheduleTimeScreen> createState() => _ScheduleTimeScreenState();
}

class _ScheduleTimeScreenState extends State<ScheduleTimeScreen> {
  int _hour = 21;
  int _minute = 45;
  String _repeat = 'Every Day';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Time'),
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
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.repeat_rounded),
                  title: const Text('Repeat'),
                  subtitle: Text(_repeat),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickRepeat,
                ),
                const SizedBox(height: 16),
                Text(
                  '${_hour.toString().padLeft(2, '0')} : ${_minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _NumberPickerCard(
                        title: 'Hour',
                        value: _hour,
                        min: 0,
                        max: 23,
                        onChanged: (value) => setState(() => _hour = value),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NumberPickerCard(
                        title: 'Minute',
                        value: _minute,
                        min: 0,
                        max: 59,
                        onChanged: (value) => setState(() => _minute = value),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRepeat() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final items = [
          'Every Day',
          'Weekdays',
          'Weekends',
          'Only Once',
        ];

        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) => ListTile(
              title: Text(items[index]),
              onTap: () => Navigator.pop(context, items[index]),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() => _repeat = result);
    }
  }

  void _handleContinue() {
    final title =
        'Schedule Time: ${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')} PM';

    final condition = SceneConditionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneConditionType.scheduleTime,
      title: title,
      subtitle: _repeat,
      payload: {
        'hour': _hour,
        'minute': _minute,
        'repeat': _repeat,
      },
    );

    Navigator.pop(context, condition);
  }
}

class _NumberPickerCard extends StatelessWidget {
  final String title;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _NumberPickerCard({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(title),
          const SizedBox(height: 10),
          Text(
            value.toString().padLeft(2, '0'),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: value > min ? () => onChanged(value - 1) : null,
                  child: const Text('-'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: value < max ? () => onChanged(value + 1) : null,
                  child: const Text('+'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}