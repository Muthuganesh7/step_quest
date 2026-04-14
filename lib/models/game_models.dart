import 'dart:ui';
import 'package:flutter/material.dart';

// ─── Environment Definitions ────────────────────────────────────────────────

enum Environment {
  forest,
  street,
  village,
  highway,
  mountain,
  beach,
}

class EnvironmentConfig {
  final String name;
  final String emoji;
  final Color skyTop;
  final Color skyBottom;
  final Color groundTop;
  final Color groundBottom;
  final Color pathColor;
  final Color accentColor;
  final List<String> descriptions;
  final int stepsRequired; // cumulative steps to unlock
  final List<String> collectibles;

  const EnvironmentConfig({
    required this.name,
    required this.emoji,
    required this.skyTop,
    required this.skyBottom,
    required this.groundTop,
    required this.groundBottom,
    required this.pathColor,
    required this.accentColor,
    required this.descriptions,
    required this.stepsRequired,
    required this.collectibles,
  });
}

const Map<Environment, EnvironmentConfig> kEnvironments = {
  Environment.forest: EnvironmentConfig(
    name: 'Enchanted Forest',
    emoji: '🌲',
    skyTop: Color(0xFF1A3A2A),
    skyBottom: Color(0xFF2D6A4F),
    groundTop: Color(0xFF1B4332),
    groundBottom: Color(0xFF081C15),
    pathColor: Color(0xFF5C4033),
    accentColor: Color(0xFF52B788),
    descriptions: ['Tall oaks tower above', 'Leaves rustle in the breeze', 'Birds sing in the canopy'],
    stepsRequired: 0,
    collectibles: ['🍎', '🍄', '🌿', '💎', '⭐'],
  ),
  Environment.street: EnvironmentConfig(
    name: 'City Streets',
    emoji: '🏙️',
    skyTop: Color(0xFF0D1B2A),
    skyBottom: Color(0xFF1F2D3D),
    groundTop: Color(0xFF2C2C3E),
    groundBottom: Color(0xFF1A1A28),
    pathColor: Color(0xFF3A3A4A),
    accentColor: Color(0xFF00B4D8),
    descriptions: ['Neon signs flicker ahead', 'The city never sleeps', 'Street lights guide your path'],
    stepsRequired: 1000,
    collectibles: ['💰', '⭐', '🔋', '💎', '🎯'],
  ),
  Environment.village: EnvironmentConfig(
    name: 'Cozy Village',
    emoji: '🏡',
    skyTop: Color(0xFF87CEEB),
    skyBottom: Color(0xFFB8E4F7),
    groundTop: Color(0xFF4A7C59),
    groundBottom: Color(0xFF2D5A3D),
    pathColor: Color(0xFF8B6914),
    accentColor: Color(0xFFFFD166),
    descriptions: ['Smoke rises from chimneys', 'Locals wave as you pass', 'The smell of fresh bread'],
    stepsRequired: 3000,
    collectibles: ['🍞', '🥕', '🌻', '💎', '⭐'],
  ),
  Environment.highway: EnvironmentConfig(
    name: 'Open Highway',
    emoji: '🛣️',
    skyTop: Color(0xFF0A0A1A),
    skyBottom: Color(0xFF1C1C3E),
    groundTop: Color(0xFF1A1A2E),
    groundBottom: Color(0xFF0A0A1A),
    pathColor: Color(0xFF2A2A3A),
    accentColor: Color(0xFFFF6B6B),
    descriptions: ['Headlights pierce the dark', 'Speed feels electric', 'The open road calls'],
    stepsRequired: 6000,
    collectibles: ['⚡', '🔥', '💎', '⭐', '🏆'],
  ),
  Environment.mountain: EnvironmentConfig(
    name: 'Mountain Pass',
    emoji: '⛰️',
    skyTop: Color(0xFF0D0D2B),
    skyBottom: Color(0xFF162032),
    groundTop: Color(0xFF4A4E69),
    groundBottom: Color(0xFF22223B),
    pathColor: Color(0xFF6B7280),
    accentColor: Color(0xFFA8DADC),
    descriptions: ['Snow caps the peaks', 'Eagles soar overhead', 'The air grows crisp and clean'],
    stepsRequired: 10000,
    collectibles: ['❄️', '💎', '🦅', '⭐', '🏔️'],
  ),
  Environment.beach: EnvironmentConfig(
    name: 'Sunset Beach',
    emoji: '🏖️',
    skyTop: Color(0xFFFF6B35),
    skyBottom: Color(0xFFFFD93D),
    groundTop: Color(0xFFF4D03F),
    groundBottom: Color(0xFFE8C84A),
    pathColor: Color(0xFFD4A853),
    accentColor: Color(0xFF3A86FF),
    descriptions: ['Waves lap at the shore', 'Seagulls cry in the distance', 'The horizon glows golden'],
    stepsRequired: 15000,
    collectibles: ['🐚', '⭐', '🦀', '💎', '🌊'],
  ),
};

