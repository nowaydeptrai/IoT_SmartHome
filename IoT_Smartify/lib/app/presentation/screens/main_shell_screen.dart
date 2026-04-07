import 'package:flutter/material.dart';
import 'package:siri_wave/siri_wave.dart';
import '../../../core/models/device_model.dart';
import '../../../core/state/device_state.dart';
import '../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/routes/route_names.dart';

import '../../../features/home/presentation/screens/home_screen.dart';
import '../../../features/scenes/presentation/screens/scenes_screen.dart';
import '../../../features/reports/presentation/screens/reports_screen.dart';
import '../../../features/settings/presentation/screens/settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openControlPage(DeviceModel device) {
    String routeName;

    switch (device.controlType) {
      case 'lamp':
        routeName = RouteNames.deviceControlLamp;
        break;
      case 'cctv':
        routeName = RouteNames.deviceControlCctv;
        break;
      case 'speaker':
        routeName = RouteNames.deviceControlSpeaker;
        break;
      case 'airConditioner':
        routeName = RouteNames.deviceControlAc;
        break;
      default:
        routeName = RouteNames.deviceControlLamp;
    }

    Navigator.pushNamed(context, routeName, arguments: device);
  }

  Future<void> _handleFlowResult(dynamic result) async {
    if (result is Map && result['device'] is DeviceModel) {
      final device = result['device'] as DeviceModel;
      final openControl = result['openControl'] == true;

      DeviceState().addDevice(device);

      if (openControl) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!mounted) return;
        _openControlPage(device);
      }
    } else if (result is DeviceModel) {
      DeviceState().addDevice(result);
    }
  }

  void _showAddPopup(BuildContext rootContext) {
    showGeneralDialog(
      context: rootContext,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.35),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 110,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 190,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.workspaces_outline),
                            title: const Text('Add Device'),
                            onTap: () async {
                              Navigator.pop(dialogContext);
                              final result = await Navigator.pushNamed(
                                rootContext,
                                RouteNames.addDevice,
                              );
                              if (!mounted) return;
                              _handleFlowResult(result);
                            },
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          ListTile(
                            leading: const Icon(Icons.qr_code_scanner_rounded),
                            title: const Text('Scan'),
                            onTap: () async {
                              Navigator.pop(dialogContext);
                              final result = await Navigator.pushNamed(
                                rootContext,
                                RouteNames.deviceScanQr,
                              );
                              if (!mounted) return;
                              _handleFlowResult(result);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openVoiceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const _VoiceAssistantSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const ScenesScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      floatingActionButton: _currentIndex == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 8.0, right: 8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ActionSquareButton(
                    icon: Icons.mic_none_rounded,
                    onTap: _openVoiceSheet,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    iconColor: AppColors.primary,
                    iconSize: 26,
                  ),
                  const SizedBox(width: 16),
                  ActionSquareButton(
                    icon: Icons.add_rounded,
                    onTap: () => _showAddPopup(context),
                    backgroundColor: AppColors.primary,
                    iconColor: Colors.white,
                    iconSize: 28,
                  ),
                ],
              ),
            )
          : null,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

class _VoiceAssistantSheet extends StatefulWidget {
  const _VoiceAssistantSheet();

  @override
  State<_VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<_VoiceAssistantSheet> {
  final _waveController = IOS9SiriWaveformController(amplitude: 0.1, speed: 0.05);
  bool _isSpeaking = false;

  void _startSpeaking() {
    setState(() {
      _isSpeaking = true;
      _waveController.amplitude = 1.0;
      _waveController.speed = 0.15;
    });
  }

  void _stopSpeaking() {
    setState(() {
      _isSpeaking = false;
      _waveController.amplitude = 0.1;
      _waveController.speed = 0.05;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 28, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isSpeaking ? 'Listening...' : 'Tap or hold to speak...',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              const Text(
                'What do you want to do?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: Colors.black87),
              ),
              const SizedBox(height: 48),
              const Text(
                '"Turn on all the lights in the entire room"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // Siri Wave Widget
              SizedBox(
                height: 180,
                width: double.infinity,
                child: SiriWaveform.ios9(
                  controller: _waveController,
                  options: const IOS9SiriWaveformOptions(
                    height: 180,
                  ),
                ),
              ),
              const Spacer(),
              // Siri Orb Button
              GestureDetector(
                onTapDown: (_) => _startSpeaking(),
                onTapUp: (_) => _stopSpeaking(),
                onTapCancel: () => _stopSpeaking(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _isSpeaking ? 134 : 110,
                  height: _isSpeaking ? 134 : 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xFF5ED5FF),
                        Color(0xFF5B53FF),
                        Color(0xFF171A6B),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5B53FF).withValues(alpha: _isSpeaking ? 0.7 : 0.3),
                        blurRadius: _isSpeaking ? 36 : 24,
                        spreadRadius: _isSpeaking ? 6 : 0,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class ActionSquareButton extends StatelessWidget {
  const ActionSquareButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.backgroundColor,
    required this.iconColor,
    this.size = 56.0,
    this.iconSize,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Icon(
              icon,
              color: iconColor,
              size: iconSize ?? size * 0.45,
            ),
          ),
        ),
      ),
    );
  }
}
