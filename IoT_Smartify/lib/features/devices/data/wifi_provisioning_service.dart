import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:esp_provisioning_ble/esp_provisioning_ble.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum ProvisioningStatus {
  idle,
  connecting,
  sendingWifi,
  verifying,
  success,
  failure
}

class ProvisioningState {
  final ProvisioningStatus status;
  final String message;
  final int progress;

  ProvisioningState({
    required this.status,
    this.message = '',
    this.progress = 0,
  });
}

abstract class ProvisioningTransport {
  Future<void> connect(String advertisingName, String proofOfPossession);
  Future<void> sendWifiConfig(String ssid, String password);
  Future<void> disconnect();
  Stream<ProvisioningState> get stateStream;
}

/// Bridge between esp_provisioning_ble and flutter_blue_plus
class BleTransport implements ProvTransport {
  final BluetoothDevice device;
  final Map<String, BluetoothCharacteristic> _characteristics = {};

  // Standard ESP Provisioning UUIDs (MSB first version of b4df5a1c-3f6b-f4bf-ea4a-820304901a02)
  static const String serviceUuid = "b4df5a1c-3f6b-f4bf-ea4a-820304901a02";
  static const Map<String, String> endpointMap = {
    'prov-scan': 'ff50',
    'prov-session': 'ff51',
    'prov-config': 'ff52',
    'proto-ver': 'ff53',
  };

  BleTransport(this.device);

  Future<void> init() async {
    List<BluetoothService> services = await device.discoverServices();
    for (var service in services) {
      if (service.uuid.toString().toLowerCase() == serviceUuid.toLowerCase()) {
        for (var char in service.characteristics) {
          String charUuid = char.uuid.toString().toLowerCase().replaceAll('-', '');
          // Search for the short UUID part (e.g. ff51)
          endpointMap.forEach((endpoint, shortUuid) {
            if (charUuid.contains(shortUuid.toLowerCase())) {
              _characteristics[endpoint] = char;
              debugPrint('Found Endpoint: $endpoint -> $charUuid');
            }
          });
        }
      }
    }
  }

  @override
  Future<Uint8List> sendReceive(String? ep, Uint8List? data) async {
    if (ep == null || !_characteristics.containsKey(ep)) {
      throw Exception('Endpoint $ep not found on device');
    }

    final char = _characteristics[ep]!;
    
    // Write data (Sec1 packets can be > 20 bytes, so MTU 251 is essential)
    await char.write(data!.toList(), withoutResponse: false);
    
    // Small delay to allow device to prepare response
    await Future.delayed(const Duration(milliseconds: 100));
    
    // Read response
    final response = await char.read();
    return Uint8List.fromList(response);
  }

  @override
  Future<bool> checkConnect() async {
    return (await device.connectionState.first) == BluetoothConnectionState.connected;
  }

  @override
  Future<bool> connect() async {
    await device.connect(license: License.free);
    await init();
    return true;
  }

  @override
  Future<bool> disconnect() async {
    await device.disconnect();
    return true;
  }
}

/// Real BLE implementation using esp_provisioning_ble
class RealBleProvisioningTransport implements ProvisioningTransport {
  StreamController<ProvisioningState>? _stateController;
  EspProv? _esp;
  BluetoothDevice? _device;
  bool _isDisposed = false;

  @override
  Stream<ProvisioningState> get stateStream {
    _stateController ??= StreamController<ProvisioningState>.broadcast();
    return _stateController!.stream;
  }

  void _safeAdd(ProvisioningState state) {
    if (_isDisposed) return;
    if (_stateController == null || _stateController!.isClosed) {
      _stateController = StreamController<ProvisioningState>.broadcast();
    }
    _stateController!.add(state);
  }

