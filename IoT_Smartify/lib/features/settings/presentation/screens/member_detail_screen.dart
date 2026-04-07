import 'package:flutter/material.dart';

import '../bottom_sheets/remove_member_sheet.dart';
import '../bottom_sheets/success_sheet.dart';
import '../widgets/settings_card.dart';

class MemberDetailScreen extends StatelessWidget {
  final Map<String, dynamic> member;

  const MemberDetailScreen({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    final name = (member['name'] as String?) ?? 'Member';
    final email = (member['email'] as String?) ?? '';
    final role = (member['role'] as String?) ?? 'Member';
    final initials = _initialsFromName(name);
     final avatarPath = member['avatar'] as String?;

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
          'Home Member',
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              SettingsCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: const Color(0xFFE9EEF9),
                      backgroundImage:
                          avatarPath != null ? AssetImage(avatarPath) : null,
                      child: avatarPath == null
                          ? Text(
                              initials,
                              style: const TextStyle(
                                color: Color(0xFF246BFD),
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black54,
                          ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    InkWell(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Role',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                              ),
                            ),
                            Text(
                              role,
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
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 56,
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _onRemoveMemberTap(context, name, email),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                    side: const BorderSide(color: Color(0xFFE53935), width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  child: const Text('Remove Member'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onRemoveMemberTap(
    BuildContext context,
    String memberName,
    String memberEmail,
  ) async {
    final confirmed = await showRemoveMemberSheet(
      context,
      memberName: memberName,
    );
    if (!confirmed) return;

    await showSuccessSheet(
      context,
      message: '"$memberName" has been removed!',
    );

    Navigator.pop(context, memberEmail);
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

