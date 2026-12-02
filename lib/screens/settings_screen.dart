import 'package:flutter/material.dart';
import '../app_settings.dart';
import '../models/game_config.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final s = AppSettings.instance;

        return Scaffold(
          appBar: AppBar(title: const Text('Настройки')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Тема оформления',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              RadioListTile<ThemeMode>(
                title: const Text('Светлая'),
                value: ThemeMode.light,
                groupValue: s.themeMode,
                onChanged: (v) => s.setThemeMode(v!),
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Тёмная'),
                value: ThemeMode.dark,
                groupValue: s.themeMode,
                onChanged: (v) => s.setThemeMode(v!),
              ),
              RadioListTile<ThemeMode>(
                title: const Text('Как в системе'),
                value: ThemeMode.system,
                groupValue: s.themeMode,
                onChanged: (v) => s.setThemeMode(v!),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text('Размер поля',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              RadioListTile<GameConfig>(
                title: const Text('7 × 7'),
                subtitle: const Text(
                    'Классика: 1×4, 1×3, 2×2, 3×1 — всего 7 кораблей'),
                value: GameConfig.sevenBySeven,
                groupValue: s.config,
                onChanged: (v) => s.setConfig(v!),
              ),
              RadioListTile<GameConfig>(
                title: const Text('10 × 10'),
                subtitle: const Text(
                    'Полный флот: 1×4, 2×3, 3×2, 4×1 — всего 10 кораблей'),
                value: GameConfig.tenByTen,
                groupValue: s.config,
                onChanged: (v) => s.setConfig(v!),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Изменения вступают в силу при старте новой партии. '
                  'Текущая партия не сбрасывается.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}