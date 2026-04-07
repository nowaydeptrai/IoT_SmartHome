import 'package:flutter/material.dart';

import '../widgets/outline_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/settings_card.dart';
import 'create_home_screen.dart';
import 'home_detail_screen.dart';
import 'join_home_scan_screen.dart';

class HomeManagementScreen extends StatefulWidget {
  const HomeManagementScreen({super.key});

  @override
  State<HomeManagementScreen> createState() => _HomeManagementScreenState();
}

class _HomeManagementScreenState extends State<HomeManagementScreen> {
  final List<String> _homes = [
    'My Home',
    'My Apartment',
    'My Office',
    "My Parents' House",
    'My Garden',
  ];

  @override
  Widget build(BuildContext context) {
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
          'Home Management',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < _homes.length; i++) ...[
                    _HomeRow(
                      title: _homes[i],
                      onTap: _homes[i] == 'My Home'
                          ? () => _onHomeTap(context, _homes[i])
                          : () {},
                    ),
                    if (i != _homes.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Create a Home',
              onTap: () => _onCreateHomeTap(context),
            ),
            const SizedBox(height: 12),
            OutlineButton(
              text: 'Join a Home',
              onTap: () => _onJoinHomeTap(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onHomeTap(BuildContext context, String homeName) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeDetailScreen(),
      ),
    );

    final deleted = result?['deleted'] == true;
    final deletedName = (result?['homeName'] as String?)?.trim();
    if (!deleted) return;

    final targetName = (deletedName == null || deletedName.isEmpty) ? homeName : deletedName;
    setState(() {
      _homes.removeWhere(
        (h) => h.toLowerCase() == targetName.toLowerCase(),
      );
    });
  }

  Future<void> _onCreateHomeTap(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateHomeScreen(),
      ),
    );
    final name = (result?['name'] as String?)?.trim();
    if (name == null || name.isEmpty) return;

    final lower = name.toLowerCase();
    if (_homes.any((h) => h.toLowerCase() == lower)) return;

    setState(() {
      _homes.add(name);
    });
  }

  Future<void> _onJoinHomeTap(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const JoinHomeScanScreen(),
      ),
    );
    final name = (result?['name'] as String?)?.trim();
    if (name == null || name.isEmpty) return;

    final lower = name.toLowerCase();
    if (_homes.any((h) => h.toLowerCase() == lower)) return;

    setState(() {
      _homes.add(name);
    });
  }
}

class _HomeRow extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _HomeRow({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}

