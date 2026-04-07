import 'package:flutter/material.dart';

import '../bottom_sheets/edit_home_name_sheet.dart';
import '../bottom_sheets/delete_home_sheet.dart';
import '../widgets/settings_card.dart';
import 'add_member_screen.dart';
import 'member_detail_screen.dart';
import 'room_management_screen.dart';

class HomeDetailScreen extends StatefulWidget {
  const HomeDetailScreen({super.key});

  @override
  State<HomeDetailScreen> createState() => _HomeDetailScreenState();
}

class _HomeDetailScreenState extends State<HomeDetailScreen> {
  String _homeName = 'My Home';
  final List<Map<String, dynamic>> _members = [
    {
      'name': 'Andrew Ainsley (You)',
      'email': 'andrew.ainsley@yourdomain.com',
      'role': 'Owner',
      'avatar': 'assets/images/avatars/andrew.jpg',
    },
    {
      'name': 'Jenny Wilson',
      'email': 'jenny.wilson@yourdomain.com',
      'role': 'Admin',
      'avatar': 'assets/images/avatars/jenny.jpg',
    },
    {
      'name': 'Robert Hawkins',
      'email': 'robert.hawkins@yourdomain.com',
      'role': 'Member',
      'avatar': 'assets/images/avatars/robert.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final items = <_KeyValueRowData>[
      _KeyValueRowData(
        title: 'Home Name',
        value: _homeName,
        onTap: () => _onHomeNameTap(context),
      ),
      _KeyValueRowData(
        title: 'Room Management',
        value: '6 Room(s)',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RoomManagementScreen(),
            ),
          );
        },
      ),
      _KeyValueRowData(
        title: 'Device Management',
        value: '37 Device(s)',
        onTap: () {},
      ),
      _KeyValueRowData(
        title: 'Location',
        value: '701 7th Ave...',
        onTap: () {},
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
        title: Text(
          _homeName,
          style: const TextStyle(fontWeight: FontWeight.w700),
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
            const SizedBox(height: 16),
            SettingsCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Home Members (${_members.length})',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _onAddMemberTap(context),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Color(0xFF246BFD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  for (int i = 0; i < _members.length; i++) ...[
                    _MemberRow(
                      data: _members[i],
                      onTap: () => _onMemberTap(context, _members[i]),
                    ),
                    if (i != _members.length - 1)
                      const Padding(
                        padding: EdgeInsets.only(left: 20),
                        child: Divider(height: 1),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _onDeleteHomeTap(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE53935),
                  side: const BorderSide(color: Color(0xFFE53935), width: 1.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                child: const Text('Delete Home'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDeleteHomeTap(BuildContext context) async {
    final confirmed = await showDeleteHomeSheet(
      context,
      homeName: _homeName,
    );
    if (!confirmed) return;
    if (!mounted) return;

    Navigator.pop<Map<String, dynamic>>(context, <String, dynamic>{
      'deleted': true,
      'homeName': _homeName,
    });
  }

  Future<void> _onHomeNameTap(BuildContext context) async {
    final result = await showEditHomeNameSheet(
      context,
      initialName: _homeName,
    );

    if (result != null && result.trim().isNotEmpty && result != _homeName) {
      setState(() {
        _homeName = result.trim();
      });
    }
  }

  Future<void> _onAddMemberTap(BuildContext context) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddMemberScreen(),
      ),
    );
    if (result == null) return;

    final email = (result['email'] as String?)?.trim();
    if (email == null || email.isEmpty) return;
    if (_members.any((m) => (m['email'] as String?)?.toLowerCase() == email.toLowerCase())) {
      return;
    }

    setState(() {
      _members.add(result);
    });
  }

  Future<void> _onMemberTap(BuildContext context, Map<String, dynamic> member) async {
    final removedEmail = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => MemberDetailScreen(member: member),
      ),
    );
    if (removedEmail == null || removedEmail.trim().isEmpty) return;

    setState(() {
      _members.removeWhere(
        (m) => (m['email'] as String?)?.toLowerCase() == removedEmail.toLowerCase(),
      );
    });
  }
}

class _KeyValueRowData {
  final String title;
  final String value;
  final VoidCallback onTap;

  const _KeyValueRowData({
    required this.title,
    required this.value,
    required this.onTap,
  });
}

class _KeyValueRow extends StatelessWidget {
  final _KeyValueRowData data;

  const _KeyValueRow({
    required this.data,
  });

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

class _MemberRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const _MemberRow({
    required this.data,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] as String?) ?? 'Member';
    final email = (data['email'] as String?) ?? '';
    final role = (data['role'] as String?) ?? 'Member';
    final initials = _initialsFromName(name);
    final avatarPath = data['avatar'] as String?;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFE9EEF9),
              backgroundImage: avatarPath != null ? AssetImage(avatarPath) : null,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  role,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Colors.black38,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _initialsFromName(String name) {
  final cleaned = name.replaceAll('(You)', '').trim();
  final parts = cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  final first = parts.isNotEmpty ? parts.first : '';
  final last = parts.length > 1 ? parts.last : '';
  final initials = '${first.isNotEmpty ? first[0] : ''}${last.isNotEmpty ? last[0] : ''}';
  return initials.isEmpty ? 'M' : initials.toUpperCase();
}

