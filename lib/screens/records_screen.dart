import 'package:flutter/material.dart';
import '../models/record.dart';
import '../services/records_service.dart';

class RecordsScreen extends StatefulWidget {
  final int boardSize;
  const RecordsScreen({super.key, required this.boardSize});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  List<GameRecord>? _records;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await RecordsService.load(widget.boardSize);
    if (mounted) setState(() => _records = list);
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _formatDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$day.$month.${d.year} $hour:$minute';
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Очистить рекорды?'),
        content: Text(
            'Все рекорды для поля ${widget.boardSize}×${widget.boardSize} '
            'будут удалены. Действие необратимо.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await RecordsService.clear(widget.boardSize);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            'Рекорды ${widget.boardSize}×${widget.boardSize}'),
        actions: [
          if (_records != null && _records!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Очистить',
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: _records == null
          ? const Center(child: CircularProgressIndicator())
          : _records!.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Пока нет рекордов.\nСыграйте партию, чтобы установить первый!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _records!.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final r = _records![i];
                    final medal = i == 0
                        ? '🥇'
                        : i == 1
                            ? '🥈'
                            : i == 2
                                ? '🥉'
                                : '${i + 1}.';
                    return ListTile(
                      leading: Text(medal,
                          style: const TextStyle(fontSize: 22)),
                      title: Text(
                        _formatDuration(r.time),
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Победил Игрок ${r.winner} • ${_formatDate(r.date)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  },
                ),
    );
  }
}