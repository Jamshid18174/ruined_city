import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Container(
          // Используем constraints для ограничения ширины
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Звуковые эффекты', style: TextStyle(fontSize: 18)),
                value: true,
                onChanged: (bool value) {},
              ),
              SwitchListTile(
                title: const Text('Музыка', style: TextStyle(fontSize: 18)),
                value: false,
                onChanged: (bool value) {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}