import 'package:flutter/material.dart';
import 'device_history_screen.dart';
import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../core/state/demo_session.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/device_api_service.dart';
import 'dart:async';

class SmartLampControlScreen extends StatefulWidget {
  const SmartLampControlScreen({super.key});

  @override
  State<SmartLampControlScreen> createState() => _SmartLampControlScreenState();
}

class _SmartLampControlScreenState extends State<SmartLampControlScreen> {
  int _tab = 0;
  double _brightness = 85;
  double _intensity = 64;
  Map<String, dynamic>? _latestPower;
  List<dynamic> _schedules = [];
  Timer? _pollingTimer;

  final List<Map<String, dynamic>> _scenes = [
    {'name': 'Reading', 'icon': Icons.menu_book_rounded},
    {'name': 'Working', 'icon': Icons.work_outline_rounded},
    {'name': 'Night', 'icon': Icons.nightlight_round},
    {'name': 'Party', 'icon': Icons.celebration_outlined},
  ];

  DeviceModel _resolveDevice(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is DeviceModel) {
      DemoSession.currentDevice = args;
      return args;
    }

    if (DemoSession.currentDevice != null) {
      return DemoSession.currentDevice!;
    }

    final fallback = DeviceModel.demoBulb();
    DemoSession.currentDevice = fallback;
    return fallback;
  }

  @override
  void initState() {
    super.initState();
    _refreshData();
    _startPolling();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_tab == 3) { // Only poll if Timer/Energy tab is active
        _refreshData();
      }
    });
  }

  void _refreshData() async {
    final dev = DemoSession.currentDevice;
    if (dev == null) return;
    final power = await DeviceApiService.getLatestPower(dev.id);
    final schedules = await DeviceApiService.getSchedules(dev.id);
    if (mounted) {
      setState(() {
        _latestPower = power;
        _schedules = schedules;
      });
    }
  }

  Widget _timerMode(DeviceModel currentDevice) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt, color: Colors.orange, size: 40),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Voltage', style: TextStyle(color: Colors.grey)),
                  Text(
                    '${_latestPower?['voltage'] ?? '---'} V',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Power', style: TextStyle(color: Colors.grey)),
                  Text(
                    '${_latestPower?['power'] ?? '---'} W',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statusTile('Current', '${_latestPower?['current'] ?? '---'} A'),
                const VerticalDivider(),
                _statusTile('Energy', '${_latestPower?['energy'] ?? '---'} kWh'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Schedules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () => _addTimer(currentDevice),
              icon: const Icon(Icons.add),
              label: const Text('Add Timer'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_schedules.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text('No active timers', style: TextStyle(color: Colors.grey)),
          )
        else
          ..._schedules.map((s) => ListTile(
                leading: Icon(
                  s['action'] == 'ON' ? Icons.play_arrow : Icons.stop,
                  color: s['action'] == 'ON' ? Colors.green : Colors.red,
                ),
                title: Text(s['time'] ?? '00:00', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Action: ${s['action']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await DeviceApiService.deleteSchedule(s['id']);
                    _refreshData();
                  },
                ),
              )),
      ],
    );
  }

  void _addTimer(DeviceModel dev) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      final hour = picked.hour.toString().padLeft(2, '0');
      final minute = picked.minute.toString().padLeft(2, '0');
      final timeStr = "$hour:$minute";
      
      // Simple dialog for action
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Choose Action'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, 'OFF'), child: const Text('OFF')),
            TextButton(onPressed: () => Navigator.pop(ctx, 'ON'), child: const Text('ON')),
          ],
        ),
      );

      if (action != null) {
        final success = await DeviceApiService.addSchedule(dev.id, timeStr, action);
        if (success) {
          _refreshData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Timer added successfully!')),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to add timer. Check connection.'), backgroundColor: Colors.red),
            );
          }
        }
      }
    }
  }

  Widget _statusTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _topInfo(DeviceModel currentDevice) {
    return Row(
      children: [
        const Icon(Icons.lightbulb_outline, size: 28),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentDevice.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              currentDevice.room,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        const Spacer(),
        Switch(
          value: currentDevice.isOn,
          onChanged: (v) async {
            DeviceState().toggleDevice(currentDevice.id, v);
            await DeviceApiService.toggleDevice(currentDevice.id, v);
          },
        ),
      ],
    );
  }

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

  Widget _whiteMode(DeviceModel currentDevice) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 290,
          height: 290,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                Color(0xFFF5D98A),
                Color(0xFFF5EAC6),
                Color(0xFFD3D9FF),
                Color(0xFFBFC8FF),
              ],
            ),
          ),
          child: const Center(
            child: CircleAvatar(
              radius: 82,
              backgroundColor: Colors.white,
              child: Icon(Icons.lightbulb_outline, size: 70),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Row(
          children: [
            const Icon(Icons.wb_sunny_outlined),
            Expanded(
              child: Slider(
                value: _brightness,
                min: 0,
                max: 100,
                onChanged: (v) async {
                  setState(() => _brightness = v);
                  // Turn OFF if brightness reaches 0
                  if (v == 0 && currentDevice.isOn) {
                    DeviceState().toggleDevice(currentDevice.id, false);
                    await DeviceApiService.toggleDevice(currentDevice.id, false);
                  }
                },
              ),
            ),
            Text('${_brightness.toInt()}%'),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.10),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Center(
            child: Text(
              'Schedule Automatic ON/OFF',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _colorMode(DeviceModel currentDevice) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 300,
          height: 300,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                Colors.red,
                Colors.orange,
                Colors.yellow,
                Colors.green,
                Colors.cyan,
                Colors.blue,
                Colors.purple,
                Colors.pink,
                Colors.red,
              ],
            ),
          ),
          child: const Center(
            child: CircleAvatar(
              radius: 78,
              backgroundColor: Colors.white,
              child: Icon(Icons.lightbulb_outline, size: 64),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            const Icon(Icons.wb_sunny_outlined),
            Expanded(
              child: Slider(
                value: _brightness,
                min: 0,
                max: 100,
                onChanged: (v) async {
                  setState(() => _brightness = v);
                  // Turn OFF if brightness reaches 0
                  if (v == 0 && currentDevice.isOn) {
                    DeviceState().toggleDevice(currentDevice.id, false);
                    await DeviceApiService.toggleDevice(currentDevice.id, false);
                  }
                },
              ),
            ),
            Text('${_brightness.toInt()}%'),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.circle_outlined),
            Expanded(
              child: Slider(
                value: _intensity,
                min: 0,
                max: 100,
                onChanged: (v) => setState(() => _intensity = v),
              ),
            ),
            Text('${_intensity.toInt()}%'),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.10),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Center(
            child: Text(
              'Schedule Automatic ON/OFF',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sceneMode() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _scenes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 2.3,
      ),
      itemBuilder: (context, index) {
        final scene = _scenes[index];
        final selected = index == 0;

        return Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                scene['icon'] as IconData,
                color: selected ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 10),
              Text(
                scene['name'] as String,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = _resolveDevice(context);

    return ValueListenableBuilder<List<DeviceModel>>(
      valueListenable: DeviceState().devicesNotifier,
      builder: (context, devices, _) {
        final currentDevice = devices.firstWhere(
              (d) => d.id == device.id,
          orElse: () => device,
        );

        DemoSession.currentDevice = currentDevice;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Control Device'),
            actions: [
              IconButton(
                icon: const Icon(Icons.history),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DeviceHistoryScreen(
                        deviceId: currentDevice.id,
                        deviceName: currentDevice.name,
                      ),
                    ),
                  );
                },
              ),
              IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _topInfo(currentDevice),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _tabButton('White', 0),
                      _tabButton('Color', 1),
                      _tabButton('Scene', 2),
                      _tabButton('Timer', 3),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_tab == 0) _whiteMode(currentDevice),
                if (_tab == 1) _colorMode(currentDevice),
                if (_tab == 2) _sceneMode(),
                if (_tab == 3) _timerMode(currentDevice),
              ],
            ),
          ),
        );
      },
    );
  }
}