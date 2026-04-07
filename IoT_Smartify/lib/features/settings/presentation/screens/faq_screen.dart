import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _categories = const ['General', 'Account', 'Services', 'Home'];
  String _selectedCategory = 'General';

  late final List<_FaqItem> _items = <_FaqItem>[
    _FaqItem(
      category: 'General',
      question: 'What is Smartify?',
      answer:
          'Smartify is a smart home app that helps you control devices, monitor usage, and automate routines—'
          'all from one place.',
    ),
    _FaqItem(
      category: 'Home',
      question: 'How do I add a new device?',
      answer:
          'Go to your home, open Device Management, then follow the on-screen steps to pair your device. '
          'Make sure the device is powered on and in pairing mode.',
    ),
    _FaqItem(
      category: 'Services',
      question: 'How do I create an automation?',
      answer:
          'Open Automations, tap Create, choose a trigger (time, sensor, location), then select actions '
          'for the devices you want to control.',
    ),
    _FaqItem(
      category: 'Services',
      question: "What's the Tap-to-Run feature?",
      answer:
          'Tap-to-Run lets you execute a preset set of actions instantly—like turning off all lights and '
          'locking doors with one tap.',
    ),
    _FaqItem(
      category: 'General',
      question: 'Can I use Smartify offline?',
      answer:
          'Some features may be limited without an internet connection. Local device control can work on '
          'supported setups, while remote access typically requires internet.',
    ),
    _FaqItem(
      category: 'Account',
      question: 'How can I reset my password?',
      answer:
          'Go to Account & Security, then select Change Password. If you forgot your password, use the '
          'sign-in recovery option to reset it.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FaqItem> get _filteredItems {
    final q = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      if (item.category != _selectedCategory) return false;
      if (q.isEmpty) return true;
      return item.question.toLowerCase().contains(q) || item.answer.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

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
          'FAQ',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final selected = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    selectedColor: const Color(0xFFE9EEF9),
                    labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: selected ? const Color(0xFF246BFD) : Colors.black87,
                        ),
                    side: BorderSide(
                      color: selected ? const Color(0xFF246BFD) : Colors.black12,
                      width: 1,
                    ),
                    backgroundColor: Colors.white,
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (int i = 0; i < filtered.length; i++) ...[
                    _FaqExpansionTile(item: filtered[i]),
                    if (i != filtered.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Divider(height: 1),
                      ),
                  ],
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                      child: Text(
                        'No results found.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
                            ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqItem {
  final String category;
  final String question;
  final String answer;

  const _FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}

class _FaqExpansionTile extends StatelessWidget {
  final _FaqItem item;

  const _FaqExpansionTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Text(
          item.question,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
        ),
        trailing: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black45),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              item.answer,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                    height: 1.4,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

