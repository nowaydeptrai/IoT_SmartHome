import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/device_model.dart';
import '../../../../app/routes/route_names.dart';

class DeviceEnterSetupCodeScreen extends StatefulWidget {
  const DeviceEnterSetupCodeScreen({super.key});

  @override
  State<DeviceEnterSetupCodeScreen> createState() =>
      _DeviceEnterSetupCodeScreenState();
}

class _DeviceEnterSetupCodeScreenState
    extends State<DeviceEnterSetupCodeScreen> {
  final TextEditingController _codeController =
      TextEditingController(text: 'K7C0L6S2NX');

  bool _processing = false;

  Future<void> _onContinue(DeviceModel device) async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập mã PIN thiết bị.')),
      );
      return;
    }

    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _processing = false);

    Navigator.pop(context);
    Navigator.pushNamed(
      context,
      RouteNames.deviceConnect,
      arguments: device,
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final device = args is DeviceModel ? args : DeviceModel.demoSpeaker();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Back button ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 24),
                    style: IconButton.styleFrom(
                      foregroundColor: const Color(0xFF1A1A2E),
                    ),
                  ),
                ),

                // ── Content ────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        const Text(
                          'Enter proof of\npossession PIN',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Description
                        Text(
                          'Only applies to devices. Enter the proof of possession (PoP) PIN provided with your device to verify ownership and continue setup.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // PIN input
                        _PinTextField(controller: _codeController),

                        const Spacer(),
                      ],
                    ),
                  ),
                ),

                // ── Continue button ────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
                  child: SizedBox(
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
                      onPressed: _processing ? null : () => _onContinue(device),
                      child: _processing
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Continue'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Styled PIN input ───────────────────────────────────────────────────────────
class _PinTextField extends StatelessWidget {
  const _PinTextField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.characters,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: Color(0xFF1A1A2E),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF5F5F7),
        hintText: 'Enter PIN code',
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }
}