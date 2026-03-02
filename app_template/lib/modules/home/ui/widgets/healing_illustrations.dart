import 'dart:math';
import 'package:flutter/material.dart';

abstract class HealingIllustrationPainter extends CustomPainter {
  final double animationValue;
  final Color primaryColor;
  final bool isDark;

  HealingIllustrationPainter({
    required this.animationValue,
    required this.primaryColor,
    this.isDark = false,
  });

  @override
  bool shouldRepaint(covariant HealingIllustrationPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.isDark != isDark;
  }
}

// 1. Starry Night Painter
class StarryNightPainter extends HealingIllustrationPainter {
  StarryNightPainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();

    // Background Sky (Circular Clip)
    final radius = size.width / 2.2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    // Gradient Sky
    paint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark 
        ? [const Color(0xFF0F2027), const Color(0xFF203A43)]
        : [const Color(0xFFE0F7FA), const Color(0xFFB2EBF2)],
    ).createShader(rect);
    canvas.drawRect(rect, paint);
    paint.shader = null;

    // Stars
    final random = Random(42);
    paint.color = isDark ? Colors.white.withValues(alpha: 0.8) : Colors.white;
    for (int i = 0; i < 20; i++) {
      final x = center.dx - radius + random.nextDouble() * radius * 2;
      final y = center.dy - radius + random.nextDouble() * radius * 2;
      
      // Twinkle effect
      final twinkle = sin(animationValue * 2 * pi + i) * 0.5 + 0.5;
      final starSize = 1.0 + random.nextDouble() * 1.5 * twinkle;
      
      if ((Offset(x, y) - center).distance < radius) {
        canvas.drawCircle(Offset(x, y), starSize, paint);
      }
    }

    // Mountains
    paint.color = primaryColor.withValues(alpha: 0.3);
    final path = Path();
    path.moveTo(center.dx - radius, center.dy + radius * 0.2);
    path.quadraticBezierTo(
      center.dx - radius * 0.3, center.dy - radius * 0.1,
      center.dx, center.dy + radius * 0.3
    );
    path.quadraticBezierTo(
      center.dx + radius * 0.4, center.dy + radius * 0.1,
      center.dx + radius, center.dy + radius * 0.4
    );
    path.lineTo(center.dx + radius, center.dy + radius);
    path.lineTo(center.dx - radius, center.dy + radius);
    path.close();
    canvas.drawPath(path, paint);

    // Moon
    paint.color = isDark ? const Color(0xFFFFF176) : const Color(0xFFFFEB3B);
    final moonX = center.dx + radius * 0.5;
    final moonY = center.dy - radius * 0.5;
    canvas.drawCircle(Offset(moonX, moonY), 12, paint);

    canvas.restore();
  }
}

// 2. Floating Island Painter
class FloatingIslandPainter extends HealingIllustrationPainter {
  FloatingIslandPainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();

    // Floating Animation (Vertical Sine Wave)
    final floatY = sin(animationValue * 2 * pi) * 10;
    
    canvas.save();
    canvas.translate(0, floatY);

    // Island Base
    paint.color = const Color(0xFF8D6E63); // Brown
    final islandPath = Path();
    islandPath.moveTo(center.dx - 60, center.dy + 20);
    islandPath.quadraticBezierTo(center.dx, center.dy + 60, center.dx + 60, center.dy + 20);
    islandPath.lineTo(center.dx + 50, center.dy);
    islandPath.lineTo(center.dx - 50, center.dy);
    islandPath.close();
    canvas.drawPath(islandPath, paint);

    // Grass Top
    paint.color = const Color(0xFF81C784); // Green
    final grassPath = Path();
    grassPath.moveTo(center.dx - 55, center.dy);
    grassPath.quadraticBezierTo(center.dx, center.dy - 10, center.dx + 55, center.dy);
    grassPath.lineTo(center.dx + 50, center.dy + 5);
    grassPath.lineTo(center.dx - 50, center.dy + 5);
    grassPath.close();
    canvas.drawPath(grassPath, paint);

    // Tree Trunk
    paint.color = const Color(0xFF5D4037);
    final trunkRect = Rect.fromLTWH(center.dx - 5, center.dy - 40, 10, 40);
    canvas.drawRect(trunkRect, paint);

