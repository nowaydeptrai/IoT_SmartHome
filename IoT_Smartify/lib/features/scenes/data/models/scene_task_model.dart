import 'enums/scene_task_type.dart';

class SceneTaskModel {
  final String id;
  final SceneTaskType type;
  final String title;
  final String subtitle;
  final Map<String, dynamic> payload;

  const SceneTaskModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.payload,
  });

  SceneTaskModel copyWith({
    String? id,
    SceneTaskType? type,
    String? title,
    String? subtitle,
    Map<String, dynamic>? payload,
  }) {
    return SceneTaskModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      payload: payload ?? this.payload,
    );
  }
}