import 'board.dart';
import 'game_config.dart';

class GameState {
  final GameConfig config;
  final Board board1;
  final Board board2;

  GameState(this.config)
      : board1 = Board(config),
        board2 = Board(config);
}