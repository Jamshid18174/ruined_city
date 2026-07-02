import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/main_game.dart';

class GameScreen extends StatefulWidget {
  final String levelPath;
  final String levelTitle;

  const GameScreen({
    required this.levelPath,
    required this.levelTitle,
    super.key,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final MainGame _game;

  @override
  void initState() {
    super.initState();
    // Создаем экземпляр игры, передавая путь к выбранной карте
    _game = MainGame(levelPath: widget.levelPath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Основной игровой холст Flame
          GameWidget(game: _game),

          // Игровой интерфейс (HUD): Отображение очков
          Positioned(
            top: 20,
            left: 20,
            child: SafeArea(
              child: ValueListenableBuilder<int>(
                valueListenable: _game.scoreNotifier,
                builder: (context, score, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Очки: $score',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Кнопка «Назад» для выхода в меню выбора уровней
          Positioned(
            top: 20,
            right: 20,
            child: SafeArea(
              child: CircleAvatar(
                backgroundColor: Colors.black.withValues(alpha: 0.7),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}