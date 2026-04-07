import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'join_home_code_screen.dart';

class JoinHomeScanScreen extends StatefulWidget {
  const JoinHomeScanScreen({super.key});

  @override
  State<JoinHomeScanScreen> createState() => _JoinHomeScanScreenState();
}

class _JoinHomeScanScreenState extends State<JoinHomeScanScreen> with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  StreamSubscription<Object?>? _subscription;
  bool _isProcessing = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(autoStart: false);
    _subscription = _controller.barcodes.listen(_onDetect);
    unawaited(_controller.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        _subscription = _controller.barcodes.listen(_onDetect);
        unawaited(_controller.start());
      case AppLifecycleState.inactive:
        unawaited(_subscription?.cancel());
        _subscription = null;
        unawaited(_controller.stop());
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() => _isProcessing = true);
    unawaited(_controller.stop());
    _handleScanResult(rawValue);
  }

  Future<void> _handleScanResult(String rawValue) async {
    String homeName = 'Scanned Home';
    try {
      final data = jsonDecode(rawValue) as Map<String, dynamic>;
      if (data.containsKey('name')) {
        homeName = data['name'].toString();
      } else {
        homeName = rawValue;
      }
    } catch (_) {
      homeName = rawValue;
    }
    
    if (!mounted) return;
    Navigator.pop(context, {'name': homeName});
  }

  void _skipWithMockData() {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    unawaited(_controller.stop());
    Navigator.pop(context, {'name': 'Smart Demo Home'});
  }

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    setState(() => _torchOn = !_torchOn);
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    _subscription = null;
    super.dispose();
    await _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera layer
            MobileScanner(
              controller: _controller,
              errorBuilder: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Camera Error:\n${error.errorDetails?.message ?? error.errorCode.name}',
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            
            // Overlay and UI
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.5),
                    Colors.black.withValues(alpha: 0.85),
                  ],
                ),
              ),
            ),
            
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Join a Home',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleTorch,
                        icon: Icon(
                          _torchOn ? Icons.flash_on : Icons.flash_off,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                
                // Scanner Frame
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          margin: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF246BFD).withValues(alpha: 0.9),
                              width: 2,
                            ),
                            color: Colors.transparent, // see through
                          ),
                          clipBehavior: Clip.antiAlias,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                
                Text(
                  "Can't scan the QR code?",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    unawaited(_controller.stop());
                    final result = await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const JoinHomeCodeScreen(),
                      ),
                    );
                    if (!mounted) return;
                    if (result != null) {
                      Navigator.pop(context, result);
                    } else {
                      unawaited(_controller.start()); // resume
                    }
                  },
                  borderRadius: BorderRadius.circular(28),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: const Text(
                      'Enter the Invitation Code',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                
                // Bottom controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CameraControl(icon: Icons.folder_open_rounded, onTap: () {}),
                      // Skip with Mock Data Button
                      _CameraControl(
                        icon: Icons.circle,
                        size: 64,
                        onTap: _skipWithMockData, // Skip logic
                      ),
                      _CameraControl(icon: Icons.cameraswitch_rounded, onTap: () {}),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
            
            if (_isProcessing)
              Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFF246BFD)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CameraControl extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  const _CameraControl({
    required this.icon,
    required this.onTap,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: size == 64 ? 26 : 22,
        ),
      ),
    );
  }
}
