import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/state/device_state.dart';
import '../../data/wifi_provisioning_service.dart';
import '../../data/device_api_service.dart';

class ProvisioningProgressScreen extends StatefulWidget {
  final String ssid;
  final String password;

  const ProvisioningProgressScreen({
    super.key,
    required this.ssid,
    required this.password,
  });

  @override
  State<ProvisioningProgressScreen> createState() => _ProvisioningProgressScreenState();
}

class _ProvisioningProgressScreenState extends State<ProvisioningProgressScreen> {
  final _service = WifiProvisioningService();
  late StreamSubscription _subscription;
  ProvisioningState _state = ProvisioningState(status: ProvisioningStatus.idle);

  @override
  void initState() {
    super.initState();
    _startProvisioning();
  }

  void _startProvisioning() async {
    _subscription = _service.transport.stateStream.listen((state) {
      if (mounted) {
        setState(() => _state = state);
      }
      if (state.status == ProvisioningStatus.success) {
        _registerWithBackend();
      }
    });

    try {
      // Connect to the device using name and POP from QR
      await _service.transport.connect(
        _service.deviceCode ?? 'PROV_DEVICE',
        _service.pop ?? '',
      );
      
      // Once connected, send Wi-Fi
      await _service.transport.sendWifiConfig(widget.ssid, widget.password);
    } catch (e) {
       if (mounted) {
         String errorMsg = e.toString();
         if (errorMsg.contains('not found')) {
           errorMsg = 'Device not discovered. Ensure it is in provisioning mode (QR showing) and within Bluetooth range.';
         }
         setState(() {
           _state = ProvisioningState(status: ProvisioningStatus.failure, message: 'Connection Error: $errorMsg');
         });
       }
    }
  }

  Future<void> _registerWithBackend() async {
    final registeredDevice = await DeviceApiService.provisionRegister(
      deviceCode: _service.deviceCode ?? 'UNKNOWN_CODE',
      deviceName: _service.deviceName ?? 'My New Device',
      deviceType: _service.deviceType ?? 'other',
    );

    if (registeredDevice != null) {
      DeviceState().addDevice(registeredDevice);
      
      // Delay slightly for user to see success
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${registeredDevice.name} connected successfully!')),
        );
      }
    } else {
      if (mounted) {
        setState(() => _state = ProvisioningState(status: ProvisioningStatus.failure, message: 'Provisioned OK, but Backend Registration Failed.'));
      }
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _service.transport.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, automaticallyImplyLeading: false),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildIcon(),
              const SizedBox(height: 48),
              Text(
                _titleForStatus(_state.status),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                _state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 64),
              if (_state.status != ProvisioningStatus.failure && _state.status != ProvisioningStatus.success)
                Column(
                  children: [
                    LinearProgressIndicator(
                      value: _state.progress / 100.0,
                      backgroundColor: Colors.grey.shade200,
                      color: AppColors.primary,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 12),
                    Text('${_state.progress}%', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
              if (_state.status == ProvisioningStatus.failure)
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    if (_state.status == ProvisioningStatus.failure) {
      return const Icon(Icons.error_outline_rounded, size: 100, color: Colors.red);
    }
    if (_state.status == ProvisioningStatus.success) {
      return const Icon(Icons.check_circle_outline_rounded, size: 100, color: Colors.green);
    }
    return const SizedBox(
      height: 100,
      width: 100,
      child: CircularProgressIndicator(strokeWidth: 8),
    );
  }

  String _titleForStatus(ProvisioningStatus status) {
    switch (status) {
      case ProvisioningStatus.connecting:
        return 'Connecting to Device';
      case ProvisioningStatus.sendingWifi:
        return 'Provisioning Wi-Fi';
      case ProvisioningStatus.verifying:
        return 'Verifying Connection';
      case ProvisioningStatus.success:
        return 'Success!';
      case ProvisioningStatus.failure:
        return 'Provisioning Failed';
      default:
        return 'Preparing...';
    }
  }
}
