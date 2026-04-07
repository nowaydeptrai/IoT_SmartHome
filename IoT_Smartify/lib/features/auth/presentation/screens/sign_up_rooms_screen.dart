import 'package:flutter/material.dart';

import '../../../../app/routes/route_names.dart';
import '../models/auth_demo_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_progress_header.dart';
import '../widgets/auth_secondary_button.dart';
import '../widgets/room_select_tile.dart';
import '../widgets/auth_style.dart';

class SignUpRoomsScreen extends StatefulWidget {
  const SignUpRoomsScreen({super.key});

  @override
  State<SignUpRoomsScreen> createState() => _SignUpRoomsScreenState();
}

class _SignUpRoomsScreenState extends State<SignUpRoomsScreen> {
  static const _defaults = [
    'Living Room',
    'Bedroom',
    'Bathroom',
    'Kitchen',
    'Dining Room',
    'Backyard',
  ];

  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {..._defaults};
  }

  void _toggle(String room) {
    setState(() {
      if (_selected.contains(room)) {
        _selected.remove(room);
      } else {
        _selected.add(room);
      }
    });
  }

  void _goNext({required bool skipped}) {
    final incoming = (ModalRoute.of(context)?.settings.arguments is AuthDemoState)
        ? (ModalRoute.of(context)!.settings.arguments as AuthDemoState)
        : const AuthDemoState();
    final next = skipped ? incoming : incoming.copyWith(selectedRooms: _selected.toList()..sort());
    Navigator.of(context)
        .pushReplacementNamed(RouteNames.signUpLocationPermission, arguments: next);
  }

  @override
  Widget build(BuildContext context) {
    final primary = AuthStyle.primary(context);
    final tiles = <_RoomTile>[
      const _RoomTile('Living Room', Icons.weekend_outlined),
      const _RoomTile('Bedroom', Icons.bed_outlined),
      const _RoomTile('Bathroom', Icons.bathtub_outlined),
      const _RoomTile('Kitchen', Icons.kitchen_outlined),
      const _RoomTile('Dining Room', Icons.dining_outlined),
      const _RoomTile('Backyard', Icons.yard_outlined),
      const _RoomTile('Study Room', Icons.menu_book_outlined),
    ];

    return Scaffold(
      backgroundColor: AuthStyle.pageBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthProgressHeader(currentStep: 3, totalSteps: 4),
                  const SizedBox(height: 18),
                  RichText(
                    text: TextSpan(
                      style: AuthStyle.title(context),
                      children: [
                        const TextSpan(text: 'Add '),
                        TextSpan(
                          text: 'Rooms',
                          style: AuthStyle.title(context).copyWith(color: primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select the rooms in your home. You can change this later.',
                    style: AuthStyle.subtitle(context),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  padding: const EdgeInsets.only(bottom: 110),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.22,
                  ),
                  itemCount: tiles.length + 1,
                  itemBuilder: (context, i) {
                    if (i == tiles.length) {
                      return const _AddRoomTile();
                    }
                    final t = tiles[i];
                    return RoomSelectTile(
                      label: t.label,
                      icon: t.icon,
                      selected: _selected.contains(t.label),
                      onTap: () => _toggle(t.label),
                    );
                  },
                ),
              ),
            ),
            // Bottom fixed-ish action bar (prevents overlap/overflow)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              decoration: BoxDecoration(
                color: AuthStyle.pageBackground,
                border: Border(top: BorderSide(color: AuthStyle.subtleBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AuthSecondaryButton(
                      label: 'Skip',
                      onPressed: () => _goNext(skipped: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AuthPrimaryButton(
                      label: 'Continue',
                      onPressed: () => _goNext(skipped: false),
                    ),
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

class _RoomTile {
  final String label;
  final IconData icon;
  const _RoomTile(this.label, this.icon);
}

class _AddRoomTile extends StatelessWidget {
  const _AddRoomTile();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          color: AuthStyle.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AuthStyle.subtleBorder),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_circle_outline,
                  size: 28, color: AuthStyle.mutedText.withValues(alpha: 0.9)),
              const SizedBox(height: 8),
              const Text(
                'Add Room',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

