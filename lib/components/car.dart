import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/services.dart';
import '../game/main_game.dart';
import 'obstacle.dart';

class Car extends SpriteComponent with HasGameReference<MainGame>, KeyboardHandler, CollisionCallbacks {
  bool isDriven = false; // Флаг: сидит ли игрок в машине
  
  Vector2 velocity = Vector2.zero();
  final double moveSpeed = 300.0; // Машина едет в 2 раза быстрее игрока
  Vector2 _lastPosition = Vector2.zero();

  Car({required super.position}) : super(size: Vector2.all(64));

  @override
  Future<void> onLoad() async {
    // Точное имя твоего файла
    sprite = await game.loadSprite('vehicles/Mark 1 - Navy.png'); 
    anchor = Anchor.center;
    
    // Делаем хитбокс активным, так как машина теперь будет двигаться
    add(RectangleHitbox(collisionType: CollisionType.active));
  }

  @override
  void update(double dt) {
    _lastPosition = position.clone();
    super.update(dt);

    // Если машина пустая, код движения не выполняется
    if (!isDriven) return;

    position += velocity * dt;

    // Блокируем выезд машины за пределы карты
    if (game.mapWidth > 0 && game.mapHeight > 0) {
      position.clamp(
        Vector2(size.x / 2, size.y / 2), 
        Vector2(game.mapWidth - size.x / 2, game.mapHeight - size.y / 2), 
      );
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    // Машина врезается в препятствия (ямы/пруды) только если она едет
    if (isDriven && other is SolidObstacle) {
      position = _lastPosition;
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    // Если машина пустая, она не реагирует на кнопки
    if (!isDriven) return super.onKeyEvent(event, keysPressed);

    velocity = Vector2.zero();

    // Управление WASD
    if (keysPressed.contains(LogicalKeyboardKey.keyW) || keysPressed.contains(LogicalKeyboardKey.arrowUp)) velocity.y = -1;
    if (keysPressed.contains(LogicalKeyboardKey.keyS) || keysPressed.contains(LogicalKeyboardKey.arrowDown)) velocity.y = 1;
    if (keysPressed.contains(LogicalKeyboardKey.keyA) || keysPressed.contains(LogicalKeyboardKey.arrowLeft)) velocity.x = -1;
    if (keysPressed.contains(LogicalKeyboardKey.keyD) || keysPressed.contains(LogicalKeyboardKey.arrowRight)) velocity.x = 1;

    if (velocity.length != 0) {
      velocity.normalize();
      velocity *= moveSpeed;
    }

    // Логика выхода из машины
    if (keysPressed.contains(LogicalKeyboardKey.keyE)) {
      game.exitCar(this);
    }

    return super.onKeyEvent(event, keysPressed);
  }
}