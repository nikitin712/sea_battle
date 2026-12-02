import 'package:flutter/material.dart';
import '../app_settings.dart';
import '../models/game_state.dart';
import 'placement_screen.dart';
import 'settings_screen.dart';
import 'records_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        final config = AppSettings.instance.config;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Морской бой'),
            actions: [
              IconButton(
                icon: const Icon(Icons.leaderboard),
                tooltip: 'Рекорды',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecordsScreen(boardSize: config.boardSize),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Настройки',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const SettingsScreen()),
                  );
                },
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.directions_boat,
                    size: 90, color: Colors.blue),
                const SizedBox(height: 20),
                const Text('Морской бой',
                    style: TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(
                  'Поле ${config.label} • ${config.totalShips} кораблей',
                  style:
                      const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlacementScreen(
                          player: 1,
                          gameState: GameState(
                              AppSettings.instance.config),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Начать игру',
                      style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 18),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}