import 'package:flutter/material.dart';

import 'account_security_screen.dart';
import 'additional_settings_screen.dart';
import 'app_appearance_screen.dart';
import 'data_analytics_screen.dart';
import 'help_support_screen.dart';
import 'home_management_screen.dart';
import 'linked_accounts_screen.dart';
import 'my_profile_screen.dart';
import 'notifications_screen.dart';
import 'voice_assistants_screen.dart';
import '../bottom_sheets/logout_sheet.dart';
import '../widgets/settings_list_tile.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/state/session_manager.dart';
import '../../data/user_api_service.dart';
import '../../data/models/user_profile_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _fullName = 'Andrew Ainsley';
  String _email = 'andrew.ainsley@yourdomain.com';
  String? _avatarUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final userId = SessionManager.currentUserId;
    if (userId != null) {
      final profile = await UserApiService.getCurrentUser(userId);
      if (profile != null && mounted) {
        setState(() {
          _fullName = profile.fullName;
          _email = profile.email;
          _avatarUrl = profile.avatarUrl;
          _isLoading = false;
        });
        return;
      }
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const pageBg = Colors.white;

    Widget sectionLabel(String title) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1, thickness: 0.8),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: false,
        toolbarHeight: 52,
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'My Home',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: const Color(0xFF111827),
                  ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: Color(0xFF111827),
            ),
          ],
        ),
        backgroundColor: pageBg,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.crop_square_rounded, size: 22, color: Color(0xFF111827)),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, size: 22, color: Color(0xFF111827)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Profile row
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyProfileScreen()),
              ),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundImage: _avatarUrl != null && _avatarUrl!.isNotEmpty
                          ? NetworkImage(_avatarUrl!) as ImageProvider
                          : const AssetImage('assets/images/avatars/andrew.jpg'),
                      backgroundColor: const Color(0xFFE5E7EB),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _isLoading 
                              ? const SizedBox(height: 18, width: 100, child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(
                            _fullName,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF111827),
                                  fontSize: 16,
                                ),
                          ),
                          const SizedBox(height: 2),
                          _isLoading
                              ? const SizedBox()
                              : Text(
                            _email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF9CA3AF),
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, size: 20, color: Color(0xFF9CA3AF)),
                  ],
                ),
              ),
            ),
          ),

          sectionLabel('General'),
          SettingsListTile(
            icon: Icons.home_outlined,
            title: 'Home Management',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeManagementScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.mic_none_rounded,
            title: 'Voice Assistants',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VoiceAssistantsScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.shield_outlined,
            title: 'Account & Security',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountSecurityScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.swap_vert_rounded,
            title: 'Linked Accounts',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LinkedAccountsScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.remove_red_eye_outlined,
            title: 'App Appearance',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppAppearanceScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.settings_outlined,
            title: 'Additional Settings',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdditionalSettingsScreen())),
            showDivider: false,
          ),

          sectionLabel('Support'),
          SettingsListTile(
            icon: Icons.show_chart_rounded,
            title: 'Data & Analytics',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DataAnalyticsScreen())),
            showDivider: true,
          ),
          SettingsListTile(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen())),
            showDivider: false,
          ),

          const SizedBox(height: 20),
          // Logout — flat row, no chevron
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                final confirmed = await showLogoutSheet(context);
                if (!confirmed) return;
                // ignore: use_build_context_synchronously
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  RouteNames.welcome,
                  (route) => false,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 24,
                      child: Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFE53935),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Logout',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: const Color(0xFFE53935),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
