import 'dart:math';

/// Корабль на поле
class Ship {
  final int size;
  final List<Point<int>> cells;
  final bool horizontal;
  final Set<Point<int>> hits = {};

  Ship({
    required this.size,
    required this.cells,
    required this.horizontal,
  });

  /// Все клетки корабля подбиты?
  bool get isSunk => hits.length >= cells.length;

  bool contains(Point<int> p) => cells.any((c) => c.x == p.x && c.y == p.y);
}