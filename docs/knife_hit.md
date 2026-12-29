# game
>
> games/

└── knife_hit/
    ├── lib/
    │   ├── main.dart
    │   │
    │   ├── game/
    │   │   ├── knife_hit_game.dart        # FlameGame subclass, game loop
    │   │   ├── game_state.dart            # enum: menu, playing, gameOver, levelComplete
    │   │   └── game_config.dart           # speeds, sizes, difficulty curve
    │   │
    │   ├── ui/
    │   │   ├── hud.dart                   # score, remaining knives
    │   │   ├── start_screen.dart
    │   │   ├── game_over_screen.dart
    │   │   └── level_complete_overlay.dart
    │   │
    │   │
    │   ├── components/
    │   │   ├── log_target.dart            # rotating log (PositionComponent)
    │   │   ├── knife.dart                 # stuck knife (visual only)
    │   │   ├── throwable_knife.dart       # knife in flight (velocity + hit check)
    │   │   ├── knife_hit_manager.dart     # spawns, tracks, resolves hits
    │   │   └── particles/
    │   │       ├── hit_particle.dart      # spark burst on stick
    │   │       └── wood_chip.dart         # chips when knife sticks
    │   │
    │   │
    │   ├── services/
    │   │   ├── audio_service.dart         # throw / stick / fail / bgm
    │   │   ├── storage_service.dart       # high score, unlocked levels
    │   │   └── vibration_service.dart     # haptic on hit
    │   │
    │   ├── models/
    │   │   ├── level_model.dart           # rotationSpeed, knifeCount, boss flag
    │   │   └── knife_model.dart           # skin / type
    │   │
    │   └── utils/
    │       ├── angle_utils.dart           # shortest-angle diff, normalize
    │       ├── collision_utils.dart       # circle vs. point, angular separation
    │       └── constants.dart             # colors, sizes, durations
    │
    ├── assets/
    │   ├── images/
    │   │   ├── knives/knife_01.png
    │   │   ├── knives/knife_02.png
    │   │   ├── targets/log_01.png
    │   │   ├── targets/log_02.png
    │   │   ├── targets/boss_01.png
    │   │   └── ui/logo.png
    │   ├── audio/
    │   │   ├── throw.mp3
    │   │   ├── stick.mp3
    │   │   ├── fail.mp3
    │   │   └── bgm.mp3
    │   └── fonts/Poppins-Regular.ttf
    │
    ├── test/
    │   ├── angle_utils_test.dart
    │   └── collision_utils_test.dart
    │
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── .gitignore
    └── README.md