  @override
  Future<void> connect(String advertisingName, String proofOfPossession) async {
    _isDisposed = false;
    try {
      // 1. Scan for the device with a more robust discovery
      _device = null;
      final completer = Completer<BluetoothDevice>();
      
      final scanSub = FlutterBluePlus.onScanResults.listen((results) {
        for (var result in results) {
          if (result.device.platformName == advertisingName || result.device.remoteId.str == advertisingName) {
            if (!completer.isCompleted) completer.complete(result.device);
          }
        }
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
        withNames: [advertisingName],
      );

      try {
        _device = await completer.future.timeout(const Duration(seconds: 15));
      } catch (_) {
        throw Exception('Device "$advertisingName" not found. Check if it is in provisioning mode (QR showing).');
      } finally {
        await FlutterBluePlus.stopScan();
        await scanSub.cancel();
      }

      _safeAdd(ProvisioningState(status: ProvisioningStatus.connecting, message: 'Device found, establishing BLE link...', progress: 30));

      // 2. Connect and Request MTU (CRITICAL: Security 1 requires > 23 bytes MTU)
      await _device!.connect(license: License.free, timeout: const Duration(seconds: 10));
      
      try {
        debugPrint('Requesting MTU 251...');
        await _device!.requestMtu(251);
      } catch (e) {
        debugPrint('MTU Request failed: $e. Proceeding with default.');
      }

      // 3. Initialize Transport
      final transport = BleTransport(_device!);
      await transport.init();

      // 4. Initialize ESP Prov with Security 1
      final security = Security1(pop: proofOfPossession);
      _esp = EspProv(transport: transport, security: security);
      
      _safeAdd(ProvisioningState(status: ProvisioningStatus.idle, message: 'BLE link established!', progress: 50));
    } catch (e) {
      _safeAdd(ProvisioningState(status: ProvisioningStatus.failure, message: 'BLE Error: $e', progress: 0));
      rethrow;
    }
  }

  @override
  Future<void> sendWifiConfig(String ssid, String password) async {
    if (_esp == null) throw Exception('Not connected to device');

    try {
      _safeAdd(ProvisioningState(status: ProvisioningStatus.sendingWifi, message: 'Establishing secure session...', progress: 60));
      
      // 1. Establish Session
      final sessionStatus = await _esp!.establishSession();
      if (sessionStatus != EstablishSessionStatus.connected) {
        throw Exception('Failed to establish session: $sessionStatus');
      }

      _safeAdd(ProvisioningState(status: ProvisioningStatus.sendingWifi, message: 'Sending Wi-Fi credentials...', progress: 75));

      // 2. Send Config
      final sent = await _esp!.sendWifiConfig(ssid: ssid, password: password);
      if (!sent) throw Exception('Failed to send Wi-Fi config');

      _safeAdd(ProvisioningState(status: ProvisioningStatus.verifying, message: 'Applying config and connecting...', progress: 90));

      // 3. Apply Config
      final applied = await _esp!.applyWifiConfig();
      if (!applied) throw Exception('Failed to apply Wi-Fi config');

      _safeAdd(ProvisioningState(status: ProvisioningStatus.verifying, message: 'Waiting for device to connect to Wi-Fi...', progress: 95));

      // 4. Polling for Connection Status
      bool isConnected = false;
      for (int i = 0; i < 30; i++) {
        await Future.delayed(const Duration(seconds: 1));
        final connStatus = await _esp!.getStatus();
        
        if (connStatus.state == WifiConnectionState.Connected) {
          isConnected = true;
          break;
        } else if (connStatus.state == WifiConnectionState.ConnectionFailed) {
          throw Exception('Device failed to connect to Wi-Fi. Check SSID/Password.');
        } else if (connStatus.state == WifiConnectionState.Disconnected) {
           // Still trying...
        }
      }

      if (isConnected) {
        _safeAdd(ProvisioningState(status: ProvisioningStatus.success, message: 'Provisioning Successful!', progress: 100));
      } else {
        throw Exception('Timeout waiting for device to connect to Wi-Fi');
      }
    } catch (e) {
      _safeAdd(ProvisioningState(status: ProvisioningStatus.failure, message: 'Provisioning Error: $e', progress: 100));
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    _isDisposed = true;
    await _device?.disconnect();
    await _stateController?.close();
    _stateController = null;
    _esp = null;
    _device = null;
  }
}

class WifiProvisioningService {
  static final WifiProvisioningService _instance = WifiProvisioningService._internal();
  factory WifiProvisioningService() => _instance;
  WifiProvisioningService._internal();

  final ProvisioningTransport _transport = RealBleProvisioningTransport();

  ProvisioningTransport get transport => _transport;

  // Provisioning Data
  String? deviceCode;
  String? deviceName;
  String? deviceType;
  String? pop;

  void setDeviceData(Map<String, dynamic> data) {
    deviceCode = data['name'];
    deviceName = data['name'];
    pop = data['pop'];
    deviceType = 'lamp'; // Default if not provided
  }

  bool parseQrData(String qrData) {
    try {
      debugPrint('Parsing QR Data: $qrData');
      
      // 1. Strict ESP JSON Format
      // Example: {"ver":"v1","name":"PROV_AF62A0","pop":"abcd1234","transport":"ble"}
      final Map<String, dynamic> data = jsonDecode(qrData);
      
      if (data.containsKey('name') && data.containsKey('transport')) {
        setDeviceData(data);
        debugPrint('QR Parsed (JSON): Name=$deviceCode, PoP=$pop');
        return true;
      }
      
      debugPrint('QR Code does not contain provisioning requirements (name/transport missing).');
      return false;
    } catch (e) {
      debugPrint('Error parsing QR: Not a valid JSON or incorrect format. Error: $e');
      return false;
    }
  }
}
