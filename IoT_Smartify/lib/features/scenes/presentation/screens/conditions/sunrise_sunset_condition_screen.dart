import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class SunriseSunsetConditionScreen extends StatefulWidget {
  const SunriseSunsetConditionScreen({super.key});

  @override
  State<SunriseSunsetConditionScreen> createState() =>
      _SunriseSunsetConditionScreenState();
}

class _SunriseSunsetConditionScreenState
    extends State<SunriseSunsetConditionScreen> {
  String _location = 'New York City';
  String _selectedValue = 'Sunset';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sunrise / Sunset'),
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
                const Divider(height: 24),
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: 'Sunset',
                  groupValue: _selectedValue,
                  title: const Text('Sunset'),
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedValue = value);
                  },
                ),
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: 'Sunrise',
                  groupValue: _selectedValue,
                  title: const Text('Sunrise'),
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedValue = value);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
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
      type: SceneConditionType.sunriseSunset,
      title: _selectedValue,
      subtitle: _location,
      payload: {
        'location': _location,
        'value': _selectedValue.toLowerCase(),
      },
    );

    Navigator.pop(context, condition);
  }
}