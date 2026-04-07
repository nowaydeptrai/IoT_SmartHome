import 'package:flutter/material.dart';

import '../bottom_sheets/invite_sent_sheet.dart';
import '../widgets/settings_card.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final TextEditingController _emailController = TextEditingController();
  String _role = 'Member';

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
            'Add Member',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: const _SegmentedTabBar(),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _EmailTab(
              emailController: _emailController,
              role: _role,
              onRoleChanged: (value) => setState(() => _role = value),
              onSend: () => _sendEmailInvite(context),
            ),
            _QrTab(
              code: 'F6Z9K4X7',
              role: _role,
              onRoleChanged: (value) => setState(() => _role = value),
              onShare: () => _shareQrInvite(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendEmailInvite(BuildContext context) async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    await showInviteSentSheet(context, email: email);
    if (!context.mounted) return;

    Navigator.pop<Map<String, dynamic>>(context, {
      'name': _nameFromEmail(email),
      'email': email,
      'role': _role,
    });
  }

  Future<void> _shareQrInvite(BuildContext context) async {
    const code = 'F6Z9K4X7';
    final email = 'invite+$code@yourdomain.com';

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _ShareSheet(
          code: code,
        );
      },
    );

    if (selected == null) return;
    if (!context.mounted) return;

    await showInviteSentSheet(context, email: email);
    if (!context.mounted) return;

    Navigator.pop<Map<String, dynamic>>(context, {
      'name': 'Invited Member',
      'email': email,
      'role': _role,
    });
  }
}

class _EmailTab extends StatelessWidget {
  final TextEditingController emailController;
  final String role;
  final ValueChanged<String> onRoleChanged;
  final VoidCallback onSend;

  const _EmailTab({
    required this.emailController,
    required this.role,
    required this.onRoleChanged,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        SettingsCard(
          child: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'Email address',
              filled: true,
              fillColor: const Color(0xFFF3F4F6),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SettingsCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Role',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _RoleChip(
                      label: 'Admin',
                      selected: role == 'Admin',
                      onTap: () => onRoleChanged('Admin'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RoleChip(
                      label: 'Member',
                      selected: role == 'Member',
                      onTap: () => onRoleChanged('Member'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onSend,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF246BFD),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            child: const Text('Send Invite'),
          ),
        ),
      ],
    );
  }
}

class _SegmentedTabBar extends StatefulWidget {
  const _SegmentedTabBar();

  @override
  State<_SegmentedTabBar> createState() => _SegmentedTabBarState();
}

class _SegmentedTabBarState extends State<_SegmentedTabBar> {
  TabController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = DefaultTabController.of(context);
    if (_controller == controller) return;

    _controller?.removeListener(_onControllerChanged);
    _controller = controller;
    _controller?.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final index = controller?.index ?? 0;

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Invite via Email',
              selected: index == 0,
              onTap: () => controller?.animateTo(0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentTab(
              label: 'Invite via QR Code',
              selected: index == 1,
              onTap: () => controller?.animateTo(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF246BFD) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black54,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _QrTab extends StatelessWidget {
  final String code;
  final String role;
  final ValueChanged<String> onRoleChanged;
  final VoidCallback onShare;

  const _QrTab({
    required this.code,
    required this.role,
    required this.onRoleChanged,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        SettingsCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/qr/invite_qr.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Invitation code',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                code,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SettingsCard(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Role',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _RoleChip(
                      label: 'Admin',
                      selected: role == 'Admin',
                      onTap: () => onRoleChanged('Admin'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RoleChip(
                      label: 'Member',
                      selected: role == 'Member',
                      onTap: () => onRoleChanged('Member'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onShare,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF246BFD),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            child: const Text('Share Invite'),
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF246BFD) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF246BFD) : const Color(0xFFE5E7EB),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ShareSheet extends StatelessWidget {
  final String code;

  const _ShareSheet({
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    final recentPeople = <Map<String, String?>>[
      {
        'name': 'Jenny Wilson',
        'avatar': 'assets/images/avatars/jenny.jpg',
      },
      {
        'name': 'Kristin Watson',
        'avatar': null,
      },
      {
        'name': 'Clinton Mcclure',
        'avatar': null,
      },
      {
        'name': 'Sarah Wilona',
        'avatar': 'assets/images/avatars/sarah.jpg',
      },
    ];

    final socialApps = <Map<String, String>>[
      {
        'name': 'WhatsApp',
        'icon': 'assets/images/social/whatsapp.png',
      },
      {
        'name': 'Facebook',
        'icon': 'assets/images/social/facebook.jpg',
      },
      {
        'name': 'Instagram',
        'icon': 'assets/images/social/instagram.webp',
      },
      {
        'name': 'Telegram',
        'icon': 'assets/images/social/telegram.png',
      },
      {
        'name': 'Twitter',
        'icon': 'assets/images/social/twitter.png',
      },
    ];

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                  'Share',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                  'Code: $code',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Recent people',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  scrollDirection: Axis.horizontal,
                  itemCount: recentPeople.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final person = recentPeople[index];
                    final name = person['name'] ?? '';
                    final avatar = person['avatar'];
                    return _ShareAvatarChip(
                      label: name,
                      avatarPath: avatar,
                      onTap: () => Navigator.pop(context, name),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Social media',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 104,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  scrollDirection: Axis.horizontal,
                  itemCount: socialApps.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final app = socialApps[index];
                    return _ShareAvatarChip(
                      label: app['name']!,
                      avatarPath: app['icon'],
                      onTap: () => Navigator.pop(context, app['name']),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareAvatarChip extends StatelessWidget {
  final String label;
  final String? avatarPath;
  final VoidCallback onTap;

  const _ShareAvatarChip({
    required this.label,
    required this.avatarPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initials = _initialsFromName(label);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE9EEF9),
            backgroundImage:
                avatarPath != null ? AssetImage(avatarPath!) : null,
            child: avatarPath == null
                ? Text(
                    initials,
                    style: const TextStyle(
                      color: Color(0xFF246BFD),
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 76,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsFromName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';

  final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';

  if (parts.length == 1) {
    final word = parts.first;
    return word.isEmpty ? '?' : word[0].toUpperCase();
  }

  final first = parts[0];
  final second = parts[1];
  final firstChar = first.isNotEmpty ? first[0].toUpperCase() : '';
  final secondChar = second.isNotEmpty ? second[0].toUpperCase() : '';
  final result = '$firstChar$secondChar';
  return result.isEmpty ? '?' : result;
}

String _nameFromEmail(String email) {
  final local = email.split('@').first;
  if (local.isEmpty) return 'New Member';
  final cleaned = local.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), ' ').trim();
  if (cleaned.isEmpty) return 'New Member';
  final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  final first = parts.isNotEmpty ? parts.first : 'New';
  final second = parts.length > 1 ? parts[1] : 'Member';
  return '${_cap(first)} ${_cap(second)}';
}

String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';

