import 'package:flutter/material.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/theme/app_colors.dart';

class AcControlScreen extends StatefulWidget {
  const AcControlScreen({super.key});

  @override
  State<AcControlScreen> createState() => _AcControlScreenState();
}

class _AcControlScreenState extends State<AcControlScreen> {
  int _tab = 0;
  int _temperature = 20;

  Widget _tabButton(String text, int index) {
    final selected = _tab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionItem(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: AppColors.textPrimary),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }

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
                    const Icon(Icons.ac_unit_rounded, size: 26),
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
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _tabButton('Cooling', 0),
                      _tabButton('Heating', 1),
                      _tabButton('Purifying', 2),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 290,
                      height: 290,
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 26,
                        color: Colors.grey.shade200,
                      ),
                    ),
                    const SizedBox(
                      width: 290,
                      height: 290,
                      child: CircularProgressIndicator(
                        value: 0.78,
                        strokeWidth: 26,
                        color: AppColors.primary,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '$_temperature°C',
                          style: const TextStyle(
                            fontSize: 54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Temperature',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 24,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.9,
                  children: [
                    _actionItem(Icons.tune, 'Mode'),
                    _actionItem(Icons.air, 'Wind Speed'),
                    _actionItem(Icons.swap_vert, 'Wind Direction'),
                    _actionItem(Icons.track_changes, 'Precision Air'),
                    _actionItem(Icons.eco_outlined, 'Eco'),
                    _actionItem(Icons.nightlight_round, 'Sleep'),
                    _actionItem(Icons.timer_outlined, 'Timer'),
                    _actionItem(Icons.grid_view_rounded, 'More'),
                  ],
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Center(
                    child: Text(
                      'Schedule Automatic ON/OFF & Smart Scene',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
