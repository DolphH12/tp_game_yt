import 'dart:ui';

class DoorInfo {
  DoorInfo({
    required this.area,
    required this.targetMap,
    required this.targetSpawn,
  });

  final Rect area;
  final String targetMap;
  final String targetSpawn;
}
