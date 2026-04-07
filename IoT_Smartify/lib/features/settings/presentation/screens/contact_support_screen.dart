import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const <String>[
      'Customer Support',
      'Website',
      'WhatsApp',
      'Facebook',
      'Twitter',
      'Instagram',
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
          'Contact Support',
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
                    _ContactRow(title: items[i]),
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

class _ContactRow extends StatelessWidget {
  final String title;

  const _ContactRow({required this.title});

  @override
  Widget build(BuildContext context) {
    final Map<String, String> icons = <String, String>{
      'Customer Support': 'assets/images/social/support.png',
      'Website': 'assets/images/social/website.png',
      'WhatsApp': 'assets/images/social/whatsapp.png',
      'Facebook': 'assets/images/social/facebook.jpg',
      'Twitter': 'assets/images/social/twitter.png',
      'Instagram': 'assets/images/social/instagram.webp',
    };
    final iconPath = icons[title];

    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            if (iconPath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Image.asset(
                  iconPath,
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                ),
              )
            else
              const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFFE5E7EB),
                child: Icon(
                  Icons.support_agent,
                  size: 14,
                  color: Colors.black45,
                ),
              ),
            const SizedBox(width: 12),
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