    // Tree Foliage
    paint.color = primaryColor.withValues(alpha: 0.6);
    canvas.drawCircle(Offset(center.dx, center.dy - 50), 25, paint);
    canvas.drawCircle(Offset(center.dx - 15, center.dy - 40), 18, paint);
    canvas.drawCircle(Offset(center.dx + 15, center.dy - 40), 18, paint);

    canvas.restore();
  }
}

// 3. Rainy Umbrella Painter
class RainyUmbrellaPainter extends HealingIllustrationPainter {
  RainyUmbrellaPainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();

    // Rain Drops
    paint.color = const Color(0xFF4FC3F7).withValues(alpha: 0.6);
    paint.strokeWidth = 2;
    final random = Random(123);
    
    for (int i = 0; i < 15; i++) {
      final x = center.dx - 60 + random.nextDouble() * 120;
      final startY = center.dy - 80 + random.nextDouble() * 160;
      final dropOffset = (startY + animationValue * 100) % 160;
      final y = center.dy - 80 + dropOffset;
      
      // Don't draw if under umbrella
      // Simple check: if y > umbrellaY and x within range
      bool underUmbrella = y > center.dy - 20 && x > center.dx - 40 && x < center.dx + 40;
      
      if (!underUmbrella) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 10), paint);
      }
    }

    // Umbrella Handle
    paint.color = isDark ? Colors.white70 : Colors.black54;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3;
    final handlePath = Path();
    handlePath.moveTo(center.dx, center.dy - 20);
    handlePath.lineTo(center.dx, center.dy + 40);
    handlePath.arcToPoint(
      Offset(center.dx - 10, center.dy + 40),
      radius: const Radius.circular(5),
      clockwise: true,
    );
    canvas.drawPath(handlePath, paint);

    // Umbrella Canopy
    paint.style = PaintingStyle.fill;
    paint.color = primaryColor;
    final canopyPath = Path();
    canopyPath.moveTo(center.dx - 50, center.dy - 10);
    canopyPath.quadraticBezierTo(center.dx, center.dy - 50, center.dx + 50, center.dy - 10);
    // Scalloped edge
    canopyPath.quadraticBezierTo(center.dx + 25, center.dy - 20, center.dx, center.dy - 10);
    canopyPath.quadraticBezierTo(center.dx - 25, center.dy - 20, center.dx - 50, center.dy - 10);
    canopyPath.close();
    canvas.drawPath(canopyPath, paint);
  }
}

// 4. Campfire Painter
class CampfirePainter extends HealingIllustrationPainter {
  CampfirePainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();

    // Logs
    paint.color = const Color(0xFF5D4037);
    paint.strokeWidth = 6;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(center.dx - 20, center.dy + 30), Offset(center.dx + 20, center.dy + 10), paint);
    canvas.drawLine(Offset(center.dx + 20, center.dy + 30), Offset(center.dx - 20, center.dy + 10), paint);

    // Flames
    // Animated using sine waves and layers
    final flameColors = [Colors.red, Colors.orange, Colors.yellow];
    
    for (int i = 0; i < 3; i++) {
      paint.color = flameColors[i].withValues(alpha: 0.8);
      paint.style = PaintingStyle.fill;
      
      final path = Path();
      final flameHeight = 40.0 - (i * 10) + sin(animationValue * 10 + i) * 5;
      final flameWidth = 30.0 - (i * 8);
      
      path.moveTo(center.dx - flameWidth / 2, center.dy + 15);
      path.quadraticBezierTo(
        center.dx - flameWidth / 4 + sin(animationValue * 5 + i) * 5, 
        center.dy - flameHeight / 2, 
        center.dx, 
        center.dy - flameHeight
      );
      path.quadraticBezierTo(
        center.dx + flameWidth / 4 - sin(animationValue * 5 + i) * 5, 
        center.dy - flameHeight / 2, 
        center.dx + flameWidth / 2, 
        center.dy + 15
      );
      path.close();
      canvas.drawPath(path, paint);
    }
    
    // Sparks
    final random = Random(42);
    paint.color = Colors.orangeAccent;
    for (int i = 0; i < 5; i++) {
      final sparkY = (center.dy - (animationValue * 50 + i * 20)) % 50;
      final sparkX = center.dx + sin(sparkY * 0.1) * 10;
      if (sparkY < 40) {
         canvas.drawCircle(Offset(sparkX, center.dy - sparkY), 1.5, paint);
      }
    }
  }
}

