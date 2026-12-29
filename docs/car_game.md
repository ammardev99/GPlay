let move next game

give me ccommand to creatre this

lib/games/car_lane_dodger/
├── gcar.dart                              # barrel
├── game/
│   ├── gcar_game.dart                     # GcarGame (FlameGame)
│   ├── gcar_state.dart                    # enum GcarState
│   └── gcar_config.dart                   # tuning constants
├── components/
│   ├── gcar_player.dart                   # player car
│   ├── gcar_obstacle.dart                 # oncoming car
│   ├── gcar_road.dart                     # scrolling road + lane stripes
│   ├── gcar_spawner.dart                  # obstacle spawner
│   └── particles/
│       └── gcar_crash_particle.dart       # burst on crash
├── services/
│   ├── gcar_audio_service.dart
│   ├── gcar_storage_service.dart
│   └── gcar_vibration_service.dart
├── ui/
│   ├── gcar_hud.dart
│   ├── gcar_start_overlay.dart
│   └── gcar_game_over_overlay.dart
└── utils/
    └── gcar_constants.dart

assets/games/car_lane_dodger/
├── audio/                # optional — fallback = silent
├── images/cars/          # optional — fallback = drawn rectangles
├── images/ui/
└── fonts/