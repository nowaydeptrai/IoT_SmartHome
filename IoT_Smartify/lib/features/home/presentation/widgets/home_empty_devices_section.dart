import 'package:flutter/material.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../app/routes/route_names.dart';

class HomeEmptyDevicesSection extends StatelessWidget {
  const HomeEmptyDevicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'All Devices',
          trailingWidget: SizedBox(
            height: 24,
            width: 24,
            child: IconButton(
              icon: const Icon(Icons.more_vert_rounded),
              onPressed: () {},
              padding: EdgeInsets.zero,
              iconSize: 24,
              splashRadius: 20,
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppEmptyState(
          icon: Icons.devices_other_rounded,
          title: 'No Devices Found',
          subtitle: 'You haven\'t added any smart devices to this room yet.',
          actionText: 'Add New Device',
          onActionPressed: () {
            // Stubbed for future pairing flow
            Navigator.pushNamed(context, RouteNames.addDevice);
          },
        ),
      ],
    );
  }
}
