import 'package:flutter/material.dart';
import '../models/board.dart';

class GameBoardWidget extends StatelessWidget {
  final Board board;
  final bool showShips;
  final void Function(int x, int y)? onTap;

  const GameBoardWidget({
    super.key,
    required this.board,
    this.showShips = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final waterColor =
        isDark ? const Color(0xFF1E3A5F) : Colors.blue.shade100;
    final borderColor = isDark ? Colors.white24 : Colors.black26;
    final shipColor =
        isDark ? Colors.grey.shade400 : Colors.grey.shade700;

    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: board.size,
        ),
        itemCount: board.size * board.size,
        itemBuilder: (context, index) {
          final y = index ~/ board.size;
          final x = index % board.size;
          final cell = board.grid[y][x];

          Color color;
          Widget? overlay;

          switch (cell) {
            case CellState.empty:
              color = waterColor;
              break;
            case CellState.ship:
              color = showShips ? shipColor : waterColor;
              break;
            case CellState.miss:
              color = waterColor;
              overlay = const Icon(Icons.circle,
                  size: 10, color: Colors.white70);
              break;
            case CellState.hit:
              color = Colors.red.shade400;
              overlay =
                  const Icon(Icons.close, size: 18, color: Colors.white);
              break;
          }

          return GestureDetector(
            onTap: onTap != null ? () => onTap!(x, y) : null,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                border: Border.all(color: borderColor, width: 0.5),
              ),
              child: overlay != null ? Center(child: overlay) : null,
            ),
          );
        },
      ),
    );
  }
}