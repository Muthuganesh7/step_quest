# 🏃 StepQuest — Fitness Adventure Game

A Flutter mobile game where your real-world steps power an immersive virtual journey through evolving environments.

---

## 🎮 Game Overview

StepQuest turns walking and running into an engaging adventure. Every step you take moves your character forward through beautiful environments — from enchanted forests to mountain passes to sunset beaches.

---

## 🗂️ Project Structure

```
lib/
├── main.dart                     # App entry, Provider setup
├── models/
│   └── game_models.dart          # GameState, Environment, Achievement, CollectibleItem
├── providers/
│   ├── game_provider.dart        # Core game logic, step processing, collectibles
│   └── achievement_provider.dart # Achievement tracking & unlocking
├── services/
│   ├── pedometer_service.dart    # Accelerometer step detection + simulation mode
│   └── storage_service.dart      # SharedPreferences persistence
├── screens/
│   ├── splash_screen.dart        # Animated loading screen
│   ├── home_screen.dart          # Dashboard: stats, world map, daily goal
│   └── game_screen.dart          # Main game: parallax world, collectibles, HUD
└── widgets/
    ├── environment_painter.dart  # CustomPainter for all 6 world environments
    └── game_hud.dart             # HUD, collectible widgets, env transition banner
```

---

## 🌍 Environments (Unlock by Steps)

| Zone              | Steps Needed | Accent Color  |
|-------------------|--------------|---------------|
| 🌲 Enchanted Forest | 0 (Start)  | Emerald Green |
| 🏙️ City Streets    | 1,000       | Cyan Blue     |
| 🏡 Cozy Village    | 3,000       | Golden Yellow |
| 🛣️ Open Highway    | 6,000       | Coral Red     |
| ⛰️ Mountain Pass   | 10,000      | Ice Blue      |
| 🏖️ Sunset Beach    | 15,000      | Ocean Blue    |

---

## ⚙️ Setup

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- Android Studio / Xcode

### Install & Run

```bash
# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build release APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

### Permissions Required

**Android** (`AndroidManifest.xml`):
- `ACTIVITY_RECOGNITION` — step counter
- `BODY_SENSORS` — accelerometer
- `VIBRATE` — haptic feedback

**iOS** (`Info.plist`):
- `NSMotionUsageDescription` — motion/step access

---

## 🏗️ Architecture

### State Management
- **Provider** for reactive UI updates
- `GameProvider` manages all gameplay: steps, speed, collectibles, environment
- `AchievementProvider` checks and unlocks achievements reactively

### Step Detection
`PedometerService` uses **accelerometer peak detection**:
1. Reads accelerometer at 20Hz
2. Calculates magnitude: `√(x² + y² + z²)`
3. Detects rising edge when magnitude > 12 m/s²
4. Minimum 300ms between steps to avoid noise

**Simulation mode** is available for testing without walking — selectable speed: Walk / Jog / Run.

### Rendering
`EnvironmentPainter` (`CustomPainter`) renders at ~60fps:
- Sky gradient fill
- Environment-specific backgrounds (trees, buildings, mountains, etc.)
- Perspective path with scrolling dashes
- Speed lines when moving fast

All background layers use **parallax offsets** (different scroll speeds) for depth.

### Game Loop
- 60fps `Timer.periodic` tick
- Path speed lerps toward target (step-driven) with decay
- Collectibles move along path with perspective scaling
- Auto-save every 50 steps

---

## 🏆 Achievements

| Achievement     | Requirement        |
|-----------------|--------------------|
| 👣 First Steps  | 100 total steps    |
| 🚶 Walker       | 1,000 steps        |
| 🏃 Jogger       | 5,000 steps        |
| 🏅 Marathoner   | 42,000 steps       |
| 🎒 Collector    | 10 items           |
| 📦 Hoarder      | 100 items          |
| 🔥 3 Day Streak | 3 consecutive days |
| 🌟 Week Warrior | 7 consecutive days |
| 🏆 High Scorer  | 1,000 score points |

---

## 🔧 Extending the Game

### Add a New Environment
In `game_models.dart`, add to `kEnvironments` map:
```dart
Environment.jungle: EnvironmentConfig(
  name: 'Jungle',
  emoji: '🌴',
  skyTop: Color(0xFF0A2E0A),
  ...
  stepsRequired: 25000,
  collectibles: ['🌺', '🦜', '💎'],
),
```
Then add a `_drawJungle()` method in `EnvironmentPainter`.

### Add a New Achievement
In `game_models.dart`:
```dart
Achievement(
  id: 'ultra',
  title: 'Ultra Runner',
  description: 'Walk 100,000 steps',
  icon: '🦸',
  requirement: 100000,
  type: AchievementType.steps,
),
```

### Enable Real Pedometer
Replace the accelerometer service with `pedometer` package:
```yaml
dependencies:
  pedometer: ^4.0.2
```
Then in `pedometer_service.dart`, subscribe to `Pedometer.stepCountStream`.

---

## 💰 Monetization Hooks

- `isPremium` flag in `GameState` — gate premium themes
- `showRewardAd()` stub in `GameProvider` — integrates with `google_mobile_ads`
- Daily goal completion screen — natural rewarded ad placement

---

## 📊 Future Enhancements

- [ ] Google/Apple Health integration for automatic step sync
- [ ] Online leaderboard with Firebase
- [ ] Friend challenges
- [ ] Seasonal events (Halloween forest, Winter beach)
- [ ] Character customization
- [ ] Ambient audio per environment (birds, traffic, waves)
- [ ] Weather effects (rain, snow particles)
- [ ] In-app shop (items, themes)

---

## 📦 Key Dependencies

| Package           | Purpose                       |
|-------------------|-------------------------------|
| `sensors_plus`    | Accelerometer for step detection |
| `shared_preferences` | Local game data persistence |
| `provider`        | State management              |
| `google_fonts`    | Rajdhani typeface             |
| `flutter_animate` | Animation helpers             |
| `audioplayers`    | Sound effects                 |
| `vibration`       | Haptic feedback               |
| `uuid`            | Unique IDs for collectibles   |

---

## 📄 License

MIT License — free to use, modify, and distribute.
