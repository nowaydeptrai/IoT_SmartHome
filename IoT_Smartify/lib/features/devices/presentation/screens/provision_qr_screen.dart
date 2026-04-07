import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/routes/route_names.dart';
import '../../data/wifi_provisioning_service.dart';
import 'device_scan_qr_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class ProvisionQrScreen extends StatefulWidget {
  const ProvisionQrScreen({super.key});

  @override
  State<ProvisionQrScreen> createState() => _ProvisionQrScreenState();
}

class _ProvisionQrScreenState extends State<ProvisionQrScreen> {

  void _openScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DeviceScanQrScreen()),
    );
  }

  void _showManualEntryDialog() {
    final nameController = TextEditingController();
    final popController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Proof of Possession PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter the setup details from your device.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                  labelText: 'Device Name (e.g. PROV_XXXX)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: popController,
              decoration: const InputDecoration(
                  labelText: 'POP/PIN (e.g. abcd1234)',
                  border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  popController.text.isNotEmpty) {
                final service = WifiProvisioningService();
                service.deviceCode = nameController.text.trim();
                service.deviceName = 'Smart Lamp';
                service.deviceType = 'lamp';
                service.pop = popController.text.trim();

                Navigator.pop(context);
                Navigator.pushNamed(context, RouteNames.wifiSetup);
              }
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),

              // ── Title ─────────────────────────────────────────────────
              const Text(
                'Provision New Device',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A2E),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 14),

              // ── WiFi + Bluetooth hint row ──────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _HintIcon(
                    icon: Icons.wifi_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  _HintIcon(
                    icon: Icons.bluetooth_rounded,
                    color: const Color(0xFF4285F4),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Turn on your Wifi & Bluetooth to connect',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // ── QR Code Image ─────────────────────────────────────────
              Expanded(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 280, maxHeight: 280),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/qr/join_home_qr.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _QrPlaceholder(),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 36),


              // ── Provision New Device button ───────────────────────────
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: _openScanner,
                  child: const Text('Provision New Device'),
                ),
              ),

              const SizedBox(height: 20),

              // ── Can't find / Learn more ───────────────────────────────
              Column(
                children: [
                  Text(
                    "Can't find your devices?",
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: _showManualEntryDialog,
                    child: Text(
                      'Learn more',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── QR Placeholder ────────────────────────────────────────────────────────────
class _QrPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: 260,
      color: Colors.white,
      child: CustomPaint(painter: _QrPatternPainter()),
    );
  }
}

class _QrPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final cell = size.width / 21;

    // Simulate a simple QR-like grid
    final pattern = [
      [1,1,1,1,1,1,1,0,1,0,1,0,1,1,1,1,1,1,1],
      [1,0,0,0,0,0,1,0,0,0,0,0,1,0,0,0,0,0,1],
      [1,0,1,1,1,0,1,0,1,0,1,0,1,0,1,1,1,0,1],
      [1,0,1,1,1,0,1,0,0,1,0,0,1,0,1,1,1,0,1],
      [1,0,1,1,1,0,1,0,1,0,0,0,1,0,1,1,1,0,1],
      [1,0,0,0,0,0,1,0,0,0,1,0,1,0,0,0,0,0,1],
      [1,1,1,1,1,1,1,0,1,0,1,0,1,1,1,1,1,1,1],
      [0,0,0,0,0,0,0,0,1,0,1,0,0,0,0,0,0,0,0],
      [1,1,0,1,1,0,1,1,0,1,0,1,1,0,1,1,0,1,1],
      [0,0,0,0,0,0,0,0,0,0,1,0,1,0,1,0,1,0,0],
      [1,1,1,1,0,1,1,0,0,1,0,1,0,1,0,1,1,0,1],
      [0,0,0,0,0,0,0,0,1,0,1,0,1,0,1,0,0,0,0],
      [1,1,1,1,1,1,1,0,0,1,0,1,0,1,1,1,0,1,1],
      [0,0,0,0,0,0,0,0,0,0,1,0,1,0,1,0,1,0,0],
      [1,1,1,1,1,1,1,0,1,1,0,1,0,1,0,0,0,0,1],
      [1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0,0,0,0],
      [1,0,1,1,1,0,1,0,1,1,0,1,0,1,0,1,1,0,1],
      [1,0,0,0,0,0,1,0,0,0,1,0,1,0,1,0,0,0,0],
      [1,1,1,1,1,1,1,0,1,1,0,1,0,1,0,1,1,1,1],
    ];

    for (int r = 0; r < pattern.length; r++) {
      for (int c = 0; c < pattern[r].length; c++) {
        if (pattern[r][c] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(
              (c + 1) * cell,
              (r + 1) * cell,
              cell - 0.5,
              cell - 0.5,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ── Hint Icon ─────────────────────────────────────────────────────────────────
class _HintIcon extends StatelessWidget {
  const _HintIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }
}
