import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class WindSpeedConditionScreen extends StatefulWidget {
  const WindSpeedConditionScreen({super.key});

  @override
  State<WindSpeedConditionScreen> createState() =>
      _WindSpeedConditionScreenState();
}

class _WindSpeedConditionScreenState extends State<WindSpeedConditionScreen> {
  String _location = 'New York City';
  String _operator = '>';
  double _speed = 45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wind Speed'),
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
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Location'),
                  subtitle: Text(_location),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickLocation,
                ),
                const SizedBox(height: 12),
                _buildOperatorSelector(),
                const SizedBox(height: 24),
                Text(
                  '${_speed.round()} m/s',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Slider(
                  value: _speed,
                  min: 0,
                  max: 62,
                  divisions: 62,
                  label: '${_speed.round()} m/s',
                  onChanged: (value) {
                    setState(() => _speed = value);
                  },
                ),
                Row(
                  children: const [
                    Text('0 m/s'),
                    Spacer(),
                    Text('62 m/s'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperatorSelector() {
    const operators = ['<', '=', '>'];

    return Row(
      children: operators.map((op) {
        final selected = _operator == op;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _operator = op),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  op,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _pickLocation() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final items = [
          'New York City',
          'Home',
          'Office',
          'Living Room',
        ];

        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              title: Text(items[index]),
              onTap: () => Navigator.pop(context, items[index]),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() => _location = result);
    }
  }

  void _handleContinue() {
    final condition = SceneConditionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneConditionType.windSpeed,
      title: 'Wind Speed: $_operator ${_speed.round()} m/s',
      subtitle: _location,
      payload: {
        'location': _location,
        'operator': _operator,
        'value': _speed.round(),
        'unit': 'm/s',
      },
    );

    Navigator.pop(context, condition);
  }
}