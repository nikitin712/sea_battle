import 'package:flutter/material.dart';
import 'models/game_config.dart';

class AppSettings extends ChangeNotifier {
  static final AppSettings instance = AppSettings._();
  AppSettings._();

  ThemeMode _themeMode = ThemeMode.light;
  GameConfig _config = GameConfig.sevenBySeven;

  ThemeMode get themeMode => _themeMode;
  GameConfig get config => _config;

  void setThemeMode(ThemeMode m) {
    if (m == _themeMode) return;
    _themeMode = m;
    notifyListeners();
  }

  void setConfig(GameConfig c) {
    if (c == _config) return;
    _config = c;
    notifyListeners();
  }
}