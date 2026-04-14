import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';

class StorageService {
  static const _keyTotalSteps = 'total_steps';
  static const _keyTodaySteps = 'today_steps';
  static const _keyScore = 'score';
  static const _keyItemsCollected = 'items_collected';
  static const _keyStreak = 'streak';
  static const _keyLastPlayDate = 'last_play_date';
  static const _keyAchievements = 'achievements';
  static const _keyLastStepDate = 'last_step_date';

  static StorageService? _instance;
  late SharedPreferences _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _instance!._prefs = await SharedPreferences.getInstance();
    return _instance!;
  }

  Future<GameState> loadGameState() async {
    final achievementsJson = _prefs.getString(_keyAchievements);
    Map<String, bool> achievements = {};
    if (achievementsJson != null) {
      final decoded = jsonDecode(achievementsJson) as Map<String, dynamic>;
      achievements = decoded.map((k, v) => MapEntry(k, v as bool));
    }

    final lastPlayStr = _prefs.getString(_keyLastPlayDate);
    DateTime? lastPlayDate = lastPlayStr != null ? DateTime.tryParse(lastPlayStr) : null;

    final lastStepDateStr = _prefs.getString(_keyLastStepDate);
    DateTime? lastStepDate = lastStepDateStr != null ? DateTime.tryParse(lastStepDateStr) : null;

    int todaySteps = _prefs.getInt(_keyTodaySteps) ?? 0;

    // Reset today steps if it's a new day
    if (lastStepDate != null) {
      final now = DateTime.now();
      final isNewDay = now.year != lastStepDate.year ||
          now.month != lastStepDate.month ||
          now.day != lastStepDate.day;
      if (isNewDay) {
        todaySteps = 0;
        await _prefs.setInt(_keyTodaySteps, 0);
      }
    }

    final totalSteps = _prefs.getInt(_keyTotalSteps) ?? 0;
    final state = GameState(
      totalSteps: totalSteps,
      todaySteps: todaySteps,
      score: _prefs.getInt(_keyScore) ?? 0,
      totalItemsCollected: _prefs.getInt(_keyItemsCollected) ?? 0,
      streak: _prefs.getInt(_keyStreak) ?? 0,
      lastPlayDate: lastPlayDate,
      achievements: achievements,
    );
    state.currentEnvironment = state.getEnvironmentForSteps(totalSteps);
    return state;
  }

  Future<void> saveGameState(GameState state) async {
    await _prefs.setInt(_keyTotalSteps, state.totalSteps);
    await _prefs.setInt(_keyTodaySteps, state.todaySteps);
    await _prefs.setInt(_keyScore, state.score);
    await _prefs.setInt(_keyItemsCollected, state.totalItemsCollected);
    await _prefs.setInt(_keyStreak, state.streak);
    await _prefs.setString(_keyLastStepDate, DateTime.now().toIso8601String());
    if (state.lastPlayDate != null) {
      await _prefs.setString(_keyLastPlayDate, state.lastPlayDate!.toIso8601String());
    }
    final achievementsJson = jsonEncode(state.achievements);
    await _prefs.setString(_keyAchievements, achievementsJson);
  }

  Future<void> updateStreak(GameState state) async {
    final now = DateTime.now();
    final last = state.lastPlayDate;

    if (last == null) {
      state.streak = 1;
    } else {
      final diff = now.difference(last).inDays;
      if (diff == 1) {
        state.streak += 1;
      } else if (diff > 1) {
        state.streak = 1;
      }
      // Same day: no change
    }
    state.lastPlayDate = now;
    await saveGameState(state);
  }
}
