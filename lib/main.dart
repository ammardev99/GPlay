import 'package:flutter/material.dart';

import 'games/car_lane_dodger/gcar.dart';
import 'games/knife_hit/services/audio_service.dart';
import 'games/knife_hit/services/storage_service.dart';
import 'games/knife_hit/services/vibration_service.dart';
import 'games/memory_match/mmm.dart';
import 'games/number_merge_2048/g248.dart';
import 'games/tic_tac_toe/ttt.dart';
import 'shell/game_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init all shared services once at startup.
  // Each is safe to call even if underlying platform API is unavailable.
  await StorageService.instance.init();
  await AudioService.instance.init();
  await VibrationService.instance.init();

  // Restore user preferences into the audio service.
  AudioService.instance.soundEnabled = StorageService.instance.soundEnabled;
  AudioService.instance.musicEnabled = StorageService.instance.musicEnabled;

  // Caar Game
  await GcarStorageService.instance.init();
  await GcarAudioService.instance.init();
  await GcarVibrationService.instance.init();

  GcarAudioService.instance.soundEnabled =
      GcarStorageService.instance.soundEnabled;
  GcarAudioService.instance.musicEnabled =
      GcarStorageService.instance.musicEnabled;
  // TTT G
  await TttStorageService.instance.init();
  await TttAudioService.instance.init();
  await TttVibrationService.instance.init();
  // MMM
  await MmmStorageService.instance.init();
  await MmmAudioService.instance.init();
  await MmmVibrationService.instance.init();
//G248
await G248StorageService.instance.init();
await G248AudioService.instance.init();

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