// 5. Paper Plane Painter
class PaperPlanePainter extends HealingIllustrationPainter {
  PaperPlanePainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();

    // Flight Path (Dashed Line)
    paint.color = primaryColor.withValues(alpha: 0.3);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2;
    paint.strokeCap = StrokeCap.round;
    
    final path = Path();
    path.moveTo(center.dx - 80, center.dy + 40);
    path.quadraticBezierTo(center.dx - 20, center.dy + 60, center.dx + 20, center.dy);
    path.quadraticBezierTo(center.dx + 60, center.dy - 60, center.dx + 80, center.dy - 80);
    
    // Draw dashed path manually or simplify
    // canvas.drawPath(path, paint); // Simplified: solid line for now

    // Plane Position Animation
    // Move along a simple curve
    final t = animationValue;
    final x = center.dx - 40 + t * 80;
    final y = center.dy + 20 - sin(t * pi) * 40 - t * 40;
    
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(-pi / 6); // Tilt up

    // Draw Plane
    paint.style = PaintingStyle.fill;
    paint.color = isDark ? Colors.white : Colors.blueGrey;
    
    final planePath = Path();
    planePath.moveTo(0, 0); // Nose
    planePath.lineTo(-20, 10); // Left Wing Tip
    planePath.lineTo(-15, 0); // Body
    planePath.lineTo(-20, -10); // Right Wing Tip
    planePath.close();
    
    canvas.drawPath(planePath, paint);
    
    canvas.restore();
  }
}

// 6. Tree Hole Illustration (Original)
class TreeHoleIllustration extends StatefulWidget {
  final Color primaryColor;
  final bool isDark;

  const TreeHoleIllustration(
      {super.key, required this.primaryColor, this.isDark = false});

  @override
  State<TreeHoleIllustration> createState() => _TreeHoleIllustrationState();
}

class _TreeHoleIllustrationState extends State<TreeHoleIllustration>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: TreeHolePainter(
            animationValue: _controller.value,
            primaryColor: widget.primaryColor,
            isDark: widget.isDark,
          ),
        );
      },
    );
  }
}

