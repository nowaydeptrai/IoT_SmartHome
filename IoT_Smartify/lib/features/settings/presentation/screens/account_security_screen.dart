import 'package:flutter/material.dart';

import '../widgets/settings_card.dart';

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  bool _biometric = true;
  bool _faceId = false;
  bool _smsAuth = true;
  bool _googleAuth = false;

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
          'Account & Security',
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
                  _SwitchRow(
                    title: 'Biometric ID',
                    value: _biometric,
                    onChanged: (v) => setState(() => _biometric = v),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _SwitchRow(
                    title: 'Face ID',
                    value: _faceId,
                    onChanged: (v) => setState(() => _faceId = v),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _SwitchRow(
                    title: 'SMS Authenticator',
                    value: _smsAuth,
                    onChanged: (v) => setState(() => _smsAuth = v),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _SwitchRow(
                    title: 'Google Authenticator',
                    value: _googleAuth,
                    onChanged: (v) => setState(() => _googleAuth = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: const [
                  _ChevronRow(title: 'Change Password'),
                  Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _ChevronRow(
                    title: 'Device Management',
                    subtitle: 'Manage devices that have access to your account.',
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _ChevronRow(
                    title: 'Deactivate Account',
                    subtitle: 'Temporarily disable your account.',
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 20),
                    child: Divider(height: 1),
                  ),
                  _ChevronRow(
                    title: 'Delete Account',
                    subtitle: 'Permanently remove your account and all data.',
                    isDestructive: true,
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

class _ChevronRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isDestructive;

  const _ChevronRow({
    required this.title,
    this.subtitle,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDestructive ? const Color(0xFFE53935) : Colors.black87;
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
        child: Row(
          crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                            height: 1.3,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 20, color: Colors.black38),
          ],
        ),
      ),
    );
  }
}

