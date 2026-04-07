import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class LeaveLocationScreen extends StatefulWidget {
  const LeaveLocationScreen({super.key});

  @override
  State<LeaveLocationScreen> createState() => _LeaveLocationScreenState();
}

class _LeaveLocationScreenState extends State<LeaveLocationScreen> {
  String _address = '701 7th Ave, New York, 10036, USA';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _handleConfirm,
          child: const Text('Confirm'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _LeaveMapCard(),
          const SizedBox(height: 18),
          Text(
            'Address Details',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Material(
            color: Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pickAddress,
              child: ListTile(
                title: Text(_address),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAddress() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final items = [
          '701 7th Ave, New York, 10036, USA',
          '15 Broadway, New York, 10007, USA',
          '88 Madison Ave, New York, 10016, USA',
          '221B Baker Street, London, UK',
        ];

        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) => ListTile(
              title: Text(items[index]),
              onTap: () => Navigator.pop(context, items[index]),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() => _address = result);
    }
  }

  void _handleConfirm() {
    final condition = SceneConditionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: SceneConditionType.locationLeave,
      title: 'Leave',
      subtitle: _address,
      payload: {
        'mode': 'leave',
        'address': _address,
      },
    );

    Navigator.pop(context, condition);
  }
}

class _LeaveMapCard extends StatelessWidget {
  const _LeaveMapCard();

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFFFF6B57);

    return Container(
      height: 340,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFFF3F4F7),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: CustomPaint(
                painter: _LeaveMapPainter(),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.08, 0.05),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.85),
                  width: 3,
                ),
                color: accentColor.withValues(alpha: 0.08),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0.08, 0.02),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.logout_rounded,
                color: accentColor,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFFE0E3E8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final minorRoadPaint = Paint()
      ..color = const Color(0xFFE8EBEF)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    final paths = [
      [Offset(0, size.height * .15), Offset(size.width, size.height * .22)],
      [Offset(0, size.height * .48), Offset(size.width, size.height * .42)],
      [Offset(size.width * .15, 0), Offset(size.width * .25, size.height)],
      [Offset(size.width * .62, 0), Offset(size.width * .72, size.height)],
    ];

    for (final pathPoints in paths) {
      canvas.drawLine(pathPoints[0], pathPoints[1], roadPaint);
    }

    for (double y = 40; y < size.height; y += 48) {
      canvas.drawLine(
        Offset(20, y),
        Offset(size.width - 20, y + 12),
        minorRoadPaint,
      );
    }

    for (double x = 35; x < size.width; x += 55) {
      canvas.drawLine(
        Offset(x, 20),
        Offset(x + 15, size.height - 20),
        minorRoadPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}