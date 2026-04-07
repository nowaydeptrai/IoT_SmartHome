import 'package:flutter/foundation.dart';

import '../data/mock/smart_scene_logs_mock_data.dart';
import '../data/mock/smart_scenes_mock_data.dart';
import '../data/models/enums/scene_condition_type.dart';
import '../data/models/enums/smart_scene_type.dart';
import '../data/models/scene_condition_model.dart';
import '../data/models/scene_log_model.dart';
import '../data/models/smart_scene_model.dart';
import 'scene_draft.dart';
import 'smart_scenes_state.dart';

class SmartScenesController extends ChangeNotifier {
  SmartScenesState _state = SmartScenesState(
    automationScenes: SmartScenesMockData.automationScenes,
    tapToRunScenes: SmartScenesMockData.tapToRunScenes,
    logs: SmartSceneLogsMockData.logs,
  );

  SmartScenesState get state => _state;

  void toggleAutomation(String id, bool value) {
    _state = _state.copyWith(
      automationScenes: _state.automationScenes
          .map((e) => e.id == id ? e.copyWith(enabled: value) : e)
          .toList(),
    );
    notifyListeners();
  }

  void createScene(SceneDraft draft) {
    final created = SmartSceneModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: draft.name?.trim() ?? 'Untitled Scene',
      type: draft.type,
      enabled: true,
      orderIndex: draft.type == SmartSceneType.automation
          ? _state.automationScenes.length
          : _state.tapToRunScenes.length,
      conditions: List<SceneConditionModel>.from(draft.conditions),
      tasks: List.from(draft.tasks),
      style: draft.style,
    );

    if (draft.type == SmartSceneType.automation) {
      _state = _state.copyWith(
        automationScenes: [..._state.automationScenes, created],
      );
    } else {
      _state = _state.copyWith(
        tapToRunScenes: [..._state.tapToRunScenes, created],
      );
    }

    notifyListeners();
  }

  void renameScene({
    required String sceneId,
    required SmartSceneType type,
    required String newName,
  }) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    if (type == SmartSceneType.automation) {
      _state = _state.copyWith(
        automationScenes: _state.automationScenes
            .map((scene) =>
        scene.id == sceneId ? scene.copyWith(name: trimmed) : scene)
            .toList(),
      );
    } else {
      _state = _state.copyWith(
        tapToRunScenes: _state.tapToRunScenes
            .map((scene) =>
        scene.id == sceneId ? scene.copyWith(name: trimmed) : scene)
            .toList(),
      );
    }

    notifyListeners();
  }

  SmartSceneModel? getSceneById({
    required String sceneId,
    required SmartSceneType type,
  }) {
    final list = type == SmartSceneType.automation
        ? _state.automationScenes
        : _state.tapToRunScenes;

    for (final scene in list) {
      if (scene.id == sceneId) return scene;
    }
    return null;
  }

  void deleteScene(String id, SmartSceneType type) {
    if (type == SmartSceneType.automation) {
      _state = _state.copyWith(
        automationScenes:
        _state.automationScenes.where((e) => e.id != id).toList(),
      );
    } else {
      _state = _state.copyWith(
        tapToRunScenes:
        _state.tapToRunScenes.where((e) => e.id != id).toList(),
      );
    }
    notifyListeners();
  }

  void reorderScenes(SmartSceneType type, int oldIndex, int newIndex) {
    final list = type == SmartSceneType.automation
        ? [..._state.automationScenes]
        : [..._state.tapToRunScenes];

    if (newIndex > oldIndex) newIndex -= 1;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);

    final updated = list
        .asMap()
        .entries
        .map((e) => e.value.copyWith(orderIndex: e.key))
        .toList();

    if (type == SmartSceneType.automation) {
      _state = _state.copyWith(automationScenes: updated);
    } else {
      _state = _state.copyWith(tapToRunScenes: updated);
    }
    notifyListeners();
  }

  void addExecutionLog({
    required String sceneId,
    required String sceneName,
    required bool success,
    String? statusText,
  }) {
    final log = SceneLogModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      sceneId: sceneId,
      sceneName: sceneName,
      executedAt: DateTime.now(),
      success: success,
      statusText: statusText ??
          (success ? 'Processing Succeeded' : 'Processing Failed'),
    );

    _state = _state.copyWith(
      logs: [log, ..._state.logs],
    );
    notifyListeners();
  }

  SceneDraft buildTapToRunDraft() {
    final draft = SceneDraft.tapToRun();
    draft.conditions.add(
      const SceneConditionModel(
        id: 'tap_to_run_launch',
        type: SceneConditionType.tapToRunLaunch,
        title: 'Launch Tap-to-Run',
        subtitle: 'One tap to execute commands',
        payload: {},
      ),
    );
    return draft;
  }
}