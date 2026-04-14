import 'package:flutter/material.dart';
import '../models/game_models.dart';

class AchievementProvider extends ChangeNotifier {
  final List<Achievement> _achievements = List.from(kAchievements);
  final List<Achievement> _newlyUnlocked = [];

  List<Achievement> get achievements => _achievements;
  List<Achievement> get newlyUnlocked => _newlyUnlocked;

  void checkAchievements(GameState state) {
    bool changed = false;
    for (final ach in _achievements) {
      if (ach.unlocked) continue;
      if (state.achievements[ach.id] == true) {
        ach.unlocked = true;
        continue;
      }

      bool shouldUnlock = false;
      switch (ach.type) {
        case AchievementType.steps:
          shouldUnlock = state.totalSteps >= ach.requirement;
          break;
        case AchievementType.items:
          shouldUnlock = state.totalItemsCollected >= ach.requirement;
          break;
        case AchievementType.streak:
          shouldUnlock = state.streak >= ach.requirement;
          break;
        case AchievementType.score:
          shouldUnlock = state.score >= ach.requirement;
          break;
        case AchievementType.distance:
          shouldUnlock = state.distanceKm >= ach.requirement;
          break;
      }

      if (shouldUnlock) {
        ach.unlocked = true;
        ach.unlockedAt = DateTime.now();
        state.achievements[ach.id] = true;
        _newlyUnlocked.add(ach);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearNewlyUnlocked() {
    _newlyUnlocked.clear();
    notifyListeners();
  }
}
