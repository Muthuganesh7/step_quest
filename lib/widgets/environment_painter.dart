import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';

class EnvironmentPainter extends CustomPainter {
  final Environment environment;
  final Environment? nextEnvironment;
  final double pathOffset; // 0..1 looping
  final double speed;
  final int stepBurst;
  final double transitionProgress; // 0..1

  EnvironmentPainter({
    required this.environment,
    this.nextEnvironment,
    required this.pathOffset,
    required this.speed,
    required this.stepBurst,
    this.transitionProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final config = kEnvironments[environment]!;
    final w = size.width;
    final h = size.height;

    // Sky gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.center,
        colors: [config.skyTop, config.skyBottom],
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.55));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.55), skyPaint);

    // Ground
    final groundPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [config.groundTop, config.groundBottom],
      ).createShader(Rect.fromLTWH(0, h * 0.50, w, h * 0.50));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.50, w, h * 0.50), groundPaint);

    // Draw animated background elements FIRST (far layer)
    _drawAnimatedBackgroundLayer(canvas, size, config);

    // Draw environment-specific background elements
    _drawBackgroundElements(canvas, size, config);

    // Path / Road
    _drawPath(canvas, size, config);

    // Horizon line blur effect with better depth
    final horizonPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          config.skyBottom.withOpacity(0.0),
          config.skyBottom.withOpacity(0.5),
          config.groundTop.withOpacity(0.1),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.15));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.45, w, h * 0.15), horizonPaint);

    // Transition overlay
    if (transitionProgress > 0) {
      final alpha = (sin(transitionProgress * pi) * 200).round().clamp(0, 255);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = Colors.black.withAlpha(alpha),
      );
    }
  }

  void _drawAnimatedBackgroundLayer(Canvas canvas, Size size, EnvironmentConfig config) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();

    // Animated clouds (gentle animation)
    final cloudOffset = (pathOffset * 20) % w;
    for (int i = 0; i < 8; i++) {
      final cx = ((i * 90.0 + cloudOffset) % (w + 100)) - 50;
      paint.color = Colors.white.withOpacity(0.08 + (i % 3) * 0.04);
      _drawCloud(canvas, cx, h * 0.12 + (i % 3) * 15, 35, paint);
    }

    // Birds flying (slow animation)
    final birdOffset = (pathOffset * 15) % w;
    for (int i = 0; i < 3; i++) {
      final bx = ((i * 120.0 + birdOffset) % (w + 100)) - 50;
      paint.color = Colors.black.withOpacity(0.15);
      _drawBird(canvas, bx, h * 0.20 + (i * 20), 3, paint);
    }
  }

  void _drawCloud(Canvas canvas, double x, double y, double size, Paint paint) {
    canvas.drawCircle(Offset(x - size / 3, y), size / 3, paint);
    canvas.drawCircle(Offset(x, y - size / 4), size * 0.4, paint);
    canvas.drawCircle(Offset(x + size / 3, y), size / 3, paint);
  }

  void _drawBird(Canvas canvas, double x, double y, double scale, Paint paint) {
    // Simple bird silhouette
    final path = Path()
      ..moveTo(x - 8 * scale, y)
      ..lineTo(x - 4 * scale, y - 2 * scale)
      ..lineTo(x + 4 * scale, y - 2 * scale)
      ..lineTo(x + 8 * scale, y)
      ..lineTo(x + 4 * scale, y + 1 * scale)
      ..lineTo(x - 4 * scale, y + 1 * scale)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawBackgroundElements(Canvas canvas, Size size, EnvironmentConfig config) {
    final w = size.width;
    final h = size.height;
    final parallaxOffset = (pathOffset * 80) % w;

    switch (environment) {
      case Environment.forest:
        _drawForestTrees(canvas, size, parallaxOffset);
        break;
      case Environment.street:
        _drawCityBuildings(canvas, size, parallaxOffset);
        break;
      case Environment.village:
        _drawVillageHouses(canvas, size, parallaxOffset);
        break;
      case Environment.highway:
        _drawHighwayLights(canvas, size, parallaxOffset);
        break;
      case Environment.mountain:
        _drawMountains(canvas, size, parallaxOffset);
        break;
      case Environment.beach:
        _drawBeachElements(canvas, size, parallaxOffset);
        break;
    }
  }

  void _drawForestTrees(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();

    // Far distant trees (slowest parallax for depth)
    final farOffset = offset * 0.2;
    for (int i = -2; i < 8; i++) {
      final x = (i * 85.0 + farOffset) % (w + 85) - 42;
      _drawTree(canvas, x, h * 0.45, 14, 30, const Color(0xFF0D3B27), paint);
    }

    // Mid trees
    for (int i = -1; i < 8; i++) {
      final x = (i * 70.0 + offset * 0.4) % (w + 70) - 35;
      _drawTree(canvas, x, h * 0.48, 16, 38, const Color(0xFF1A4725), paint);
    }

    // Close trees (fast parallax)
    final closeOffset = offset * 0.7;
    for (int i = -1; i < 8; i++) {
      final x = (i * 55.0 + closeOffset) % (w + 55) - 27;
      _drawTree(canvas, x, h * 0.50, 14, 32, const Color(0xFF2D6A4F), paint);
    }

    // Grass and ground details
    paint.color = const Color(0xFF1B5E20).withOpacity(0.6);
    for (int i = 0; i < 20; i++) {
      final gx = (i * 35.0 + offset) % w;
      canvas.drawRect(Rect.fromLTWH(gx, h * 0.51, 8, 3), paint);
    }

    // Animated fireflies/glowing insects
    final rng = Random(42);
    for (int i = 0; i < 10; i++) {
      final fx = (rng.nextDouble() * w + offset * 0.25) % w;
      final fy = h * 0.25 + rng.nextDouble() * h * 0.2;
      final flicker = (sin((pathOffset * 80 + i) * 1.5) + 1) / 2;
      paint.color = Color.fromRGBO(255, 220, 100, flicker * 0.9);
      canvas.drawCircle(Offset(fx, fy), 2.5, paint);
      paint.color = Color.fromRGBO(255, 220, 100, flicker * 0.3);
      canvas.drawCircle(Offset(fx, fy), 6, paint);
    }

    // Mist/fog effect
    paint.color = const Color(0xFFADD8E6).withOpacity(0.05);
    for (int i = 0; i < 3; i++) {
      canvas.drawRect(Rect.fromLTWH(0, h * 0.42 + i * 8, w, 4), paint);
    }
  }

  void _drawTree(Canvas canvas, double x, double baseY, double trunk, double height, Color color, Paint paint) {
    // Trunk
    paint.color = const Color(0xFF5C3317);
    canvas.drawRect(Rect.fromLTWH(x - trunk / 4, baseY - trunk, trunk / 2, trunk), paint);
    // Canopy
    paint.color = color;
    final path = Path()
      ..moveTo(x, baseY - trunk - height)
      ..lineTo(x + trunk * 1.2, baseY - trunk * 0.3)
      ..lineTo(x - trunk * 1.2, baseY - trunk * 0.3)
      ..close();
    canvas.drawPath(path, paint);
    // Middle layer
    paint.color = color.withGreen((color.green + 20).clamp(0, 255));
    final path2 = Path()
      ..moveTo(x, baseY - trunk - height * 0.6)
      ..lineTo(x + trunk * 1.5, baseY - trunk * 0.7)
      ..lineTo(x - trunk * 1.5, baseY - trunk * 0.7)
      ..close();
    canvas.drawPath(path2, paint);
  }

  void _drawCityBuildings(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();
    final rng = Random(99);

    // Far buildings (silhouettes)
    for (int i = -1; i < 6; i++) {
      final x = (i * 85.0 + offset * 0.2) % (w + 85) - 42;
      final bH = (40 + rng.nextInt(40)).toDouble();
      paint.color = const Color(0xFF1A1A2E).withOpacity(0.7);
      canvas.drawRect(Rect.fromLTWH(x - 20, h * 0.47 - bH, 40, bH), paint);
    }

    // Mid buildings
    for (int i = -1; i < 7; i++) {
      final x = (i * 70.0 + offset * 0.4) % (w + 70) - 35;
      final bH = (50 + rng.nextInt(70)).toDouble();
      final bW = (40 + rng.nextInt(20)).toDouble();
      paint.color = Color.fromRGBO(25 + rng.nextInt(35), 25 + rng.nextInt(30), 50 + rng.nextInt(40), 1);
      canvas.drawRect(Rect.fromLTWH(x - bW / 2, h * 0.52 - bH, bW, bH), paint);

      // Windows with animated lights
      for (int wx = 0; wx < 3; wx++) {
        for (int wy = 0; wy < (bH / 14).round(); wy++) {
          final shouldLight = rng.nextDouble() > 0.3 + sin(pathOffset * 30 + wy) * 0.2;
          if (shouldLight) {
            paint.color = const Color(0xFFFFD700).withOpacity(0.8);
            canvas.drawRect(
              Rect.fromLTWH(x - bW / 2 + 5 + wx * 11, h * 0.52 - bH + 6 + wy * 13, 7, 8),
              paint,
            );
          }
        }
      }
    }

    // Street lights with glow
    for (int i = 0; i < 6; i++) {
      final lx = (i * 100.0 + offset * 0.6) % (w + 100) - 50;
      paint.color = const Color(0xFF555555);
      canvas.drawRect(Rect.fromLTWH(lx - 1.5, h * 0.52 - 55, 3, 55), paint);
      paint.color = const Color(0xFFFFE066).withOpacity(0.95);
      canvas.drawCircle(Offset(lx, h * 0.52 - 55), 5, paint);
      // Glow animation
      paint.color = const Color(0xFFFFE066).withOpacity((sin(pathOffset * 50 + i) + 1) * 0.08);
      canvas.drawCircle(Offset(lx, h * 0.52 - 55), 22, paint);
    }

    // Ground level details (shops, signs)
    paint.color = Colors.white.withOpacity(0.1);
    for (int i = 0; i < 8; i++) {
      final detailX = (i * 60.0 + offset * 0.7) % w;
      canvas.drawRect(Rect.fromLTWH(detailX - 15, h * 0.52, 30, 3), paint);
    }
  }

  void _drawVillageHouses(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();
    final rng = Random(77);

    // Sky - daytime
    for (int i = -1; i < 5; i++) {
      final x = (i * 100.0 + offset * 0.3) % (w + 100) - 50;
      final houseW = 55 + rng.nextDouble() * 20;
      final houseH = 35 + rng.nextDouble() * 20;

      // House body
      paint.color = Color.fromRGBO(220 - rng.nextInt(40), 180 - rng.nextInt(30), 140 - rng.nextInt(30), 1);
      canvas.drawRect(Rect.fromLTWH(x - houseW / 2, h * 0.52 - houseH, houseW, houseH), paint);

      // Roof
      paint.color = Color.fromRGBO(140 + rng.nextInt(40), 60 + rng.nextInt(40), 60 + rng.nextInt(20), 1);
      final roof = Path()
        ..moveTo(x, h * 0.52 - houseH - 25)
        ..lineTo(x + houseW / 2 + 8, h * 0.52 - houseH)
        ..lineTo(x - houseW / 2 - 8, h * 0.52 - houseH)
        ..close();
      canvas.drawPath(roof, paint);

      // Door and window
      paint.color = const Color(0xFF5C3317);
      canvas.drawRect(Rect.fromLTWH(x - 6, h * 0.52 - 16, 12, 16), paint);
      paint.color = const Color(0xFFADD8E6).withOpacity(0.8);
      canvas.drawRect(Rect.fromLTWH(x + 12, h * 0.52 - houseH + 8, 10, 10), paint);
    }

    // Flowers
    for (int i = 0; i < 12; i++) {
      final fx = (i * 45.0 + offset * 0.8) % w;
      final colors = [Colors.red, Colors.yellow, Colors.pink, Colors.orange];
      paint.color = colors[i % colors.length];
      canvas.drawCircle(Offset(fx, h * 0.52 + 2), 4, paint);
      paint.color = const Color(0xFF2D6A4F);
      canvas.drawRect(Rect.fromLTWH(fx - 1, h * 0.52 + 2, 2, 8), paint);
    }
  }

  void _drawHighwayLights(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();

    // Stars
    final rng = Random(55);
    for (int i = 0; i < 50; i++) {
      final sx = rng.nextDouble() * w;
      final sy = rng.nextDouble() * h * 0.45;
      final brightness = 0.4 + rng.nextDouble() * 0.6;
      paint.color = Colors.white.withOpacity(brightness);
      canvas.drawCircle(Offset(sx, sy), 1, paint);
    }

    // Moving car headlights (coming from distance)
    for (int i = 0; i < 3; i++) {
      final carX = ((i * 150.0 + offset * 3) % (w + 50)) - 25;
      final carSize = 4 + (i * 2).toDouble();
      paint.color = Colors.white.withOpacity(0.9);
      canvas.drawCircle(Offset(carX - carSize, h * 0.51), carSize / 2, paint);
      canvas.drawCircle(Offset(carX + carSize, h * 0.51), carSize / 2, paint);
      // Beam
      paint.color = Colors.white.withOpacity(0.05);
      final beamPath = Path()
        ..moveTo(carX - carSize, h * 0.51)
        ..lineTo(carX - carSize * 8, h * 0.50)
        ..lineTo(carX + carSize * 8, h * 0.50)
        ..lineTo(carX + carSize, h * 0.51)
        ..close();
      canvas.drawPath(beamPath, paint);
    }
  }

  void _drawMountains(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();

    // Far mountains
    paint.color = const Color(0xFF2A2D45);
    for (int i = -1; i < 4; i++) {
      final mx = i * w / 2.5 + (offset * 0.1) % (w / 2.5);
      _drawMountainPeak(canvas, mx, h * 0.5, w * 0.3, paint);
    }

    // Mid mountains with snow
    paint.color = const Color(0xFF3D4166);
    for (int i = -1; i < 5; i++) {
      final mx = i * w / 3 + (offset * 0.2) % (w / 3);
      _drawMountainPeak(canvas, mx, h * 0.51, w * 0.25, paint);
    }

    // Snow caps
    paint.color = Colors.white.withOpacity(0.85);
    for (int i = -1; i < 5; i++) {
      final mx = i * w / 3 + (offset * 0.2) % (w / 3);
      final peak = h * 0.51 - w * 0.12;
      final snowPath = Path()
        ..moveTo(mx, peak)
        ..lineTo(mx + w * 0.06, peak + w * 0.06)
        ..lineTo(mx - w * 0.06, peak + w * 0.06)
        ..close();
      canvas.drawPath(snowPath, paint);
    }
  }

  void _drawMountainPeak(Canvas canvas, double x, double baseY, double width, Paint paint) {
    final path = Path()
      ..moveTo(x, baseY - width * 0.6)
      ..lineTo(x + width / 2, baseY)
      ..lineTo(x - width / 2, baseY)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawBeachElements(Canvas canvas, Size size, double offset) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();

    // Ocean gradient
    paint.shader = LinearGradient(
      colors: [const Color(0xFF0096C7), const Color(0xFF0077B6)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, h * 0.35, w, h * 0.18));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.35, w, h * 0.18), paint);
    paint.shader = null;

    // Animated waves with multiple layers
    for (int waveLayer = 0; waveLayer < 5; waveLayer++) {
      final waveOffset = (offset * (1.2 + waveLayer * 0.25)) % w;
      paint.color = Colors.white.withOpacity(0.1 + waveLayer * 0.04);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.5;
      
      final wavePath = Path();
      for (double x = -w; x < w * 2; x += 15) {
        final y = h * (0.37 + waveLayer * 0.018) + 
                  sin((x + waveOffset) / 25.0) * (3 + waveLayer);
        if (x == -w) {
          wavePath.moveTo(x, y);
        } else {
          wavePath.lineTo(x, y);
        }
      }
      canvas.drawPath(wavePath, paint);
      paint.style = PaintingStyle.fill;
    }

    // Sun with animation
    paint.color = const Color(0xFFFFD166).withOpacity(0.9);
    canvas.drawCircle(Offset(w * 0.75, h * 0.15), 28, paint);
    paint.color = const Color(0xFFFFE566).withOpacity(0.25);
    canvas.drawCircle(Offset(w * 0.75, h * 0.15), 42, paint);

    // Sand texture
    paint.color = const Color(0xFFDEB887).withOpacity(0.3);
    for (int i = 0; i < 30; i++) {
      final sx = (i * 25.0 + offset * 0.3) % w;
      canvas.drawCircle(Offset(sx, h * 0.52), 3, paint);
    }

    // Palm trees
    for (int i = 0; i < 4; i++) {
      final px = (i * 150.0 + offset * 0.5) % (w + 120);
      _drawPalmTree(canvas, px, h * 0.51, paint);
    }

    // Seagulls
    for (int i = 0; i < 3; i++) {
      final gx = (i * 110.0 + offset * 0.4) % (w + 100);
      paint.color = Colors.white.withOpacity(0.6);
      _drawBird(canvas, gx, h * 0.25 + i * 15, 2.5, paint);
    }
  }

  void _drawPalmTree(Canvas canvas, double x, double baseY, Paint paint) {
    paint.color = const Color(0xFF8B6914);
    paint.style = PaintingStyle.fill;
    // Trunk (slightly curved)
    final trunkPath = Path()
      ..moveTo(x - 4, baseY)
      ..quadraticBezierTo(x + 10, baseY - 30, x + 5, baseY - 60)
      ..lineTo(x + 9, baseY - 60)
      ..quadraticBezierTo(x + 14, baseY - 30, x + 4, baseY)
      ..close();
    canvas.drawPath(trunkPath, paint);

    // Fronds
    paint.color = const Color(0xFF228B22);
    for (int f = 0; f < 5; f++) {
      final angle = (f / 5) * pi * 2;
      final frondPath = Path()
        ..moveTo(x + 7, baseY - 60)
        ..quadraticBezierTo(
          x + 7 + cos(angle) * 25, baseY - 60 + sin(angle) * 15,
          x + 7 + cos(angle) * 40, baseY - 60 + sin(angle) * 20,
        );
      final frondPaint = Paint()
        ..color = const Color(0xFF228B22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(frondPath, frondPaint);
    }
  }

  void _drawPath(Canvas canvas, Size size, EnvironmentConfig config) {
    final w = size.width;
    final h = size.height;

    // Perspective path lines
    final pathPaint = Paint()..style = PaintingStyle.fill;

    // Main road surface with better perspective
    final vanishX = w / 2;
    final vanishY = h * 0.52;

    final roadPath = Path()
      ..moveTo(vanishX - 35, vanishY)
      ..lineTo(vanishX + 35, vanishY)
      ..lineTo(w * 0.85, h)
      ..lineTo(w * 0.15, h)
      ..close();

    pathPaint.color = config.pathColor;
    canvas.drawPath(roadPath, pathPaint);

    // Road edge shadows for depth
    final edgeShadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..style = PaintingStyle.fill;
    
    final leftEdgePath = Path()
      ..moveTo(vanishX - 35, vanishY)
      ..lineTo(vanishX - 38, vanishY - 2)
      ..lineTo(w * 0.12, h - 3)
      ..lineTo(w * 0.15, h)
      ..close();
    canvas.drawPath(leftEdgePath, edgeShadowPaint);

    // Dashes with scroll offset - animate only when moving
    final markPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 12; i++) {
      final progress = ((i / 12) + pathOffset) % 1.0;
      final t = progress;
      
      if (t > 0.05 && t < 0.95) { // Only draw when visible
        final dashX = vanishX;
        final dashY = vanishY + t * (h - vanishY);
        final dashW = 6 + t * 12;
        final dashH = 8 + t * 16;
        
        canvas.drawRect(Rect.fromCenter(
          center: Offset(dashX, dashY), 
          width: dashW, 
          height: dashH
        ), markPaint);
      }
    }

    // Road edge lines with perspective
    final edgePaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    canvas.drawLine(Offset(vanishX - 35, vanishY), Offset(w * 0.15, h), edgePaint);
    canvas.drawLine(Offset(vanishX + 35, vanishY), Offset(w * 0.85, h), edgePaint);

    // Subtle lane divisions
    final lanePaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    for (int i = 1; i < 4; i++) {
      final t = i / 4.0;
      final lx1 = vanishX + (w * 0.15 - vanishX) * t;
      final ly1 = vanishY + (h - vanishY) * t;
      final lx2 = vanishX + (w * 0.85 - vanishX) * t;
      final ly2 = vanishY + (h - vanishY) * t;
      
      // Small dash marks on lane dividers
      for (int j = 0; j < 6; j++) {
        final dashProgress = ((j / 6) + pathOffset * 2) % 1.0;
        final mid = (lx1 + lx2) / 2;
        final midy = ly1 + (ly2 - ly1) * dashProgress;
        
        lanePaint.color = Colors.white.withOpacity(0.2 * dashProgress);
        canvas.drawLine(
          Offset(mid - 3, midy), 
          Offset(mid + 3, midy), 
          lanePaint
        );
      }
    }

    // Speed lines when moving (step animation)
    if (speed > 0.005) {
      final speedPaint = Paint()
        ..color = Colors.white.withOpacity(speed * 8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      
      final rng = Random(stepBurst);
      for (int i = 0; i < 8; i++) {
        final sx = w * 0.25 + rng.nextDouble() * w * 0.5;
        final sy = h * 0.55 + rng.nextDouble() * h * 0.3;
        canvas.drawLine(Offset(sx, sy - 10), Offset(sx, sy + 10), speedPaint);
      }
    }
  }

  @override
  bool shouldRepaint(EnvironmentPainter oldDelegate) =>
      oldDelegate.pathOffset != pathOffset ||
      oldDelegate.speed != speed ||
      oldDelegate.stepBurst != stepBurst ||
      oldDelegate.environment != environment;
}
