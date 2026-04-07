class SceneLogModel {
  final String id;
  final String sceneId;
  final String sceneName;
  final DateTime executedAt;
  final bool success;
  final String statusText;

  const SceneLogModel({
    required this.id,
    required this.sceneId,
    required this.sceneName,
    required this.executedAt,
    required this.success,
    required this.statusText,
  });
}