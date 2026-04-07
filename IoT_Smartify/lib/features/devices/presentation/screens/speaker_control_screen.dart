import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/theme/app_colors.dart';

class SpeakerControlScreen extends StatefulWidget {
  const SpeakerControlScreen({super.key});

  @override
  State<SpeakerControlScreen> createState() => _SpeakerControlScreenState();
}

class _SpeakerControlScreenState extends State<SpeakerControlScreen> {
  double _volume = 65;

  @override
  Widget build(BuildContext context) {
    final device = ModalRoute.of(context)?.settings.arguments as DeviceModel?;

    if (device == null) {
      return const Scaffold(body: Center(child: Text('Device not found')));
    }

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
                    const Icon(Icons.speaker, size: 28),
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
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.music_note, color: Colors.green),
                      SizedBox(width: 10),
                      Text(
                        'Ed Sheeran - Shape of You',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 34),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 280,
                      height: 280,
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 26,
                        color: Colors.grey.shade200,
                      ),
                    ),
                    SizedBox(
                      width: 280,
                      height: 280,
                      child: CircularProgressIndicator(
                        value: _volume / 100,
                        strokeWidth: 26,
                        color: AppColors.primary,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_volume.toInt()}%',
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Volume',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _smallCircleButton(Icons.skip_previous_rounded),
                    const SizedBox(width: 26),
                    Container(
                      width: 78,
                      height: 78,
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
                    const SizedBox(width: 26),
                    _smallCircleButton(Icons.skip_next_rounded),
                  ],
                ),
                const SizedBox(height: 34),
                Slider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  onChanged: currentDevice.isOn
                      ? (v) => setState(() => _volume = v)
                      : null,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      '02:48',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '03:53',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _smallCircleButton(IconData icon) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade100,
      ),
      child: Icon(icon, color: AppColors.primary),
    );
  }
}
