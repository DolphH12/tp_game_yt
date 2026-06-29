import 'dart:ui' as ui;

import 'package:flame/components.dart';

enum PlayerAnimation {
  idleDown,
  idleLeft,
  idleRight,
  idleUp,
  walkDown,
  walkLeft,
  walkRight,
  walkUp,
}

enum PlayerDirection { down, left, right, up }

class Player extends SpriteAnimationGroupComponent<PlayerAnimation> {
  Player({
    required ui.Image idleImage,
    required ui.Image walkImage,
    required Vector2 frameSize,
  }) : super(
         size: frameSize,
         anchor: .center,
         priority: 10,
         current: PlayerAnimation.idleDown,
         animations: _createAnimations(
           idleImage: idleImage,
           walkImage: walkImage,
           frameSize: frameSize,
         ),
       );

  static const int framesPerRow = 6;

  static const int downRow = 1;
  static const int leftRow = 2;
  static const int rightRow = 3;
  static const int upRow = 0;

  final double speed = 80;

  Vector2 _movement = Vector2.zero();
  PlayerDirection _lastDirection = PlayerDirection.down;

  void move(Vector2 direction) {
    _movement = direction;
  }

  void _updateDirection(Vector2 direction) {
    if (direction.x.abs() > direction.y.abs()) {
      _lastDirection = direction.x > 0
          ? PlayerDirection.right
          : PlayerDirection.left;
    } else {
      _lastDirection = direction.y > 0
          ? PlayerDirection.down
          : PlayerDirection.up;
    }
  }

  void _playIdle() {
    switch (_lastDirection) {
      case PlayerDirection.down:
        current = PlayerAnimation.idleDown;
      case PlayerDirection.left:
        current = PlayerAnimation.idleLeft;
      case PlayerDirection.right:
        current = PlayerAnimation.idleRight;
      case PlayerDirection.up:
        current = PlayerAnimation.idleUp;
    }
  }

  void _playWalk() {
    switch (_lastDirection) {
      case PlayerDirection.down:
        current = PlayerAnimation.walkDown;
      case PlayerDirection.left:
        current = PlayerAnimation.walkLeft;
      case PlayerDirection.right:
        current = PlayerAnimation.walkRight;
      case PlayerDirection.up:
        current = PlayerAnimation.walkUp;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_movement.length == 0) {
      _playIdle();
      return;
    }

    final direction = _movement.normalized();

    position += direction * speed * dt;

    _updateDirection(direction);
    _playWalk();
  }

  static Map<PlayerAnimation, SpriteAnimation> _createAnimations({
    required ui.Image idleImage,
    required ui.Image walkImage,
    required Vector2 frameSize,
  }) {
    return {
      PlayerAnimation.idleDown: _animationFromRow(
        image: idleImage,
        row: downRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.idleLeft: _animationFromRow(
        image: idleImage,
        row: leftRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.idleRight: _animationFromRow(
        image: idleImage,
        row: rightRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.idleUp: _animationFromRow(
        image: idleImage,
        row: upRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.walkDown: _animationFromRow(
        image: walkImage,
        row: downRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.walkLeft: _animationFromRow(
        image: walkImage,
        row: leftRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.walkRight: _animationFromRow(
        image: walkImage,
        row: rightRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
      PlayerAnimation.walkUp: _animationFromRow(
        image: walkImage,
        row: upRow,
        frameSize: frameSize,
        stepTime: 0.18,
      ),
    };
  }

  static SpriteAnimation _animationFromRow({
    required ui.Image image,
    required int row,
    required Vector2 frameSize,
    required double stepTime,
  }) {
    return SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: framesPerRow,
        amountPerRow: framesPerRow,
        stepTime: stepTime,
        textureSize: frameSize,
        texturePosition: Vector2(0, row * frameSize.y),
      ),
    );
  }
}
