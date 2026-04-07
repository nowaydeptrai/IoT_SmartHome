import 'package:flutter/material.dart';

import '../bottom_sheets/choose_theme_sheet.dart';
import '../widgets/settings_card.dart';
import 'app_language_screen.dart';

class AppAppearanceScreen extends StatefulWidget {
  const AppAppearanceScreen({super.key});

  @override
  State<AppAppearanceScreen> createState() => _AppAppearanceScreenState();
}

class _AppAppearanceScreenState extends State<AppAppearanceScreen> {
  String _theme = 'Light';
  String _language = 'English (US)';

  Future<void> _onThemeTap() async {
    final selected = await showChooseThemeSheet(
      context,
      currentTheme: _theme,
    );
    if (selected == null || selected == _theme) return;
    if (!mounted) return;
    setState(() => _theme = selected);
  }

  Future<void> _onLanguageTap() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => AppLanguageScreen(currentLanguage: _language),
      ),
    );
    if (selected == null || selected == _language) return;
    if (!mounted) return;
    setState(() => _language = selected);
  }

  @override
  Widget build(BuildContext context) {
    final items = <_KeyValueRowData>[
      _KeyValueRowData(
        title: 'Theme',
        value: _theme,
        onTap: _onThemeTap,
      ),
      _KeyValueRowData(
        title: 'App Language',
        value: _language,
        onTap: _onLanguageTap,
      ),
    ];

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
          'App Appearance',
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
                    _KeyValueRow(data: items[i]),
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

class _KeyValueRowData {
  final String title;
  final String value;
  final Future<void> Function() onTap;

  const _KeyValueRowData({
    required this.title,
    required this.value,
    required this.onTap,
  });
}

class _KeyValueRow extends StatelessWidget {
  final _KeyValueRowData data;

  const _KeyValueRow({required this.data});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                data.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
              ),
            ),
            Text(
              data.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 8),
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

