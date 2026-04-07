import 'enums/smart_scene_type.dart';
import 'scene_condition_model.dart';
import 'scene_style_model.dart';
import 'scene_task_model.dart';

class SmartSceneModel {
  final String id;
  final String name;
  final SmartSceneType type;
  final bool enabled;
  final int orderIndex;
  final List<SceneConditionModel> conditions;
  final List<SceneTaskModel> tasks;
  final SceneStyleModel? style;

  const SmartSceneModel({
    required this.id,
    required this.name,
    required this.type,
    required this.enabled,
    required this.orderIndex,
    required this.conditions,
    required this.tasks,
    this.style,
  });

  SmartSceneModel copyWith({
    String? id,
    String? name,
    SmartSceneType? type,
    bool? enabled,
    int? orderIndex,
    List<SceneConditionModel>? conditions,
    List<SceneTaskModel>? tasks,
    SceneStyleModel? style,
  }) {
    return SmartSceneModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      enabled: enabled ?? this.enabled,
      orderIndex: orderIndex ?? this.orderIndex,
      conditions: conditions ?? this.conditions,
      tasks: tasks ?? this.tasks,
      style: style ?? this.style,
    );
  }
}