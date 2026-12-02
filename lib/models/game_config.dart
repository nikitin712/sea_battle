class GameConfig {
  final String name;
  final int boardSize;
  final List<int> fleetSizes;

  const GameConfig({
    required this.name,
    required this.boardSize,
    required this.fleetSizes,
  });

  /// Классический набор для 7×7: 1×4, 1×3, 2×2, 3×1
  static const sevenBySeven = GameConfig(
    name: '7x7',
    boardSize: 7,
    fleetSizes: [4, 3, 2, 2, 1, 1, 1],
  );

  /// Полный флот для 10×10: 1×4, 2×3, 3×2, 4×1
  static const tenByTen = GameConfig(
    name: '10x10',
    boardSize: 10,
    fleetSizes: [4, 3, 3, 2, 2, 2, 1, 1, 1, 1],
  );

  String get label => '$boardSize×$boardSize';
  int get totalShips => fleetSizes.length;

  @override
  bool operator ==(Object other) =>
      other is GameConfig && other.name == name;

  @override
  int get hashCode => name.hashCode;
}