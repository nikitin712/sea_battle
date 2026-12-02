import 'dart:math';
import 'game_config.dart';
import 'ship.dart';

enum CellState { empty, ship, miss, hit }

enum ShootResult { miss, hit, sunk, win, invalid }

class Board {
  final GameConfig config;
  late List<List<CellState>> grid;
  final List<Ship> ships = [];

  Board(this.config) {
    _resetGrid();
  }

  int get size => config.boardSize;
  List<int> get fleetSizes => config.fleetSizes;
  bool get allShipsPlaced => ships.length == fleetSizes.length;
  int get sunkCount => ships.where((s) => s.isSunk).length;

  void _resetGrid() {
    grid = List.generate(size, (_) => List.filled(size, CellState.empty));
  }

  bool canPlaceAt(List<Point<int>> cells) {
    for (var c in cells) {
      if (c.x < 0 || c.x >= size || c.y < 0 || c.y >= size) return false;
    }
    for (var c in cells) {
      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          int nx = c.x + dx;
          int ny = c.y + dy;
          if (nx >= 0 && nx < size && ny >= 0 && ny < size) {
            if (grid[ny][nx] == CellState.ship) return false;
          }
        }
      }
    }
    return true;
  }

  void placeShip(Ship ship) {
    for (var c in ship.cells) {
      grid[c.y][c.x] = CellState.ship;
    }
    ships.add(ship);
  }

  void undoLast() {
    if (ships.isEmpty) return;
    final ship = ships.removeLast();
    for (var c in ship.cells) {
      grid[c.y][c.x] = CellState.empty;
    }
  }

  void reset() {
    _resetGrid();
    ships.clear();
  }

  List<int> remainingFleet() {
    final remaining = List<int>.from(fleetSizes);
    for (var ship in ships) {
      remaining.remove(ship.size);
    }
    return remaining;
  }

  ShootResult shoot(int x, int y) {
    if (grid[y][x] == CellState.miss || grid[y][x] == CellState.hit) {
      return ShootResult.invalid;
    }

    Ship? targetShip;
    for (final ship in ships) {
      if (ship.contains(Point(x, y))) {
        targetShip = ship;
        break;
      }
    }

    if (targetShip == null) {
      grid[y][x] = CellState.miss;
      return ShootResult.miss;
    }

    targetShip.hits.add(Point(x, y));
    grid[y][x] = CellState.hit;

    if (targetShip.isSunk) {
      if (ships.every((s) => s.isSunk)) return ShootResult.win;
      return ShootResult.sunk;
    }

    return ShootResult.hit;
  }

    /// Пытается расставить весь флот случайно.
  /// Возвращает true при успехе, false если не удалось уместить.
  bool autoPlaceFleet() {
    for (int outerTry = 0; outerTry < 30; outerTry++) {
      reset();
      if (_tryPlaceFleet()) return true;
    }
    return false;
  }

  bool _tryPlaceFleet() {
    final rng = Random();
    // Ставим сначала большие корабли — им сложнее найти место
    final sizes = List<int>.from(fleetSizes)
      ..sort((a, b) => b.compareTo(a));

    for (final shipSize in sizes) {
      bool placed = false;
      int attempts = 0;
      while (!placed && attempts < 500) {
        attempts++;
        final horizontal = rng.nextBool();
        final maxX = horizontal ? size - shipSize : size - 1;
        final maxY = horizontal ? size - 1 : size - shipSize;
        if (maxX < 0 || maxY < 0) return false;

        final x = rng.nextInt(maxX + 1);
        final y = rng.nextInt(maxY + 1);

        final cells = <Point<int>>[];
        for (int i = 0; i < shipSize; i++) {
          cells.add(Point(
            horizontal ? x + i : x,
            horizontal ? y : y + i,
          ));
        }

        if (canPlaceAt(cells)) {
          placeShip(Ship(
            size: shipSize,
            cells: cells,
            horizontal: horizontal,
          ));
          placed = true;
        }
      }
      if (!placed) return false;
    }
    return true;
  }
}