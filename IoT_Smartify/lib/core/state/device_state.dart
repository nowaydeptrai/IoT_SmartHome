import 'package:flutter/foundation.dart';
import '../models/device_model.dart';

class DeviceState {
  static final DeviceState _instance = DeviceState._internal();
  factory DeviceState() => _instance;
  DeviceState._internal();

  final ValueNotifier<List<DeviceModel>> devicesNotifier =
  ValueNotifier([]);

  List<DeviceModel> get devices => devicesNotifier.value;

  void setDevices(List<DeviceModel> newDevices) {
    devicesNotifier.value = newDevices;
  }

  void addDevice(DeviceModel device) {
    final exists = devicesNotifier.value.any((d) => d.id == device.id);
    if (exists) return;

    devicesNotifier.value = [...devicesNotifier.value, device];
  }

  void removeDevice(String id) {
    devicesNotifier.value =
        devicesNotifier.value.where((d) => d.id != id).toList();
  }

  void toggleDevice(String id, bool isOn) {
    final updatedList = devicesNotifier.value.map((d) {
      if (d.id == id) {
        return d.copyWith(isOn: isOn);
      }
      return d;
    }).toList();

    devicesNotifier.value = updatedList;
  }

  void resetDemoDevices() {
    devicesNotifier.value = [];
  }
}