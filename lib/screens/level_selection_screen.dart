import 'package:flutter/material.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Список уровней. Пути указываются относительно папки assets/tiles/
    // Список уровней. Оставляем только имена файлов.
    final List<Map<String, String>> levels = [
      {
        'title': 'Уровень 1: Разрушенный город',
        'path': 'FirstProjectFlutter.tmx', // Было 'levels/level_01.tmx'
      },
      {
        'title': 'Уровень 2: Окраина',
        'path': 'level_02.tmx', // Было 'levels/level_02.tmx'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор уровня'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24.0),
        itemCount: levels.length,
        itemBuilder: (context, index) {
          final level = levels[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 10),
            color: const Color(0xFF2A2A2A),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              title: Text(
                level['title']!,
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
              trailing: const Icon(Icons.play_arrow, color: Colors.blue, size: 30),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GameScreen(
                      levelPath: level['path']!,
                      levelTitle: level['title']!,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}