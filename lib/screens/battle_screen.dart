import 'dart:async';
import 'package:flutter/material.dart';
import '../models/board.dart';
import '../models/game_state.dart';
import '../models/record.dart';
import '../services/records_service.dart';
import '../widgets/game_board_widget.dart';
import 'game_over_screen.dart';

class BattleScreen extends StatefulWidget {
  final GameState gameState;
  const BattleScreen({super.key, required this.gameState});

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  int currentPlayer = 1;
  bool awaitingPass = true;
  bool _shooting = false;
  String statusMessage = '';

  // ---- Таймеры ----
  Duration _p1Time = Duration.zero;
  Duration _p2Time = Duration.zero;
  DateTime? _turnStart;
  Timer? _ticker;

  Board get ownBoard => currentPlayer == 1
      ? widget.gameState.board1
      : widget.gameState.board2;

  Board get enemyBoard => currentPlayer == 1
      ? widget.gameState.board2
      : widget.gameState.board1;

  String get currentPlayerName => 'Игрок $currentPlayer';

  /// Текущее время ходящего игрока (включая текущий отрезок, если идёт)
  Duration get _currentPlayerTime {
    final base = currentPlayer == 1 ? _p1Time : _p2Time;
    if (_turnStart == null) return base;
    return base + DateTime.now().difference(_turnStart!);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _pauseTimer() {
    if (_turnStart != null) {
      final delta = DateTime.now().difference(_turnStart!);
      if (currentPlayer == 1) {
        _p1Time += delta;
      } else {
        _p2Time += delta;
      }
      _turnStart = null;
    }
    _ticker?.cancel();
    _ticker = null;
  }

  void _resumeTimer() {
    _turnStart = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 1),
      ));
  }

  Future<void> _showShotPopup(
      String text, Color color, IconData icon) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black38,
      builder: (_) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
  }

  Future<void> _handleShot(int x, int y) async {
    if (awaitingPass || _shooting) return;
    _shooting = true;
    try {
      final result = enemyBoard.shoot(x, y);

      switch (result) {
        case ShootResult.invalid:
          _show('Сюда уже стреляли');
          return;

        case ShootResult.miss:
          await _showShotPopup(
              'Промах!', Colors.blueGrey.shade600, Icons.water_drop);
          if (!mounted) return;
          _pauseTimer();
          setState(() {
            statusMessage = '';
            currentPlayer = currentPlayer == 1 ? 2 : 1;
            awaitingPass = true;
          });
          return;

        case ShootResult.hit:
          await _showShotPopup('Попал!',
              Colors.orange.shade700, Icons.local_fire_department);
          if (!mounted) return;
          setState(() => statusMessage = 'Попадание!');
          return;

        case ShootResult.sunk:
          await _showShotPopup('Корабль потоплен!',
              Colors.red.shade700, Icons.dangerous);
          if (!mounted) return;
          setState(() => statusMessage = 'Корабль потоплен!');
          return;

        case ShootResult.win:
          await _showShotPopup(
              'Победа!', Colors.green.shade700, Icons.emoji_events);
          if (!mounted) return;
          _pauseTimer();

          final winnerTime =
              currentPlayer == 1 ? _p1Time : _p2Time;
          final record = GameRecord(
            time: winnerTime,
            date: DateTime.now(),
            boardSize: enemyBoard.size,
            winner: currentPlayer,
          );
          final isNewBest =
              await RecordsService.addRecord(record, enemyBoard.size);
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => GameOverScreen(
                winner: currentPlayer,
                time: winnerTime,
                isNewBest: isNewBest,
                boardSize: enemyBoard.size,
              ),
            ),
          );
          return;
      }
    } finally {
      _shooting = false;
    }
  }

  Widget _buildPassOverlay() {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.swap_horiz,
                  size: 100, color: Colors.orange),
              const SizedBox(height: 30),
              Text(
                'Ход $currentPlayerName',
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              const Text(
                'Передайте устройство и убедитесь,\nчто противник не смотрит на экран',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 50),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => awaitingPass = false);
                  _resumeTimer();
                },
                icon: const Icon(Icons.check_circle),
                label: Text('Я $currentPlayerName, готов'),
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

  Widget _buildStatusBar() {
    final isP1 = currentPlayer == 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isP1
        ? (isDark ? Colors.blue.shade900 : Colors.blue.shade100)
        : (isDark ? Colors.green.shade900 : Colors.green.shade100);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      color: bg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ход: $currentPlayerName',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Text(
                'Время: ${_formatDuration(_currentPlayerTime)}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Потоплено: ${enemyBoard.sunkCount} / ${enemyBoard.fleetSizes.length}',
                style: const TextStyle(fontSize: 13),
              ),
              Text(
                'Флот: ${ownBoard.sunkCount} потерь',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOwnBoard() {
    return Column(
      children: [
        const Text('Ваше поле',
            style:
                TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Expanded(
          child: Center(
            child: GameBoardWidget(board: ownBoard, showShips: true),
          ),
        ),
      ],
    );
  }

  Widget _buildEnemyBoard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          'Поле противника — тапните по клетке',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color:
                isDark ? Colors.orange.shade300 : Colors.red.shade700,
          ),
        ),
        const SizedBox(height: 2),
        Expanded(
          child: Center(
            child: GameBoardWidget(
              board: enemyBoard,
              showShips: false,
              onTap: _handleShot,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бой'),
        automaticallyImplyLeading: false,
      ),
      body: awaitingPass
          ? _buildPassOverlay()
          : SafeArea(
              child: Column(
                children: [
                  _buildStatusBar(),
                  if (statusMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        statusMessage,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: _buildEnemyBoard(),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: _buildOwnBoard(),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}