import '../models/enums/scene_condition_type.dart';
import '../models/enums/scene_task_type.dart';
import '../models/enums/smart_scene_type.dart';
import '../models/scene_condition_model.dart';
import '../models/scene_style_model.dart';
import '../models/scene_task_model.dart';
import '../models/smart_scene_model.dart';

class SmartScenesMockData {
  static final automationScenes = <SmartSceneModel>[
    SmartSceneModel(
      id: 'a1',
      name: 'Turn on the AC',
      type: SmartSceneType.automation,
      enabled: true,
      orderIndex: 0,
      conditions: const [
        SceneConditionModel(
          id: 'c1',
          type: SceneConditionType.weatherTemperature,
          title: 'Temperature: > 20°C',
          subtitle: 'New York City',
          payload: {},
        ),
        SceneConditionModel(
          id: 'c2',
          type: SceneConditionType.weatherHumidity,
          title: 'Humidity: Dry',
          subtitle: 'New York City',
          payload: {},
        ),
      ],
      tasks: const [
        SceneTaskModel(
          id: 't1',
          type: SceneTaskType.controlSingleDevice,
          title: 'Air Conditioner',
          subtitle: 'Living Room - Function: ON',
          payload: {},
        ),
      ],
    ),
    SmartSceneModel(
      id: 'a2',
      name: 'Welcome Home Automation',
      type: SmartSceneType.automation,
      enabled: true,
      orderIndex: 1,
      conditions: const [
        SceneConditionModel(
          id: 'c3',
          type: SceneConditionType.locationArrive,
          title: 'Arrive at',
          subtitle: '701 7th Ave, New York, 10036, USA',
          payload: {},
        ),
      ],
      tasks: const [
        SceneTaskModel(
          id: 't2',
          type: SceneTaskType.selectSmartScene,
          title: 'Turn ON All the Lights',
          subtitle: 'Automation: Enable',
          payload: {},
        ),
      ],
    ),
  ];

  static final tapToRunScenes = <SmartSceneModel>[
    SmartSceneModel(
      id: 'ttr1',
      name: 'Quick Lights ON',
      type: SmartSceneType.tapToRun,
      enabled: true,
      orderIndex: 0,
      conditions: const [
        SceneConditionModel(
          id: 'tap1',
          type: SceneConditionType.tapToRunLaunch,
          title: 'Launch Tap-to-Run',
          subtitle: 'One tap to execute commands',
          payload: {},
        ),
      ],
      tasks: const [
        SceneTaskModel(
          id: 'tt1',
          type: SceneTaskType.selectSmartScene,
          title: 'Turn ON All the Lights',
          subtitle: 'Automation: Enable',
          payload: {},
        ),
      ],
      style: const SceneStyleModel(
        colorHex: '#F5A623',
        iconKey: 'sun',
      ),
    ),
    SmartSceneModel(
      id: 'ttr2',
      name: 'Bedtime Prep',
      type: SmartSceneType.tapToRun,
      enabled: true,
      orderIndex: 1,
      conditions: const [],
      tasks: const [],
      style: const SceneStyleModel(
        colorHex: '#2596E8',
        iconKey: 'moon',
      ),
    ),
  ];
}