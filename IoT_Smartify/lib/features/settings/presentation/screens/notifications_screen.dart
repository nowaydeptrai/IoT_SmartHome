import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Map<String, bool> _values = <String, bool>{
    'Device Status Alerts': true,
    'Energy Consumption Alerts': false,
    'Bill Reminders': true,
    'Automation Updates': true,
    'Device Maintenance Reminders': false,
    'Security Alerts': true,
    'Weather-Based Suggestions': false,
    'Community Updates': false,
    'Home Invitations': true,
    'User Access Alerts': true,
    'Customer Support Updates': false,
    'Feedback & Updates': true,
  };

  @override
  Widget build(BuildContext context) {
    final keys = _values.keys.toList(growable: false);
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4F6),
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        centerTitle: true,
        title: const Text(
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (int i = 0; i < keys.length; i++) ...[
                    _SwitchRow(
                      title: keys[i],
                      value: _values[keys[i]] ?? false,
                      onChanged: (v) => setState(() => _values[keys[i]] = v),
                    ),
                    if (i != keys.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF246BFD),
          ),
        ],
      ),
    );
  }
}

