import 'package:flutter/material.dart';
import 'package:gplay/shell/game_shell.dart';

import 'services/audio_service.dart';
import 'services/storage_service.dart';
import 'services/vibration_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await StorageService.instance.init();
  await AudioService.instance.init();
  await VibrationService.instance.init();

  // Defensive: ensure no BGM is playing at startup.
  // Helps when the app was previously killed mid-BGM (some Android
  // devices leave a MediaPlayer instance alive for a few seconds).
  await AudioService.instance.stopBgm();

  AudioService.instance.soundEnabled = StorageService.instance.soundEnabled;
  AudioService.instance.musicEnabled = StorageService.instance.musicEnabled;

  runApp(const GPlayApp());
}

class GPlayApp extends StatelessWidget {
  const GPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B6B),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0E1117),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      home: const GameShell(),
    );
  }
}
