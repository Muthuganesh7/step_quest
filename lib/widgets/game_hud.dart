import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';

class GameHUD extends StatelessWidget {
  final GameState state;
  final bool isPlaying;
  final VoidCallback onTogglePlay;

  const GameHUD({
    super.key,
    required this.state,
    required this.isPlaying,
    required this.onTogglePlay,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top bar
        Positioned(
          top: 0, left: 0, right: 0,
          child: _TopBar(state: state),
        ),
        // Bottom controls
        Positioned(
          bottom: 24, left: 0, right: 0,
          child: _BottomControls(
            state: state,
            isPlaying: isPlaying,
            onToggle: onTogglePlay,
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final GameState state;
  const _TopBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final env = kEnvironments[state.currentEnvironment]!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withOpacity(0.7), Colors.transparent],
        ),
      ),
      child: Row(
        children: [
          // Environment badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: env.accentColor.withOpacity(0.2),
              border: Border.all(color: env.accentColor.withOpacity(0.6)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(env.emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 5),
                Text(
                  env.name,
                  style: GoogleFonts.rajdhani(
                    color: env.accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Score
          _StatChip(
            icon: '⭐',
            value: state.score.toString(),
            color: const Color(0xFFFFD166),
          ),
          const SizedBox(width: 8),
          // Streak
          _StatChip(
            icon: '🔥',
            value: '${state.streak}d',
            color: const Color(0xFFFF6B6B),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String value;
  final Color color;

  const _StatChip({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.rajdhani(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final GameState state;
  final bool isPlaying;
  final VoidCallback onToggle;

  const _BottomControls({required this.state, required this.isPlaying, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step progress row
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${state.todaySteps}',
                    style: GoogleFonts.rajdhani(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'steps today',
                    style: GoogleFonts.rajdhani(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: state.dailyProgress,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(
                          state.dailyProgress >= 1.0
                              ? const Color(0xFF00E676)
                              : const Color(0xFF00B4D8),
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Goal: ${state.dailyGoal} steps',
                      style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniStat(label: 'Total', value: _formatSteps(state.totalSteps)),
              _MiniStat(label: 'Km', value: state.distanceKm.toStringAsFixed(2)),
              _MiniStat(label: 'Cal', value: state.caloriesEst.toStringAsFixed(0)),
              _MiniStat(label: 'Items', value: state.totalItemsCollected.toString()),
            ],
          ),
          const SizedBox(height: 12),
          // Play button
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isPlaying
                      ? [const Color(0xFFFF6B6B), const Color(0xFFFF4757)]
                      : [const Color(0xFF00E676), const Color(0xFF00B4D8)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (isPlaying ? const Color(0xFFFF6B6B) : const Color(0xFF00E676)).withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isPlaying ? Icons.stop_rounded : Icons.directions_walk_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPlaying ? 'STOP ADVENTURE' : 'START ADVENTURE',
                    style: GoogleFonts.rajdhani(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatSteps(int steps) {
    if (steps >= 1000) return '${(steps / 1000).toStringAsFixed(1)}k';
    return steps.toString();
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.rajdhani(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.rajdhani(color: Colors.white38, fontSize: 11),
        ),
      ],
    );
  }
}

// ─── Collectible Widget ───────────────────────────────────────────────────────

class CollectibleWidget extends StatefulWidget {
  final String emoji;
  final int points;
  final Offset position;
  final VoidCallback onTap;

  const CollectibleWidget({
    super.key,
    required this.emoji,
    required this.points,
    required this.position,
    required this.onTap,
  });

  @override
  State<CollectibleWidget> createState() => _CollectibleWidgetState();
}

class _CollectibleWidgetState extends State<CollectibleWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _bob;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _bob = Tween(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bob,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _bob.value),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.yellow.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(widget.emoji, style: const TextStyle(fontSize: 24)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${widget.points}',
                  style: GoogleFonts.rajdhani(
                    color: Colors.yellow,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Environment Transition Banner ────────────────────────────────────────────

class EnvTransitionBanner extends StatefulWidget {
  final Environment environment;

  const EnvTransitionBanner({super.key, required this.environment});

  @override
  State<EnvTransitionBanner> createState() => _EnvTransitionBannerState();
}

class _EnvTransitionBannerState extends State<EnvTransitionBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _opacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.3, curve: Curves.easeOut)),
    );
    _scale = Tween(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut),
    );
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final env = kEnvironments[widget.environment]!;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: _opacity.value,
        child: Transform.scale(
          scale: _scale.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: env.accentColor, width: 2),
              boxShadow: [
                BoxShadow(color: env.accentColor.withOpacity(0.4), blurRadius: 20, spreadRadius: 4),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('NEW AREA UNLOCKED', style: GoogleFonts.rajdhani(color: Colors.white54, fontSize: 11, letterSpacing: 2)),
                const SizedBox(height: 6),
                Text(env.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 6),
                Text(
                  env.name,
                  style: GoogleFonts.rajdhani(
                    color: env.accentColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  env.descriptions.first,
                  style: GoogleFonts.rajdhani(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
