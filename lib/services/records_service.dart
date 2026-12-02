import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/record.dart';

class RecordsService {
  static const int maxRecords = 10;

  static String _key(int boardSize) => 'records_${boardSize}x$boardSize';

  /// Загружает список рекордов, отсортированный по возрастанию времени.
  static Future<List<GameRecord>> load(int boardSize) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(boardSize));
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = (jsonDecode(raw) as List)
          .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => a.time.compareTo(b.time));
      return list;
    } catch (_) {
      return [];
    }
  }

  /// Добавляет результат. Возвращает true, если это новый лучший результат.
  static Future<bool> addRecord(GameRecord record, int boardSize) async {
    final current = await load(boardSize);
    final bestBefore = current.isEmpty ? null : current.first.time;

    current.add(record);
    current.sort((a, b) => a.time.compareTo(b.time));
    final trimmed = current.take(maxRecords).toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(boardSize),
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );

    return bestBefore == null || record.time < bestBefore;
  }

  /// Полностью очищает рекорды для конкретного размера поля.
  static Future<void> clear(int boardSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(boardSize));
  }
}