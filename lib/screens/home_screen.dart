import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/game_provider.dart';
import '../models/game_models.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _floatController;
  late Animation<double> _bgAnim;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat(reverse: true);
    _floatController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);
    _floatAnim = Tween(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bgController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        if (!game.isLoaded) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D1B2A),
            body: Center(child: CircularProgressIndicator(color: Color(0xFF00E676))),
          );
        }

        final state = game.state;
        final env = kEnvironments[state.currentEnvironment]!;

        return Scaffold(
          body: AnimatedBuilder(
            animation: _bgAnim,
            builder: (_, __) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(env.skyTop, const Color(0xFF0D1B2A), _bgAnim.value)!,
                      Color.lerp(env.skyBottom, const Color(0xFF1A2744), _bgAnim.value)!,
                      Color.lerp(env.groundTop, const Color(0xFF0A1628), _bgAnim.value)!,
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildTopNav(context, state),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _buildHeroSection(state, env),
                              const SizedBox(height: 24),
                              _buildDailyProgress(state, env),
                              const SizedBox(height: 20),
                              _buildEnvironmentMap(state),
                              const SizedBox(height: 20),
                              _buildStatsRow(state),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                      _buildStartButton(context, game, env),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTopNav(BuildContext context, GameState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEPQUEST',
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              Text(
                'Fitness Adventure',
                style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 12, letterSpacing: 1),
              ),
            ],
          ),
          const Spacer(),
          // Streak badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: const Color(0xFFFF6B6B).withOpacity(0.4), blurRadius: 8)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔥', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 4),
                Text(
                  '${state.streak}',
                  style: GoogleFonts.rajdhani(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(GameState state, EnvironmentConfig env) {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _floatAnim.value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                env.accentColor.withOpacity(0.15),
                env.skyTop.withOpacity(0.3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: env.accentColor.withOpacity(0.3), width: 1.5),
          ),
          child: Column(
            children: [
              // Big environment emoji
              Text(env.emoji, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 12),
              Text(
                env.name.toUpperCase(),
                style: GoogleFonts.rajdhani(
                  color: env.accentColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                env.descriptions.first,
                style: GoogleFonts.rajdhani(color: Colors.white60, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Score highlight
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('⭐ ', style: const TextStyle(fontSize: 20)),
                  Text(
                    state.score.toString(),
                    style: GoogleFonts.rajdhani(
                      color: const Color(0xFFFFD166),
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ' pts',
                    style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 16),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyProgress(GameState state, EnvironmentConfig env) {
    final progress = state.dailyProgress;
    final isComplete = progress >= 1.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isComplete ? const Color(0xFF00E676).withOpacity(0.5) : Colors.white.withOpacity(0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'DAILY GOAL',
                style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 11, letterSpacing: 2),
              ),
              if (isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E676).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF00E676).withOpacity(0.4)),
                  ),
                  child: Text('✅ COMPLETE', style: GoogleFonts.rajdhani(color: const Color(0xFF00E676), fontSize: 11, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${state.todaySteps}',
                style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 4),
                child: Text(
                  ' / ${state.dailyGoal} steps',
                  style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Stack(
            children: [
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                height: 10,
                width: (MediaQuery.of(context).size.width - 80) * progress,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isComplete
                        ? [const Color(0xFF00E676), const Color(0xFF00B4D8)]
                        : [env.accentColor, env.accentColor.withGreen(180)],
                  ),
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [BoxShadow(color: env.accentColor.withOpacity(0.4), blurRadius: 6)],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentMap(GameState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text('WORLD MAP', style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 11, letterSpacing: 2)),
        ),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: Environment.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final env = Environment.values[i];
              final config = kEnvironments[env]!;
              final isUnlocked = state.totalSteps >= config.stepsRequired;
              final isCurrent = env == state.currentEnvironment;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 80,
                decoration: BoxDecoration(
                  gradient: isUnlocked
                      ? LinearGradient(colors: [config.skyTop, config.skyBottom])
                      : null,
                  color: isUnlocked ? null : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isCurrent
                        ? config.accentColor
                        : isUnlocked
                            ? config.accentColor.withOpacity(0.3)
                            : Colors.white.withOpacity(0.08),
                    width: isCurrent ? 2 : 1,
                  ),
                  boxShadow: isCurrent
                      ? [BoxShadow(color: config.accentColor.withOpacity(0.4), blurRadius: 10)]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isUnlocked ? config.emoji : '🔒', style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      config.name.split(' ').first,
                      style: GoogleFonts.rajdhani(
                        color: isUnlocked ? config.accentColor : Colors.white24,
                        fontSize: 10,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (!isUnlocked)
                      Text(
                        '${config.stepsRequired ~/ 1000}k',
                        style: GoogleFonts.rajdhani(color: Colors.white24, fontSize: 9),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(GameState state) {
    return Row(
      children: [
        Expanded(child: _StatTile('👣', 'Total Steps', _fmt(state.totalSteps))),
        const SizedBox(width: 10),
        Expanded(child: _StatTile('📏', 'Distance', '${state.distanceKm.toStringAsFixed(1)} km')),
        const SizedBox(width: 10),
        Expanded(child: _StatTile('🎁', 'Collected', state.totalItemsCollected.toString())),
      ],
    );
  }

  Widget _buildStartButton(BuildContext context, GameProvider game, EnvironmentConfig env) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
        ),
      ),
      child: GestureDetector(
        onTap: () async {
          await game.startGame(simulate: false);
          if (!mounted) return;
          Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
        },
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [env.accentColor, env.accentColor.withBlue(220)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: env.accentColor.withOpacity(0.5), blurRadius: 20, spreadRadius: 2),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🚀', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text(
                'BEGIN ADVENTURE',
                style: GoogleFonts.rajdhani(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return n.toString();
  }
}

class _StatTile extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  const _StatTile(this.emoji, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.rajdhani(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 10), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
