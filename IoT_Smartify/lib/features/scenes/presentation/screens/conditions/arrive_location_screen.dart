import 'package:flutter/material.dart';

import '../../../data/models/enums/scene_condition_type.dart';
import '../../../data/models/scene_condition_model.dart';

class ArriveLocationScreen extends StatefulWidget {
  const ArriveLocationScreen({super.key});

  @override
  State<ArriveLocationScreen> createState() => _ArriveLocationScreenState();
}

class _ArriveLocationScreenState extends State<ArriveLocationScreen> {
  String _address = '701 7th Ave, New York, 10036, USA';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arrive at'),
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
          _FakeMapCard(
            accentColor: const Color(0xFF4A63F3),
            pinIcon: Icons.person_pin_circle_rounded,
          ),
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
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) => ListTile(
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
      type: SceneConditionType.locationArrive,
      title: 'Arrive at',
      subtitle: _address,
      payload: {
        'mode': 'arrive',
        'address': _address,
      },
    );

    Navigator.pop(context, condition);
  }
}

class _FakeMapCard extends StatelessWidget {
  final Color accentColor;
  final IconData pinIcon;

  const _FakeMapCard({
    required this.accentColor,
    required this.pinIcon,
  });

  @override
  Widget build(BuildContext context) {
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
                painter: _MapPainter(),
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
                pinIcon,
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

class _MapPainter extends CustomPainter {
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

    for (final p in paths) {
      canvas.drawLine(p[0], p[1], roadPaint);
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