import 'package:flutter/material.dart';

import '../../data/models/scene_log_model.dart';
import '../../state/smart_scenes_controller.dart';

class LogsScreen extends StatelessWidget {
  final SmartScenesController controller;

  const LogsScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final logs = [...controller.state.logs]
      ..sort((a, b) => b.executedAt.compareTo(a.executedAt));

    final grouped = <String, List<SceneLogModel>>{};
    for (final log in logs) {
      final key = _groupKey(log.executedAt);
      grouped.putIfAbsent(key, () => []).add(log);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Logs'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: grouped.entries.map((entry) {
          return _LogsDaySection(
            title: entry.key,
            logs: entry.value,
          );
        }).toList(),
      ),
    );
  }

  String _groupKey(DateTime date) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${date.day} ${months[date.month]}, ${date.year}';
  }
}

class _LogsDaySection extends StatelessWidget {
  final String title;
  final List<SceneLogModel> logs;

  const _LogsDaySection({
    required this.title,
    required this.logs,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(
                color: Colors.black.withValues(alpha: 0.03),
              ),
            ),
            child: Column(
              children: List.generate(logs.length, (index) {
                final log = logs[index];
                final isLast = index == logs.length - 1;

                return _SceneLogTile(
                  log: log,
                  showBottomLine: !isLast,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _SceneLogTile extends StatelessWidget {
  final SceneLogModel log;
  final bool showBottomLine;

  const _SceneLogTile({
    required this.log,
    required this.showBottomLine,
  });

  @override
  Widget build(BuildContext context) {
    final time =
        '${log.executedAt.hour.toString().padLeft(2, '0')}:${log.executedAt.minute.toString().padLeft(2, '0')}';

    final iconColor = log.success ? const Color(0xFF3B82F6) : const Color(0xFFFF5A5F);
    final statusColor = log.success ? Colors.black54 : const Color(0xFFCC4B50);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: iconColor,
                  ),
                  child: Icon(
                    log.success ? Icons.check_rounded : Icons.priority_high_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                ),
                if (showBottomLine)
                  Container(
                    width: 2,
                    height: 44,
                    margin: const EdgeInsets.only(top: 6),
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showBottomLine ? 18 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.sceneName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$time · ${log.statusText}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}