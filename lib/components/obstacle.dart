import 'package:flame/components.dart';
import 'package:flame/collisions.dart';

class SolidObstacle extends PositionComponent {
  SolidObstacle({required super.position, required super.size}) {
    // Добавляем хитбокс. passive означает, что препятствие стоит на месте
    // и само не ищет столкновений, оно только принимает удары.
    add(RectangleHitbox(collisionType: CollisionType.passive));
  }
}