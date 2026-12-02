import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'screens/start_screen.dart';

void main() => runApp(const SeaBattleApp());

class SeaBattleApp extends StatelessWidget {
  const SeaBattleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Морской бой',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: AppSettings.instance.themeMode,
          home: const StartScreen(),
        );
      },
    );
  }
}