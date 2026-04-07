import 'enums/scene_condition_type.dart';

class SceneConditionModel {
  final String id;
  final SceneConditionType type;
  final String title;
  final String subtitle;
  final Map<String, dynamic> payload;

  const SceneConditionModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.payload,
  });

  SceneConditionModel copyWith({
    String? id,
    SceneConditionType? type,
    String? title,
    String? subtitle,
    Map<String, dynamic>? payload,
  }) {
    return SceneConditionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      payload: payload ?? this.payload,
    );
  }
}