import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/models/device_model.dart';
import '../../../../core/state/device_state.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/routes/route_names.dart';
import '../../../devices/data/device_api_service.dart';

class DeviceScanQrScreen extends StatefulWidget {
  const DeviceScanQrScreen({super.key});

  @override
  State<DeviceScanQrScreen> createState() => _DeviceScanQrScreenState();
}

class _DeviceScanQrScreenState extends State<DeviceScanQrScreen>
    with WidgetsBindingObserver {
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

    _navigateToConnect(rawValue);
  }

  Future<void> _navigateToConnect(String rawValue) async {
    setState(() => _isProcessing = true);

    // Register via backend
    final registered = await DeviceApiService.scanRegister(rawValue);

    if (!mounted) return;

    if (registered != null) {
      DeviceState().addDevice(registered);
      
      final result = await Navigator.pushNamed(
        context,
        RouteNames.devicePairingProgress,
        arguments: registered,
      );

      if (mounted && result != null) {
        Navigator.pop(context, result);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Mã QR thiết bị không hợp lệ hoặc thiết bị chưa online.'),
            backgroundColor: Colors.red),
      );
      setState(() => _isProcessing = false);
      unawaited(_controller.start());
    }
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Camera preview fullscreen ──────────────────────────────────
          MobileScanner(
            controller: _controller,
            errorBuilder: (context, error) {
              return _CameraError(error: error);
            },
          ),

          // ── Dark overlay với lỗ hổng ở giữa ──────────────────────────
          _ScannerOverlay(
            overlayColor: Colors.black.withValues(alpha: 0.55),
            frameSize: 260,
            frameRadius: 24,
          ),

          // ── UI header + footer ─────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  // Header
                  Row(
                    children: [
                      _CircleIconBtn(
                        icon: Icons.close,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text(
                          'Scan Device',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _CircleIconBtn(
                        icon: _torchOn ? Icons.flash_on : Icons.flash_off,
                        onTap: _toggleTorch,
                        active: _torchOn,
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Hint text dưới khung scan
                  const Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: Text(
                      'Trỏ camera vào mã QR trên thiết bị',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Can't scan button
                  const Text(
                    "Can't scan the QR code?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          RouteNames.deviceEnterSetupCode,
                          arguments: DeviceModel.demoSpeaker(),
                        );
                      },
                      child: const Text(
                        'Enter setup code manually',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bottom icons row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _scanBottomIcon(Icons.folder_open_rounded),
                      // Nút chụp (decorative)
                      Container(
                        width: 74,
                        height: 74,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 5,
                          ),
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                      _scanBottomIcon(Icons.image_outlined),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // ── Processing overlay ─────────────────────────────────────────
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.6),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 16),
                    Text(
                      'Đang nhận diện thiết bị…',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _scanBottomIcon(IconData icon) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.25),
      ),
      child: Icon(icon, color: Colors.white),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Overlay: vẽ hình chữ nhật đục xung quanh khung scan + viền sáng + góc L
// ─────────────────────────────────────────────────────────────────────────────
class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay({
    required this.overlayColor,
    required this.frameSize,
    required this.frameRadius,
  });

  final Color overlayColor;
  final double frameSize;
  final double frameRadius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OverlayPainter(
        overlayColor: overlayColor,
        frameSize: frameSize,
        frameRadius: frameRadius,
      ),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter({
    required this.overlayColor,
    required this.frameSize,
    required this.frameRadius,
  });

  final Color overlayColor;
  final double frameSize;
  final double frameRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = overlayColor;

    final center = Offset(size.width / 2, size.height / 2);
    final halfFrame = frameSize / 2;

    final frameRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: frameSize, height: frameSize),
      Radius.circular(frameRadius),
    );

    // Vẽ overlay xung quanh khung
    final fullPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final holePath = Path()..addRRect(frameRect);
    final combinedPath = Path.combine(PathOperation.difference, fullPath, holePath);
    canvas.drawPath(combinedPath, paint);

    // Viền trắng của khung
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRRect(frameRect, borderPaint);

    // Vẽ 4 góc L màu primary
    final cornerPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;

    const cornerLen = 28.0;
    final l = center.dx - halfFrame;
    final r = center.dx + halfFrame;
    final t = center.dy - halfFrame;
    final b = center.dy + halfFrame;

    // Góc trên trái
    canvas.drawLine(Offset(l, t + cornerLen), Offset(l, t + frameRadius), cornerPaint);
    canvas.drawLine(Offset(l + frameRadius, t), Offset(l + cornerLen, t), cornerPaint);
    // Góc trên phải
    canvas.drawLine(Offset(r - cornerLen, t), Offset(r - frameRadius, t), cornerPaint);
    canvas.drawLine(Offset(r, t + frameRadius), Offset(r, t + cornerLen), cornerPaint);
    // Góc dưới trái
    canvas.drawLine(Offset(l, b - cornerLen), Offset(l, b - frameRadius), cornerPaint);
    canvas.drawLine(Offset(l + frameRadius, b), Offset(l + cornerLen, b), cornerPaint);
    // Góc dưới phải
    canvas.drawLine(Offset(r - cornerLen, b), Offset(r - frameRadius, b), cornerPaint);
    canvas.drawLine(Offset(r, b - cornerLen), Offset(r, b - frameRadius), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Nút tròn bán trong suốt cho header
// ─────────────────────────────────────────────────────────────────────────────
class _CircleIconBtn extends StatelessWidget {
  const _CircleIconBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? AppColors.primary.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.2),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget hiển thị khi có lỗi camera (quyền bị từ chối, v.v.)
// ─────────────────────────────────────────────────────────────────────────────
class _CameraError extends StatelessWidget {
  const _CameraError({required this.error});
  final MobileScannerException error;

  String get _message {
    switch (error.errorCode) {
      case MobileScannerErrorCode.permissionDenied:
        return 'Quyền camera bị từ chối.\nVui lòng cấp quyền trong cài đặt.';
      case MobileScannerErrorCode.unsupported:
        return 'Thiết bị không hỗ trợ camera.';
      default:
        return 'Không thể mở camera.\n${error.errorDetails?.message ?? ''}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 64),
              const SizedBox(height: 16),
              Text(
                _message,
                style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}