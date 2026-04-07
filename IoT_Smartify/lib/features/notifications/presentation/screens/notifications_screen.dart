import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class AppNotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final String section;
  final String type;
  final bool unread;
  final String category;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.section,
    required this.type,
    required this.unread,
    required this.category,
  });
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _tabIndex = 0;

  final List<AppNotificationItem> _allNotifications = const [
    AppNotificationItem(
      id: 'n1',
      title: 'Account Security Alert 🔒',
      message:
      'We\'ve noticed some unusual activity on your account. Please review your recent logins and update your password if necessary.',
      time: '09:41 AM',
      section: 'Today',
      type: 'security',
      unread: true,
      category: 'general',
    ),
    AppNotificationItem(
      id: 'n2',
      title: 'System Update Available 📺',
      message:
      'A new system update is ready for installation. It includes performance improvements and bug fixes.',
      time: '08:46 AM',
      section: 'Today',
      type: 'system',
      unread: true,
      category: 'general',
    ),
    AppNotificationItem(
      id: 'n3',
      title: 'Password Reset Successful ✅',
      message:
      'Your password has been successfully reset. If you didn\'t request this change, please contact support immediately.',
      time: '20:30 PM',
      section: 'Yesterday',
      type: 'security',
      unread: false,
      category: 'general',
    ),
    AppNotificationItem(
      id: 'n4',
      title: 'Exciting New Feature 🆕',
      message:
      'We\'ve just launched a new feature that will enhance your user experience. Check it out now!',
      time: '16:29 PM',
      section: 'Yesterday',
      type: 'feature',
      unread: false,
      category: 'general',
    ),
    AppNotificationItem(
      id: 'n5',
      title: 'Smart Lamp Turned On',
      message: 'Living Room Smart Lamp was turned on at 07:15 PM.',
      time: '07:16 PM',
      section: 'Today',
      type: 'device',
      unread: true,
      category: 'smart_home',
    ),
    AppNotificationItem(
      id: 'n6',
      title: 'Stereo Speaker Connected',
      message: 'Stereo Speaker successfully connected via Bluetooth.',
      time: '06:55 PM',
      section: 'Today',
      type: 'device',
      unread: false,
      category: 'smart_home',
    ),
    AppNotificationItem(
      id: 'n7',
      title: 'Air Conditioner Scheduled',
      message: 'Air Conditioner will turn on automatically at 09:00 PM.',
      time: '05:20 PM',
      section: 'Yesterday',
      type: 'schedule',
      unread: false,
      category: 'smart_home',
    ),
  ];

  IconData _iconForType(String type) {
    switch (type) {
      case 'security':
        return Icons.shield_outlined;
      case 'system':
        return Icons.info_outline;
      case 'feature':
        return Icons.star_border_rounded;
      case 'device':
        return Icons.devices_other_outlined;
      case 'schedule':
        return Icons.schedule_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  List<AppNotificationItem> get _filteredNotifications {
    final category = _tabIndex == 0 ? 'general' : 'smart_home';
    return _allNotifications.where((e) => e.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<AppNotificationItem>>{};
    for (final item in _filteredNotifications) {
      grouped.putIfAbsent(item.section, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Notification',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabButton('General', 0),
                  ),
                  Expanded(
                    child: _tabButton('Smart Home', 1),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: grouped.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...entry.value.map(_notificationTile),
                    const SizedBox(height: 20),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String text, int index) {
    final selected = _tabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _tabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _notificationTile(AppNotificationItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
            child: Icon(
              _iconForType(item.type),
              size: 22,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.chevron_right,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}