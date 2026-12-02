import 'dart:math';
import 'package:flutter/material.dart';
import '../models/board.dart';
import '../models/game_state.dart';
import '../models/ship.dart';
import '../widgets/game_board_widget.dart';
import 'pass_device_screen.dart';
import 'battle_screen.dart';

class PlacementScreen extends StatefulWidget {
  final int player;
  final GameState gameState;

  const PlacementScreen({
    super.key,
    required this.player,
    required this.gameState,
  });

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  late Board board;
  int? selectedSize;
  bool horizontal = true;

  @override
  void initState() {
    super.initState();
    board = widget.player == 1
        ? widget.gameState.board1
        : widget.gameState.board2;
    board.reset();
  }

  void _handleCellTap(int x, int y) {
    if (selectedSize == null) {
      _showMessage('Сначала выберите корабль из панели сверху');
      return;
    }

    final cells = <Point<int>>[];
    for (int i = 0; i < selectedSize!; i++) {
      cells.add(Point(
        horizontal ? x + i : x,
        horizontal ? y : y + i,
      ));
    }

    if (!board.canPlaceAt(cells)) {
      _showMessage('Здесь нельзя разместить корабль');
      return;
    }

    setState(() {
      board.placeShip(Ship(
        size: selectedSize!,
        cells: cells,
        horizontal: horizontal,
      ));
      selectedSize = null;
    });
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 1),
      ));
  }

  void _finishPlacement() {
    if (!board.allShipsPlaced) {
      _showMessage('Сначала расставьте все корабли');
      return;
    }

    if (widget.player == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PassDeviceScreen(
            nextPlayer: 2,
            gameState: widget.gameState,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BattleScreen(gameState: widget.gameState),
        ),
      );
    }
  }

  Widget _buildShipPanel() {
    final remaining = board.remainingFleet();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: remaining.isEmpty
          ? const Center(
              child: Text(
                'Все корабли расставлены!',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: remaining.map((size) {
                  final isSelected = selectedSize == size;
                  return GestureDetector(
                    onTap: () => setState(() => selectedSize = size),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.blue.shade200
                            : (isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200),
                        border: Border.all(
                          color: isSelected ? Colors.blue : Colors.grey,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: List.generate(
                          size,
                          (_) => Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                              border:
                                  Border.all(color: Colors.black26),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placed = board.ships.length;
    final total = board.fleetSizes.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Расстановка — Игрок ${widget.player}'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                'Выберите корабль сверху и тапните по полю.\n'
                'Расставлено: $placed / $total',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            _buildShipPanel(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => horizontal = !horizontal);
                },
                icon: Icon(
                    horizontal ? Icons.swap_horiz : Icons.swap_vert),
                label:
                    Text(horizontal ? 'Горизонтально' : 'Вертикально'),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GameBoardWidget(
                    board: board,
                    showShips: true,
                    onTap: _handleCellTap,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              board.autoPlaceFleet();
                              selectedSize = null;
                            });
                          },
                          icon: const Icon(Icons.shuffle),
                          label: const Text('Случайно'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: board.ships.isEmpty
                              ? null
                              : () => setState(() => board.undoLast()),
                          icon: const Icon(Icons.undo),
                          label: const Text('Отменить'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: board.allShipsPlaced
                          ? _finishPlacement
                          : null,
                      icon: const Icon(Icons.check),
                      label: const Text('Завершить расстановку'),
                      style: ElevatedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}