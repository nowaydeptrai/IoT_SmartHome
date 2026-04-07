import '../data/models/scene_log_model.dart';
import '../data/models/smart_scene_model.dart';

class SmartScenesState {
  final List<SmartSceneModel> automationScenes;
  final List<SmartSceneModel> tapToRunScenes;
  final List<SceneLogModel> logs;

  const SmartScenesState({
    required this.automationScenes,
    required this.tapToRunScenes,
    required this.logs,
  });

  SmartScenesState copyWith({
    List<SmartSceneModel>? automationScenes,
    List<SmartSceneModel>? tapToRunScenes,
    List<SceneLogModel>? logs,
  }) {
    return SmartScenesState(
      automationScenes: automationScenes ?? this.automationScenes,
      tapToRunScenes: tapToRunScenes ?? this.tapToRunScenes,
      logs: logs ?? this.logs,
    );
  }
}