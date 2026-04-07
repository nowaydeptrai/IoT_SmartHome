import '../data/models/enums/condition_match_type.dart';
import '../data/models/enums/smart_scene_type.dart';
import '../data/models/scene_condition_model.dart';
import '../data/models/scene_style_model.dart';
import '../data/models/scene_task_model.dart';

class SceneDraft {
  SmartSceneType type;
  ConditionMatchType matchType;
  List<SceneConditionModel> conditions;
  List<SceneTaskModel> tasks;
  SceneStyleModel? style;
  String? name;

  SceneDraft({
    required this.type,
    this.matchType = ConditionMatchType.any,
    List<SceneConditionModel>? conditions,
    List<SceneTaskModel>? tasks,
    this.style,
    this.name,
  })  : conditions = List<SceneConditionModel>.from(conditions ?? []),
        tasks = List<SceneTaskModel>.from(tasks ?? []);

  factory SceneDraft.automation() {
    return SceneDraft(
      type: SmartSceneType.automation,
    );
  }

  factory SceneDraft.tapToRun() {
    return SceneDraft(
      type: SmartSceneType.tapToRun,
    );
  }
}