import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';

class LinkedAccountsScreen extends StatefulWidget {
  const LinkedAccountsScreen({super.key});

  @override
  State<LinkedAccountsScreen> createState() => _LinkedAccountsScreenState();
}

class _LinkedAccountsScreenState extends State<LinkedAccountsScreen> {
  final Map<String, bool> _connected = <String, bool>{
    'Google': true,
    'Apple': true,
    'Facebook': false,
    'Twitter': false,
  };

  @override
  Widget build(BuildContext context) {
    final items = _connected.keys.toList(growable: false);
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
          'Linked Accounts',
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
                  for (int i = 0; i < items.length; i++) ...[
                    _AccountRow(
                      name: items[i],
                      connected: _connected[items[i]] ?? false,
                      onConnectTap: () {
                        final connected = _connected[items[i]] ?? false;
                        if (connected) return;
                        setState(() => _connected[items[i]] = true);
                      },
                    ),
                    if (i != items.length - 1)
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

class _AccountRow extends StatelessWidget {
  final String name;
  final bool connected;
  final VoidCallback onConnectTap;

  const _AccountRow({
    required this.name,
    required this.connected,
    required this.onConnectTap,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, String> iconAssets = <String, String>{
      'Google': 'assets/images/social/google.png',
      'Apple': 'assets/images/social/apple.png',
      'Facebook': 'assets/images/social/facebook.jpg',
      'Twitter': 'assets/images/social/twitter.png',
    };
    final iconPath = iconAssets[name];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
      child: Row(
        children: [
          if (iconPath != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  iconPath,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFE5E7EB),
                child: Icon(
                  Icons.link,
                  size: 14,
                  color: Colors.black45,
                ),
              ),
            ),
          Expanded(
            child: Text(
              name,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
            ),
          ),
          if (connected)
            Text(
              'Connected',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF246BFD),
                    fontWeight: FontWeight.w800,
                  ),
            )
          else
            SizedBox(
              height: 34,
              child: OutlinedButton(
                onPressed: onConnectTap,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF246BFD),
                  side: const BorderSide(color: Color(0xFF246BFD), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                child: const Text('Connect'),
              ),
            ),
        ],
      ),
    );
  }
}


