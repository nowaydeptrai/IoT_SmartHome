import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/theme/app_colors.dart';

class CctvControlScreen extends StatelessWidget {
  const CctvControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final device = ModalRoute.of(context)?.settings.arguments as DeviceModel?;

    if (device == null) {
      return const Scaffold(body: Center(child: Text('Device not found')));
    }

    final actions = [
      {'name': 'Playback', 'icon': Icons.play_circle_outline},
      {'name': 'Snapshot', 'icon': Icons.camera_alt_outlined},
      {'name': 'Speak', 'icon': Icons.mic_none_outlined},
      {'name': 'Record', 'icon': Icons.videocam_outlined},
      {'name': 'Gallery', 'icon': Icons.image_outlined},
      {'name': 'Private Mode', 'icon': Icons.lock_outline},
      {'name': 'Night Mode', 'icon': Icons.nightlight_outlined},
      {'name': 'More', 'icon': Icons.grid_view_rounded},
    ];

    return ValueListenableBuilder<List<DeviceModel>>(
      valueListenable: DeviceState().devicesNotifier,
      builder: (context, devices, _) {
        final currentDevice = devices.firstWhere(
          (d) => d.id == device.id,
          orElse: () => device,
        );

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Control Device'),
            actions: [
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.videocam_outlined, size: 26),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentDevice.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          currentDevice.room,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Switch(
                      value: currentDevice.isOn,
                      onChanged: (v) =>
                          DeviceState().toggleDevice(currentDevice.id, v),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEFE6D7), Color(0xFFDAD7D1)],
                    ),
                  ),
                  child: Stack(
                    children: [
                      const Positioned(
                        top: 12,
                        left: 12,
                        child: Row(
                          children: [
                            Icon(
                              Icons.fiber_manual_record,
                              color: Colors.red,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text('Live', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                      const Center(
                        child: Icon(
                          Icons.chair_outlined,
                          size: 100,
                          color: Colors.black12,
                        ),
                      ),
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: Row(children: _previewButtons()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: actions.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 18,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, index) {
                    final action = actions[index];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade100,
                          ),
                          child: Icon(
                            action['icon'] as IconData,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          action['name'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                          maxLines: 2,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _navCircle(Icons.chevron_left),
                    const SizedBox(width: 28),
                    Container(
                      width: 82,
                      height: 82,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                      child: const Icon(
                        Icons.pause,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                    const SizedBox(width: 28),
                    _navCircle(Icons.chevron_right),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static List<Widget> _previewButtons() {
    return [
      _previewCircle(Icons.hd_outlined),
      const SizedBox(width: 8),
      _previewCircle(Icons.volume_up_outlined),
      const SizedBox(width: 8),
      _previewCircle(Icons.fullscreen),
    ];
  }

  static Widget _previewCircle(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withOpacity(0.35),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _navCircle(IconData icon) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade100,
      ),
      child: Icon(icon, color: AppColors.textPrimary),
    );
  }
}
