import 'dart:async';

import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/particles.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tp_game_yt/game/door_info.dart';

import 'player.dart';

class TpGame extends FlameGame with KeyboardEvents {
  static const String loadingOverlay = 'loading';

  static const double tileSize = 16;
  static const String initialMap = 'exterior.tmx';

  static const String objectLayerName = 'Objects';
  static const String initialSpawn = 'fuera';

  bool _isChangingMap = false;
  double _doorCooldown = 0;

  List<DoorInfo> _doors = [];

  static final Vector2 playerFrameSize = Vector2.all(80);

  final Set<LogicalKeyboardKey> _keysPressed = {};

  TiledComponent? _currentMap;
  late Player _player;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    camera.viewfinder
      ..anchor = Anchor.center
      ..zoom = 3;

    final map = await _loadMap(initialMap);

    await _loadPlayer();

    _doors = _readDoors(map);

    final spawnPosition = _findSpawnPosition(map: map, spawnName: initialSpawn);

    _player.position = spawnPosition;
    await world.add(_player);

    camera.follow(_player, snap: true);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_doorCooldown > 0) {
      _doorCooldown -= dt;
    }

    if (_isChangingMap) {
      _player.move(Vector2.zero());
      return;
    }

    _player.move(_keyboardDirection());

    _checkDoorCollision();
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _keysPressed
      ..clear()
      ..addAll(keysPressed);

    return KeyEventResult.handled;
  }

  Future<TiledComponent> _loadMap(String fileName) async {
    final map = await TiledComponent.load(
      fileName,
      Vector2.all(tileSize),
      priority: -10,
    );

    _currentMap = map;
    await world.add(map);

    return map;
  }

  Future<void> _loadPlayer() async {
    final idleImage = await images.load('player_idle.png');
    final walkImage = await images.load('player_walk.png');

    _player = Player(
      idleImage: idleImage,
      walkImage: walkImage,
      frameSize: playerFrameSize,
    );
  }

  Vector2 _keyboardDirection() {
    final direction = Vector2.zero();

    final left =
        _keysPressed.contains(LogicalKeyboardKey.keyA) ||
        _keysPressed.contains(LogicalKeyboardKey.arrowLeft);

    final right =
        _keysPressed.contains(LogicalKeyboardKey.keyD) ||
        _keysPressed.contains(LogicalKeyboardKey.arrowRight);

    final up =
        _keysPressed.contains(LogicalKeyboardKey.keyW) ||
        _keysPressed.contains(LogicalKeyboardKey.arrowUp);

    final down =
        _keysPressed.contains(LogicalKeyboardKey.keyS) ||
        _keysPressed.contains(LogicalKeyboardKey.arrowDown);

    if (left) direction.x -= 1;
    if (right) direction.x += 1;
    if (up) direction.y -= 1;
    if (down) direction.y += 1;

    return direction;
  }

  List<DoorInfo> _readDoors(TiledComponent map) {
    final objectGroup = map.tileMap.getLayer<ObjectGroup>(objectLayerName);

    if (objectGroup == null) {
      throw StateError(
        'No existe la capa de objetos "$objectLayerName" en el mapa',
      );
    }

    final doors = <DoorInfo>[];

    for (var object in objectGroup.objects) {
      final type = object.properties.getValue<String>('type');

      if (type != 'door') {
        continue;
      }

      final targetMap = object.properties.getValue<String>('targetMap');
      final targetSpawn = object.properties.getValue<String>('targetSpawn');

      if (targetMap == null || targetSpawn == null) {
        throw StateError('Una puerta necesita propiedades');
      }

      final width = object.width == 0 ? tileSize : object.width;
      final height = object.height == 0 ? tileSize : object.height;

      doors.add(
        DoorInfo(
          area: Rect.fromLTWH(object.x, object.y, width, height),
          targetMap: targetMap,
          targetSpawn: targetSpawn,
        ),
      );
    }

    return doors;
  }

  Vector2 _findSpawnPosition({
    required TiledComponent map,
    required String spawnName,
  }) {
    final objectGroup = map.tileMap.getLayer<ObjectGroup>(objectLayerName);

    if (objectGroup == null) {
      throw StateError(
        'No existe la capa de objetos "$objectLayerName" en el mapa',
      );
    }

    for (var object in objectGroup.objects) {
      final type = object.properties.getValue<String>('type');

      final isSpawn = type == 'spawn';
      final hasCorrectName = object.name == spawnName;

      if (isSpawn && hasCorrectName) {
        final width = object.width == 0 ? tileSize : object.width;
        final height = object.height == 0 ? tileSize : object.height;

        return Vector2(object.x + width / 2, object.y + height / 2);
      }
    }

    throw StateError(
      'No existe la capa de objetos "$objectLayerName" en el mapa',
    );
  }

  void _checkDoorCollision() {
    if (_doorCooldown > 0) {
      return;
    }

    final playerRect = Rect.fromCenter(
      center: Offset(_player.position.x, _player.position.y),
      width: _player.width * 0.3,
      height: _player.height * 0.3,
    );

    for (var door in _doors) {
      if (door.area.overlaps(playerRect)) {
        _changeMap(targetMap: door.targetMap, targetSpawn: door.targetSpawn);
      }

      return;
    }
  }

  Future<void> _changeMap({
    required String targetMap,
    required String targetSpawn,
  }) async {
    if (_isChangingMap) {
      return;
    }

    _isChangingMap = true;
    _player.move(Vector2.zero());

    overlays.add(loadingOverlay);

    try {
      _currentMap?.removeFromParent();

      final newMap = await _loadMap(targetMap);

      _doors = _readDoors(newMap);

      final spawnPosition = _findSpawnPosition(
        map: newMap,
        spawnName: targetSpawn,
      );

      _player.position = spawnPosition;

      camera.follow(_player, snap: true);

      _doorCooldown = 0.5;
    } finally {
      overlays.remove(loadingOverlay);
      _isChangingMap = false;
    }
  }
}