// ─── Collectible Item ────────────────────────────────────────────────────────

class CollectibleItem {
  final String id;
  final String emoji;
  final int points;
  double laneX; // 0.0 to 1.0
  double pathY; // position along path (0-1, 0 = far, 1 = near)
  bool collected;

  CollectibleItem({
    required this.id,
    required this.emoji,
    required this.points,
    required this.laneX,
    required this.pathY,
    this.collected = false,
  });

  int get size => (40 + (pathY * 20)).round();
}

// ─── Achievement ─────────────────────────────────────────────────────────────

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requirement;
  final AchievementType type;
  bool unlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requirement,
    required this.type,
    this.unlocked = false,
    this.unlockedAt,
  });
}

enum AchievementType { steps, items, streak, distance, score }

final List<Achievement> kAchievements = [
  Achievement(id: 'first_steps', title: 'First Steps', description: 'Take your first 100 steps', icon: '👣', requirement: 100, type: AchievementType.steps),
  Achievement(id: 'walker', title: 'Walker', description: 'Walk 1,000 steps', icon: '🚶', requirement: 1000, type: AchievementType.steps),
  Achievement(id: 'jogger', title: 'Jogger', description: 'Walk 5,000 steps', icon: '🏃', requirement: 5000, type: AchievementType.steps),
  Achievement(id: 'runner', title: 'Runner', description: 'Walk 10,000 steps', icon: '🏃‍♂️', requirement: 10000, type: AchievementType.steps),
  Achievement(id: 'marathon', title: 'Marathoner', description: 'Walk 42,000 steps', icon: '🏅', requirement: 42000, type: AchievementType.steps),
  Achievement(id: 'collector', title: 'Collector', description: 'Collect 10 items', icon: '🎒', requirement: 10, type: AchievementType.items),
  Achievement(id: 'hoarder', title: 'Hoarder', description: 'Collect 100 items', icon: '📦', requirement: 100, type: AchievementType.items),
  Achievement(id: 'streak3', title: '3 Day Streak', description: 'Play 3 days in a row', icon: '🔥', requirement: 3, type: AchievementType.streak),
  Achievement(id: 'streak7', title: 'Week Warrior', description: 'Play 7 days in a row', icon: '🌟', requirement: 7, type: AchievementType.streak),
  Achievement(id: 'highscore', title: 'High Scorer', description: 'Reach 1,000 points', icon: '🏆', requirement: 1000, type: AchievementType.score),
];

// ─── Game State ───────────────────────────────────────────────────────────────

class GameState {
  int totalSteps;
  int todaySteps;
  int score;
  int totalItemsCollected;
  int streak;
  DateTime? lastPlayDate;
  Environment currentEnvironment;
  double caloriesBurned;
  Map<String, bool> achievements;

  GameState({
    this.totalSteps = 0,
    this.todaySteps = 0,
    this.score = 0,
    this.totalItemsCollected = 0,
    this.streak = 0,
    this.lastPlayDate,
    this.currentEnvironment = Environment.forest,
    this.caloriesBurned = 0,
    Map<String, bool>? achievements,
  }) : achievements = achievements ?? {};

  double get distanceKm => totalSteps * 0.0008; // ~0.8m per step

  Environment getEnvironmentForSteps(int steps) {
    Environment result = Environment.forest;
    for (final entry in kEnvironments.entries) {
      if (steps >= entry.value.stepsRequired) {
        result = entry.key;
      }
    }
    return result;
  }

  double get caloriesEst => totalSteps * 0.04; // ~0.04 cal/step

  int get dailyGoal => 3000;
  double get dailyProgress => (todaySteps / dailyGoal).clamp(0.0, 1.0);
}
