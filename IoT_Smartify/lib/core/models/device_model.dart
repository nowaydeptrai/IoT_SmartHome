class DeviceModel {
  final String id;
  final String name;
  final String category;
  final String room;
  final String imagePath;
  final String connectionType;
  final bool isOn;
  final String controlType;

  const DeviceModel({
    required this.id,
    required this.name,
    required this.category,
    required this.room,
    required this.imagePath,
    required this.connectionType,
    required this.isOn,
    required this.controlType,
  });

  DeviceModel copyWith({
    String? id,
    String? name,
    String? category,
    String? room,
    String? imagePath,
    String? connectionType,
    bool? isOn,
    String? controlType,
  }) {
    return DeviceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      room: room ?? this.room,
      imagePath: imagePath ?? this.imagePath,
      connectionType: connectionType ?? this.connectionType,
      isOn: isOn ?? this.isOn,
      controlType: controlType ?? this.controlType,
    );
  }

  // Minimal fallback stubs used by device wizard screens as safe defaults
  static DeviceModel demoBulb() => const DeviceModel(
        id: '', name: 'Smart Device', category: 'lighting', room: 'Unassigned',
        imagePath: 'assets/images/devices/smart_lamp.png', connectionType: 'Wi-Fi',
        isOn: false, controlType: 'lamp');

  static DeviceModel demoSpeaker() => const DeviceModel(
        id: '', name: 'Smart Device', category: 'speaker', room: 'Unassigned',
        imagePath: 'assets/images/devices/speaker.jpg', connectionType: 'Bluetooth',
        isOn: false, controlType: 'speaker');

  static DeviceModel demoCamera() => const DeviceModel(
        id: '', name: 'Smart Device', category: 'camera', room: 'Unassigned',
        imagePath: 'assets/images/devices/cctv_v1.jpg', connectionType: 'Wi-Fi',
        isOn: false, controlType: 'cctv');

  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    String cType = json['type'] ?? 'other';
    String cat = 'other';
    String imgPath = 'assets/images/devices/smart_lamp.png';

    if (cType == 'lamp' || cType == 'LIGHT') {
      cType = 'lamp';
      cat = 'lighting';
      imgPath = 'assets/images/devices/smart_lamp.png';
    } else if (cType == 'cctv' || cType == 'camera' || cType == 'CAMERA') {
      cType = 'cctv';
      cat = 'camera';
      imgPath = 'assets/images/devices/cctv_v1.jpg';
    } else if (cType == 'speaker') {
      cat = 'speaker';
      imgPath = 'assets/images/devices/speaker.jpg';
    } else if (cType == 'airConditioner') {
      cat = 'climate';
      imgPath = 'assets/images/devices/ac.jpg';
    }

    return DeviceModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Smart Device',
      category: cat,
      room: json['room'] ?? 'Unassigned',
      imagePath: imgPath,
      connectionType: json['connectionType'] ?? 'Wi-Fi',
      isOn: json['isOn'] == true,
      controlType: cType,
    );
  }
}