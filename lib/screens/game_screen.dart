import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/game_provider.dart';
import '../providers/achievement_provider.dart';
import '../models/game_models.dart';
import '../widgets/environment_painter.dart';
import '../widgets/game_hud.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  bool _showSimPanel = false;
  late AnimationController _collectFeedbackCtrl;
  late Animation<double> _collectFeedbackAnim;

  @override
  void initState() {
    super.initState();
    _collectFeedbackCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _collectFeedbackAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _collectFeedbackCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _collectFeedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, AchievementProvider>(
      builder: (context, game, achievements, _) {
        if (!game.isLoaded) {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator(color: Color(0xFF00E676))),
          );
        }

        // Check achievements
        achievements.checkAchievements(game.state);

        final size = MediaQuery.of(context).size;
        final env = kEnvironments[game.state.currentEnvironment]!;

        // Show achievement popup
        if (achievements.newlyUnlocked.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showAchievementPopup(context, achievements.newlyUnlocked.first);
            achievements.clearNewlyUnlocked();
          });
        }

        return Scaffold(
          backgroundColor: env.skyTop,
          body: Stack(
            children: [
              // Game canvas
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: EnvironmentPainter(
                      environment: game.state.currentEnvironment,
                      pathOffset: game.pathOffset,
                      speed: game.currentSpeed,
                      stepBurst: game.stepBurst,
                    ),
                    size: size,
                  ),
                ),
              ),

              // Collectible items
              ...game.collectibles.where((c) => !c.collected).map((item) {
                // Convert path position to screen coords with perspective
                final vanishX = size.width / 2;
                final vanishY = size.height * 0.52;
                final t = item.pathY.clamp(0.0, 1.0);

                // Perspective interpolation
                final screenX = vanishX + (item.laneX - 0.5) * size.width * 0.7 * t;
                final screenY = vanishY + t * (size.height * 0.35);
                final scale = 0.3 + t * 0.7;

                if (screenY > size.height || t < 0.1) return const SizedBox.shrink();

                return Positioned(
                  left: screenX - 30 * scale,
                  top: screenY - 30 * scale,
                  child: Transform.scale(
                    scale: scale,
                    child: CollectibleWidget(
                      emoji: item.emoji,
                      points: item.points,
                      position: Offset(screenX, screenY),
                      onTap: () {
                        game.collectItem(item);
                        _collectFeedbackCtrl.forward(from: 0);
                      },
                    ),
                  ),
                );
              }),

              // Collection feedback
              if (game.lastCollectedEmoji != null)
                AnimatedBuilder(
                  animation: _collectFeedbackAnim,
                  builder: (_, __) => Positioned(
                    top: size.height * 0.35 - 40 * _collectFeedbackAnim.value,
                    left: 0, right: 0,
                    child: Opacity(
                      opacity: (1 - _collectFeedbackAnim.value * 0.8).clamp(0, 1),
                      child: Text(
                        game.lastCollectedEmoji!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 40 + _collectFeedbackAnim.value * 20),
                      ),
                    ),
                  ),
                ),

              // Env transition banner
              if (game.showEnvTransition && game.transitionEnv != null)
                Center(
                  child: EnvTransitionBanner(environment: game.transitionEnv!),
                ),

              // HUD
              GameHUD(
                state: game.state,
                isPlaying: game.isPlaying,
                onTogglePlay: () {
                  if (game.isPlaying) {
                    game.stopGame();
                  } else {
                    game.startGame(simulate: false);
                  }
                },
              ),

              // Settings / Sim panel toggle
              Positioned(
                top: 100, right: 16,
                child: Column(
                  children: [
                    _IconBtn(
                      icon: Icons.settings,
                      onTap: () => setState(() => _showSimPanel = !_showSimPanel),
                    ),
                    if (_showSimPanel) ...[
                      const SizedBox(height: 8),
                      _SimPanel(game: game),
                    ],
                  ],
                ),
              ),

              // Nav bar
              Positioned(
                bottom: 160, left: 16, right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavBtn(icon: '🏠', label: 'Home', onTap: () => Navigator.pop(context)),
                    _NavBtn(icon: '🏆', label: 'Achievements', onTap: () => _showAchievementsSheet(context)),
                    _NavBtn(icon: '📊', label: 'Stats', onTap: () => _showStatsSheet(context, game)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpeedButton(String label, String speed, GameProvider game) {
    return TextButton(
      onPressed: () => game.setSimulationSpeed(speed),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
      ),
      child: Text(label, style: GoogleFonts.rajdhani(color: Colors.white70, fontSize: 12)),
    );
  }

  void _showAchievementPopup(BuildContext context, Achievement achievement) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.transparent,
        elevation: 0,
        content: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFD166), width: 1.5),
              boxShadow: [BoxShadow(color: const Color(0xFFFFD166).withOpacity(0.3), blurRadius: 12)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(achievement.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ACHIEVEMENT UNLOCKED', style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 10, letterSpacing: 1)),
                    Text(achievement.title, style: GoogleFonts.rajdhani(color: const Color(0xFFFFD166), fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAchievementsSheet(BuildContext context) {
    final achievements = Provider.of<AchievementProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AchievementsSheet(achievements: achievements.achievements),
    );
  }

  void _showStatsSheet(BuildContext context, GameProvider game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D1B2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _StatsSheet(state: game.state),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Colors.white54, size: 20),
      ),
    );
  }
}

