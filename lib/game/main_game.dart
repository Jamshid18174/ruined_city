import 'dart:ui';
import 'package:flame/experimental.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/foundation.dart';
import '../components/player.dart';
import '../components/car.dart';
import '../components/obstacle.dart';

class MainGame extends FlameGame with HasKeyboardHandlerComponents, HasCollisionDetection {
  final String levelPath;
  late TiledComponent mapComponent;

  double mapWidth = 0;
  double mapHeight = 0;

  // Поток данных для обновления UI счета во Flutter
  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);

  MainGame({required this.levelPath});

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Загружаем ресурсы из новых подкатегорий ассетов
    await images.loadAll([
      'characters/idle.png',
      'characters/run.png',
      'vehicles/Mark 1 - Navy.png',
    ]);

    // Динамическая загрузка карты Tiled
    // Динамическая загрузка карты
    mapComponent = await TiledComponent.load(
      levelPath, 
      Vector2.all(32),
      prefix: 'assets/tiles/levels/', // <--- Обязательно со слешем на конце
    );

    mapWidth = mapComponent.tileMap.map.width * 32.0;
    mapHeight = mapComponent.tileMap.map.height * 32.0;
    
    world.add(mapComponent);

    // Слой коллизий препятствий
    final collisionsLayer = mapComponent.tileMap.getLayer<ObjectGroup>('Collisions');
    if (collisionsLayer != null) {
      for (final collision in collisionsLayer.objects) {
        final obstacle = SolidObstacle(
          position: Vector2(collision.x, collision.y),
          size: Vector2(collision.width, collision.height),
        );
        world.add(obstacle);
      }
    }

    // Слой точек спавна объектов
    final spawnsLayer = mapComponent.tileMap.getLayer<ObjectGroup>('Spawns');
    if (spawnsLayer != null) {
      final playerSpawn = spawnsLayer.objects.where((obj) => obj.name == 'Player').firstOrNull;
      if (playerSpawn != null) {
        final player = Player(
          position: Vector2(playerSpawn.x, playerSpawn.y),
        );
        world.add(player);
        camera.follow(player);
        camera.setBounds(
          Rectangle.fromRect(
            Rect.fromLTWH(0, 0, mapWidth, mapHeight),
          ),
        );
        camera.viewfinder.zoom = 1.5; 
      }

      final carSpawn = spawnsLayer.objects.where((obj) => obj.name == 'PlayerCar').firstOrNull;
      if (carSpawn != null) {
        final car = Car(
          position: Vector2(carSpawn.x, carSpawn.y),
        );
        world.add(car);
      }
    }
  }

  void enterCar(Player player, Car car) {
    world.remove(player);
    car.isDriven = true;
    camera.follow(car);
  }

  void exitCar(Car car) {
    car.isDriven = false;
    car.velocity = Vector2.zero();
    
    final player = Player(
      position: car.position + Vector2(48, 0),
    ); 
    
    world.add(player);
    camera.follow(player);
  }

  // Метод для изменения очков из любой сущности (компонента) игры
  void updateScore(int points) {
    scoreNotifier.value += points;
  }

  @override
  void onRemove() {
    scoreNotifier.dispose();
    super.onRemove();
  }
}