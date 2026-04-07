class SceneStyleModel {
  final String colorHex;
  final String iconKey;

  const SceneStyleModel({
    required this.colorHex,
    required this.iconKey,
  });

  SceneStyleModel copyWith({
    String? colorHex,
    String? iconKey,
  }) {
    return SceneStyleModel(
      colorHex: colorHex ?? this.colorHex,
      iconKey: iconKey ?? this.iconKey,
    );
  }
}