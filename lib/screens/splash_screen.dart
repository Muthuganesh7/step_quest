import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/game_provider.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _bgCtrl;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<double> _bgRotation;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _bgRotation = Tween(begin: 0.0, end: 2 * pi).animate(_bgCtrl);

    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _logoScale = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0, 0.4)),
    );
    _textOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0.5, 1.0)),
    );

    _init();
  }

  Future<void> _init() async {
    // Start animation
    await Future.delayed(const Duration(milliseconds: 300));
    _logoCtrl.forward();

    // Load game data
    if (mounted) {
      await context.read<GameProvider>().init();
    }

    // Wait for animation
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Stack(
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _bgRotation,
            builder: (_, __) => CustomPaint(
              painter: _SplashBgPainter(rotation: _bgRotation.value),
              size: size,
            ),
          ),
          // Logo and title
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _logoCtrl,
                  builder: (_, __) => Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: const RadialGradient(
                            colors: [Color(0xFF00E676), Color(0xFF00B4D8)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00E676).withOpacity(0.5),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text('👟', style: TextStyle(fontSize: 48)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AnimatedBuilder(
                  animation: _textOpacity,
                  builder: (_, __) => Opacity(
                    opacity: _textOpacity.value,
                    child: Column(
                      children: [
                        Text(
                          'STEPQUEST',
                          style: GoogleFonts.rajdhani(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 6,
                          ),
                        ),
                        Text(
                          'Your steps. Your world.',
                          style: GoogleFonts.rajdhani(
                            color: Colors.white38,
                            fontSize: 14,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Loading indicator
          Positioned(
            bottom: 60,
            left: 0, right: 0,
            child: AnimatedBuilder(
              animation: _textOpacity,
              builder: (_, __) => Opacity(
                opacity: _textOpacity.value,
                child: Center(
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        const Color(0xFF00E676).withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBgPainter extends CustomPainter {
  final double rotation;
  _SplashBgPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke;
    final cx = size.width / 2;
    final cy = size.height / 2;

    for (int i = 0; i < 5; i++) {
      final radius = 80.0 + i * 60;
      final opacity = 0.04 + i * 0.015;
      paint.color = const Color(0xFF00E676).withOpacity(opacity);
      paint.strokeWidth = 1;
      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }

    // Rotating gradient rays
    for (int i = 0; i < 8; i++) {
      final angle = rotation + (i / 8) * 2 * pi;
      paint.color = const Color(0xFF00B4D8).withOpacity(0.03);
      paint.strokeWidth = 40;
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + cos(angle) * size.width, cy + sin(angle) * size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SplashBgPainter old) => old.rotation != rotation;
}