class TreeHolePainter extends HealingIllustrationPainter {
  TreeHolePainter({
    required super.animationValue,
    required super.primaryColor,
    super.isDark = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.5; // Base radius for the hole

    final paint = Paint();

    // 1. Aura / Glow (Breathing)
    // Expands and contracts slightly
    final breathe = 1.0 + (animationValue * 0.05);
    paint.color = primaryColor.withValues(alpha: isDark ? 0.1 : 0.05);
    paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, radius * 1.4 * breathe, paint);
    paint.maskFilter = null; // Reset

    // 2. Tree Rings (Abstract Lines)
    // We draw organic paths wrapping around the hole
    paint.style = PaintingStyle.stroke;
    paint.strokeCap = StrokeCap.round;

    for (int i = 0; i < 3; i++) {
      // Vary opacity and width for depth
      paint.color = primaryColor.withValues(alpha: 0.1 + (i * 0.05));
      paint.strokeWidth = 1.5 + (i * 0.5);

      final path = Path();
      // Create a slightly irregular circle
      final ringRadius = radius * (1.1 + (i * 0.15));
      final distortion = 5.0 * (1 - animationValue); // Subtle movement

      for (double angle = 0; angle <= 2 * pi; angle += pi / 18) {
        final r = ringRadius + sin(angle * 3 + i) * distortion;
        final x = center.dx + r * cos(angle);
        final y = center.dy + r * sin(angle);
        if (angle == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }

    // 3. The Deep Hole (Portal)
    // Gradient Fill
    paint.style = PaintingStyle.fill;
    paint.strokeWidth = 0;

    // Gradient colors based on theme
    final Color coreColor =
        isDark ? const Color(0xFF1A237E) : const Color(0xFF455A64);
    final Color edgeColor =
        isDark ? const Color(0xFF000000) : const Color(0xFF263238);

    final rect = Rect.fromCircle(center: center, radius: radius);
    paint.shader = RadialGradient(
      colors: [
        coreColor,
        edgeColor,
      ],
      stops: const [0.3, 1.0],
      center: Alignment.bottomRight, // Depth effect
      radius: 1.2,
    ).createShader(rect);

    // Draw irregular hole shape
    final holePath = Path();
    for (double angle = 0; angle <= 2 * pi; angle += pi / 36) {
      // Slightly irregular
      final r = radius + sin(angle * 5) * 2.0;
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      if (angle == 0) {
        holePath.moveTo(x, y);
      } else {
        holePath.lineTo(x, y);
      }
    }
    holePath.close();
    canvas.drawPath(holePath, paint);
    paint.shader = null;

    // 4. Inner Starry Particles (The Whispers)
    // Random seeds based on index
    final random = Random(42);
    paint.color = Colors.white.withValues(alpha: 0.6);
    paint.style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      // Calculate position inside the hole
      // Movement logic: float upwards gently
      final speed = 0.5 + random.nextDouble();
      final initialY = random.nextDouble() * radius * 1.5;
      final xOffset = (random.nextDouble() - 0.5) * radius * 1.2;

      // Animate Y: wrap around
      double yPos = (initialY - (animationValue * 50 * speed)) % (radius * 1.8);
      // Center Y is center.dy. Top is center.dy - radius. Bottom is center.dy + radius.
      // We map yPos to [center.dy + radius] -> [center.dy - radius]
      double finalY = center.dy + radius * 0.8 - yPos;
      double finalX = center.dx + xOffset;

      // Opacity fades at top and bottom
      double opacity = 1.0;
      if (finalY < center.dy - radius * 0.5) {
        opacity = 0.0; // Fade out top
      } else if (finalY > center.dy + radius * 0.5) {
        opacity = (finalY - (center.dy + radius * 0.5)) / (radius * 0.2);
        opacity = 1.0 - opacity.clamp(0.0, 1.0); // Fade in bottom
      }

      // Draw particle
      double size = 1.0 + random.nextDouble() * 2.0;
      paint.color = Colors.white.withValues(alpha: opacity * 0.6);
      canvas.drawCircle(Offset(finalX, finalY), size, paint);
    }

    // 5. Leaf Sprout (Hope)
    // Draw a small leaf at the edge
    paint.color = const Color(0xFF81C784); // Soft Green
    paint.style = PaintingStyle.fill;

    final leafStart = Offset(
        center.dx + radius * 0.7, center.dy + radius * 0.7); // Bottom Right
    final leafPath = Path();
    leafPath.moveTo(leafStart.dx, leafStart.dy);
    // Bezier curve for leaf shape
    leafPath.quadraticBezierTo(leafStart.dx + 10, leafStart.dy - 10,
        leafStart.dx + 20, leafStart.dy - 5);
    leafPath.quadraticBezierTo(
        leafStart.dx + 10, leafStart.dy + 5, leafStart.dx, leafStart.dy);
    leafPath.close();

    canvas.drawPath(leafPath, paint);
  }
}

class HealingIllustrationWrapper extends StatefulWidget {
  final String id;
  final Color primaryColor;
  final bool isDark;

  const HealingIllustrationWrapper({
    super.key,
    required this.id,
    required this.primaryColor,
    required this.isDark,
  });

  @override
  State<HealingIllustrationWrapper> createState() => _HealingIllustrationWrapperState();
}

class _HealingIllustrationWrapperState extends State<HealingIllustrationWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        CustomPainter painter;
        switch (widget.id) {
          case 'starry_night':
            painter = StarryNightPainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
            break;
          case 'floating_island':
            painter = FloatingIslandPainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
            break;
          case 'rainy_umbrella':
            painter = RainyUmbrellaPainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
            break;
          case 'campfire':
            painter = CampfirePainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
            break;
          case 'paper_plane':
            painter = PaperPlanePainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
            break;
          default:
            // Fallback to Starry Night if unknown
            painter = StarryNightPainter(
              animationValue: _controller.value,
              primaryColor: widget.primaryColor,
              isDark: widget.isDark,
            );
        }

        return CustomPaint(
          painter: painter,
          size: Size.infinite,
        );
      },
    );
  }
}
