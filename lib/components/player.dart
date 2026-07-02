import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import '../game/main_game.dart';
import 'package:flame/collisions.dart';
import 'obstacle.dart';
import 'car.dart';

// Возможные состояния персонажа
enum PlayerState { idle, run }

class Player extends SpriteAnimationGroupComponent<PlayerState> 
    with KeyboardHandler, HasGameReference<MainGame>, CollisionCallbacks {
  
  Vector2 velocity = Vector2.zero();
  final double moveSpeed = 150.0; // Скорость перемещения

  Player({required super.position}) : super(size: Vector2.all(64));

  // ПЕРЕМЕННАЯ ДОЛЖНА БЫТЬ ЗДЕСЬ (на уровне класса)
  Vector2 _lastPosition = Vector2.zero();
  Car? nearbyCar; // Ссылка на машину, если стоим рядом

  @override
  Future<void> onLoad() async {
    // Вычисляем размер одного кадра
    final frameSize = Vector2.all(64.0);

    // Загружаем анимацию Idle (Стоит)
    final idleAnimation = SpriteAnimation.fromFrameData(
      game.images.fromCache('characters/idle.png'),
      SpriteAnimationData.sequenced(
        amount: 8, // 8 кадров в строке
        stepTime: 0.1, // Скорость анимации
        textureSize: frameSize,
        texturePosition: Vector2(0, 0), // (0, 0) - читаем с первой строки
      ),
    );

    // Загружаем анимацию Run (Бежит)
    final runAnimation = SpriteAnimation.fromFrameData(
      game.images.fromCache('characters/run.png'),
      SpriteAnimationData.sequenced(
        amount: 8,
        stepTime: 0.1,
        textureSize: frameSize,
        texturePosition: Vector2(0, 0),
      ),
    );

    // Регистрируем анимации в компоненте
    animations = {
      PlayerState.idle: idleAnimation,
      PlayerState.run: runAnimation,
    };

    // Устанавливаем начальное состояние
    current = PlayerState.idle;
    
    // Центрируем якорь, чтобы координаты Tiled указывали на центр ног/тела персонажа
    anchor = Anchor.center;

    // Добавляем хитбокс только в зоне ног (размер 32x16, смещен вниз)
    add(RectangleHitbox(
      size: Vector2(32, 16),
      position: Vector2(16, 48), 
    ));
  }

  @override
  void update(double dt) {
    // Запоминаем позицию до перемещения
    _lastPosition = position.clone();
    
    super.update(dt);
    
    position += velocity * dt;
    
    // 1. Перемещаем персонажа
    position += velocity * dt;

    // 2. Блокируем выход за пределы карты
    // Проверяем, что карта уже загружена и размеры > 0
    if (game.mapWidth > 0 && game.mapHeight > 0) {
      position.clamp(
        Vector2(size.x / 2, size.y / 2), // Верхний левый угол
        Vector2(game.mapWidth - size.x / 2, game.mapHeight - size.y / 2), // Нижний правый угол
      );
    }

    // 3. Переключаем анимацию
    if (velocity.x != 0 || velocity.y != 0) {
      current = PlayerState.run;
    } else {
      current = PlayerState.idle;
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    
    // Врезаемся в препятствия
    if (other is SolidObstacle) {
      position = _lastPosition;
    } 
    // Врезаемся в пустую машину
    else if (other is Car && !other.isDriven) {
      position = _lastPosition;
      nearbyCar = other; // Запоминаем машину
    }
  }

  // Когда отходим от машины, забываем её
  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    if (other is Car) {
      nearbyCar = null;
    }
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    velocity = Vector2.zero();

    // Логика посадки в машину
    if (keysPressed.contains(LogicalKeyboardKey.keyE) && nearbyCar != null) {
      game.enterCar(this, nearbyCar!);
      return super.onKeyEvent(event, keysPressed); // Прерываем обычное движение
    }
    // Считываем нажатия клавиш для перемещения
    if (keysPressed.contains(LogicalKeyboardKey.keyW) || keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
      velocity.y = -1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyS) || keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
      velocity.y = 1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyA) || keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
      velocity.x = -1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.keyD) || keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
      velocity.x = 1;
    }

    // Нормализуем вектор, чтобы по диагонали персонаж не бежал быстрее
    if (velocity.length != 0) {
      velocity.normalize();
      velocity *= moveSpeed;
    }

    return super.onKeyEvent(event, keysPressed);
  }
}