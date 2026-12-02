class GameRecord {
  final Duration time;
  final DateTime date;
  final int boardSize;
  final int winner;

  GameRecord({
    required this.time,
    required this.date,
    required this.boardSize,
    required this.winner,
  });

  Map<String, dynamic> toJson() => {
        'time_ms': time.inMilliseconds,
        'date': date.toIso8601String(),
        'board_size': boardSize,
        'winner': winner,
      };

  factory GameRecord.fromJson(Map<String, dynamic> json) => GameRecord(
        time: Duration(milliseconds: json['time_ms'] as int),
        date: DateTime.parse(json['date'] as String),
        boardSize: json['board_size'] as int,
        winner: json['winner'] as int,
      );
}