class _SimPanel extends StatelessWidget {
  final GameProvider game;
  const _SimPanel({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('SIM SPEED', style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 10, letterSpacing: 1)),
          const SizedBox(height: 4),
          _SpeedBtn(label: '🚶 Walk', speed: 'walk', game: game),
          _SpeedBtn(label: '🏃 Jog', speed: 'jog', game: game),
          _SpeedBtn(label: '⚡ Run', speed: 'run', game: game),
        ],
      ),
    );
  }
}

class _SpeedBtn extends StatelessWidget {
  final String label;
  final String speed;
  final GameProvider game;
  const _SpeedBtn({required this.label, required this.speed, required this.game});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => game.setSimulationSpeed(speed),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: GoogleFonts.rajdhani(color: Colors.white70, fontSize: 13)),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            Text(label, style: GoogleFonts.rajdhani(color: Colors.white60, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

// ─── Achievements Sheet ───────────────────────────────────────────────────────

class _AchievementsSheet extends StatelessWidget {
  final List<Achievement> achievements;
  const _AchievementsSheet({required this.achievements});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        Text('ACHIEVEMENTS', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: achievements.length,
            separatorBuilder: (_, __) => const Divider(color: Colors.white10, height: 1),
            itemBuilder: (_, i) {
              final ach = achievements[i];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                leading: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: ach.unlocked ? const Color(0xFFFFD166).withOpacity(0.15) : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: ach.unlocked ? const Color(0xFFFFD166) : Colors.white12,
                    ),
                  ),
                  child: Center(child: Text(
                    ach.unlocked ? ach.icon : '🔒',
                    style: TextStyle(fontSize: 22, color: ach.unlocked ? null : null),
                  )),
                ),
                title: Text(
                  ach.title,
                  style: GoogleFonts.rajdhani(
                    color: ach.unlocked ? Colors.white : Colors.white38,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  ach.description,
                  style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 12),
                ),
                trailing: ach.unlocked
                    ? const Icon(Icons.check_circle, color: Color(0xFF00E676), size: 20)
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Stats Sheet ──────────────────────────────────────────────────────────────

class _StatsSheet extends StatelessWidget {
  final GameState state;
  const _StatsSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final env = kEnvironments[state.currentEnvironment]!;
    final nextEnvEntry = _getNextEnv(state);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Text('YOUR JOURNEY', style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 20),
          // Current environment
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [env.skyTop, env.skyBottom]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: env.accentColor.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Text(env.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CURRENT ZONE', style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 10, letterSpacing: 1)),
                    Text(env.name, style: GoogleFonts.rajdhani(color: env.accentColor, fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(env.descriptions[state.totalSteps % env.descriptions.length],
                        style: GoogleFonts.rajdhani(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          if (nextEnvEntry != null) ...[
            const SizedBox(height: 12),
            // Progress to next
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Next: ${nextEnvEntry.value.emoji} ${nextEnvEntry.value.name}',
                          style: GoogleFonts.rajdhani(color: Colors.white70, fontSize: 13)),
                      Text('${nextEnvEntry.value.stepsRequired - state.totalSteps} steps away',
                          style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progressToNext(state, nextEnvEntry.value),
                      backgroundColor: Colors.white10,
                      valueColor: AlwaysStoppedAnimation(nextEnvEntry.value.accentColor),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Stats grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.4,
            children: [
              _StatCard('👣', 'Total Steps', _fmt(state.totalSteps)),
              _StatCard('📏', 'Distance', '${state.distanceKm.toStringAsFixed(2)} km'),
              _StatCard('🔥', 'Calories', '${state.caloriesEst.toStringAsFixed(0)} cal'),
              _StatCard('⭐', 'Score', state.score.toString()),
              _StatCard('🎁', 'Items', state.totalItemsCollected.toString()),
              _StatCard('🔥', 'Streak', '${state.streak} days'),
            ],
          ),
        ],
      ),
    );
  }

  MapEntry<Environment, EnvironmentConfig>? _getNextEnv(GameState state) {
    for (final entry in kEnvironments.entries) {
      if (entry.value.stepsRequired > state.totalSteps) return entry;
    }
    return null;
  }

  double _progressToNext(GameState state, EnvironmentConfig next) {
    final prev = kEnvironments[state.currentEnvironment]!.stepsRequired;
    final total = next.stepsRequired - prev;
    final progress = state.totalSteps - prev;
    return (progress / total).clamp(0.0, 1.0);
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  const _StatCard(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          Text(label, style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 10), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
