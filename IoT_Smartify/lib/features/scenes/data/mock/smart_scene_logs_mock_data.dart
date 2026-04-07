import '../models/scene_log_model.dart';

class SmartSceneLogsMockData {
  static final logs = <SceneLogModel>[
    SceneLogModel(
      id: 'l1',
      sceneId: 'a1',
      sceneName: 'Turn on the AC',
      executedAt: DateTime(2024, 12, 24, 9, 41),
      success: true,
      statusText: 'Processing Succeeded',
    ),
    SceneLogModel(
      id: 'l2',
      sceneId: 'a2',
      sceneName: 'Welcome Home Automation',
      executedAt: DateTime(2024, 12, 24, 9, 40),
      success: false,
      statusText: 'Processing Failed',
    ),
    SceneLogModel(
      id: 'l3',
      sceneId: 'ttr1',
      sceneName: 'Quick Lights ON',
      executedAt: DateTime(2024, 12, 24, 9, 39),
      success: true,
      statusText: 'Processing Succeeded',
    ),
  ];
}