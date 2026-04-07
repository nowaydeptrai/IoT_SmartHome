import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class TemperatureConditionScreen extends StatefulWidget {
  const TemperatureConditionScreen({super.key});

  @override
  State<TemperatureConditionScreen> createState() =>
      _TemperatureConditionScreenState();
}

class _TemperatureConditionScreenState
    extends State<TemperatureConditionScreen> {
  String _location = 'New York City';
  String _operator = '>';
  double _temperature = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Temperature'),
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
                  '${_temperature.round()}°C',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 20),
                Slider(
                  value: _temperature,
                  min: -50,
                  max: 50,
                  divisions: 100,
                  label: '${_temperature.round()}°C',
                  onChanged: (value) {
                    setState(() => _temperature = value);
                  },
                ),
                Row(
                  children: const [
                    Text('-50°C'),
                    Spacer(),
                    Text('50°C'),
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
        final locations = [
          'New York City',
          'Living Room',
          'Home',
          'Office',
        ];

        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: locations.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final item = locations[index];
              return ListTile(
                title: Text(item),
                onTap: () => Navigator.pop(context, item),
              );
            },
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
      type: SceneConditionType.weatherTemperature,
      title: 'Temperature: $_operator ${_temperature.round()}°C',
      subtitle: _location,
      payload: {
        'location': _location,
        'operator': _operator,
        'value': _temperature.round(),
        'unit': 'celsius',
      },
    );

    Navigator.pop(context, condition);
  }
}