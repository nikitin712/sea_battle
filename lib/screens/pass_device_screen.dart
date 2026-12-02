import 'package:flutter/material.dart';
import '../models/game_state.dart';
import 'placement_screen.dart';

class PassDeviceScreen extends StatelessWidget {
  final int nextPlayer;
  final GameState gameState;

  const PassDeviceScreen({
    super.key,
    required this.nextPlayer,
    required this.gameState,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.swap_horiz, size: 100, color: Colors.orange),
              const SizedBox(height: 30),
              Text('Передайте устройство\nИгроку $nextPlayer',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              const Text(
                  'Убедитесь, что предыдущий игрок не смотрит на экран',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 50),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PlacementScreen(
                        player: nextPlayer,
                        gameState: gameState,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.check_circle),
                label: Text('Я Игрок $nextPlayer, готов'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}