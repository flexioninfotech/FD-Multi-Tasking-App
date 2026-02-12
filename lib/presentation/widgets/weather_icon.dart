import 'package:flutter/material.dart';
import 'package:weather__charge/data/models/weather_data.dart';
import 'dart:math' as math;

class WeatherIcon extends StatefulWidget {
  final WeatherCondition condition;
  final double size;

  const WeatherIcon({
    super.key,
    required this.condition,
    this.size = 80,
  });

  @override
  State<WeatherIcon> createState() => _WeatherIconState();
}

class _WeatherIconState extends State<WeatherIcon>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_animationController, _pulseController]),
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.size, widget.size),
            painter: WeatherIconPainter(
              condition: widget.condition,
              animation: _animationController.value,
              pulse: _pulseController.value,
              primaryColor: theme.colorScheme.primary,
              secondaryColor: theme.colorScheme.secondary,
              tertiaryColor: theme.colorScheme.tertiary,
            ),
          );
        },
      ),
    );
  }
}

class WeatherIconPainter extends CustomPainter {
  final WeatherCondition condition;
  final double animation;
  final double pulse;
  final Color primaryColor;
  final Color secondaryColor;
  final Color tertiaryColor;

  WeatherIconPainter({
    required this.condition,
    required this.animation,
    required this.pulse,
    required this.primaryColor,
    required this.secondaryColor,
    required this.tertiaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    switch (condition) {
      case WeatherCondition.sunny:
        _drawSun(canvas, size, center);
        break;
      case WeatherCondition.cloudy:
        _drawClouds(canvas, size, center);
        break;
      case WeatherCondition.rainy:
        _drawRain(canvas, size, center);
        break;
      case WeatherCondition.snowy:
        _drawSnow(canvas, size, center);
        break;
      case WeatherCondition.windy:
        _drawWind(canvas, size, center);
        break;
      case WeatherCondition.thunderstorm:
        _drawThunderstorm(canvas, size, center);
        break;
    }
  }

  void _drawSun(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = tertiaryColor
      ..style = PaintingStyle.fill;

    // Sun rays
    final rayLength = size.width * 0.15;
    final rayCount = 8;
    
    for (int i = 0; i < rayCount; i++) {
      final angle = (i * 2 * math.pi / rayCount) + (animation * 2 * math.pi);
      final startRadius = size.width * 0.25;
      final endRadius = startRadius + rayLength;
      
      final start = Offset(
        center.dx + startRadius * math.cos(angle),
        center.dy + startRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + endRadius * math.cos(angle),
        center.dy + endRadius * math.sin(angle),
      );
      
      paint.strokeWidth = 3;
      paint.style = PaintingStyle.stroke;
      canvas.drawLine(start, end, paint);
    }

    // Sun circle with pulse
    final sunRadius = size.width * 0.2 * (1 + pulse * 0.1);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(center, sunRadius, paint);
    
    // Sun glow
    paint.color = tertiaryColor.withValues(alpha: 0.3 * pulse);
    canvas.drawCircle(center, sunRadius * 1.3, paint);
  }

  void _drawClouds(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = primaryColor.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    // Main cloud
    final cloudPath = Path();
    final baseY = center.dy + size.height * 0.1;
    
    // Cloud bumps
    canvas.drawCircle(Offset(center.dx - size.width * 0.15, baseY), size.width * 0.12, paint);
    canvas.drawCircle(Offset(center.dx - size.width * 0.05, baseY - size.width * 0.05), size.width * 0.15, paint);
    canvas.drawCircle(Offset(center.dx + size.width * 0.08, baseY), size.width * 0.13, paint);
    canvas.drawCircle(Offset(center.dx + size.width * 0.18, baseY + size.width * 0.02), size.width * 0.1, paint);
    
    // Cloud base
    final baseRect = Rect.fromCenter(
      center: Offset(center.dx, baseY + size.width * 0.05),
      width: size.width * 0.4,
      height: size.width * 0.15,
    );
    canvas.drawRect(baseRect, paint);

    // Second cloud (smaller, animated)
    final secondCloudOffset = Offset(
      center.dx + size.width * 0.1 * math.sin(animation * 2 * math.pi),
      center.dy - size.height * 0.1,
    );
    
    paint.color = primaryColor.withValues(alpha: 0.6);
    canvas.drawCircle(Offset(secondCloudOffset.dx - size.width * 0.08, secondCloudOffset.dy), size.width * 0.08, paint);
    canvas.drawCircle(Offset(secondCloudOffset.dx + size.width * 0.05, secondCloudOffset.dy + size.width * 0.02), size.width * 0.06, paint);
  }

  void _drawRain(Canvas canvas, Size size, Offset center) {
    // Draw clouds first
    _drawClouds(canvas, size, center);
    
    // Rain drops
    final paint = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final rainDrops = 12;
    for (int i = 0; i < rainDrops; i++) {
      final x = center.dx - size.width * 0.2 + (i * size.width * 0.4 / rainDrops);
      final animationOffset = (animation + i * 0.1) % 1.0;
      final y = center.dy + size.height * 0.15 + animationOffset * size.height * 0.3;
      
      final startY = y;
      final endY = y + size.height * 0.08;
      
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, endY),
        paint,
      );
    }
  }

  void _drawSnow(Canvas canvas, Size size, Offset center) {
    // Draw clouds first
    _drawClouds(canvas, size, center);
    
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final snowflakes = 10;
    for (int i = 0; i < snowflakes; i++) {
      final x = center.dx - size.width * 0.25 + (i * size.width * 0.5 / snowflakes);
      final animationOffset = (animation * 0.5 + i * 0.1) % 1.0;
      final y = center.dy + size.height * 0.1 + animationOffset * size.height * 0.4;
      
      // Draw snowflake
      _drawSnowflake(canvas, Offset(x, y), size.width * 0.02);
    }
  }

  void _drawSnowflake(Canvas canvas, Offset center, double size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Draw 6 lines forming snowflake
    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final end = Offset(
        center.dx + size * math.cos(angle),
        center.dy + size * math.sin(angle),
      );
      canvas.drawLine(center, end, paint);
    }
  }

  void _drawWind(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // Wind lines
    final windLines = 4;
    for (int i = 0; i < windLines; i++) {
      final y = center.dy - size.height * 0.15 + (i * size.height * 0.1);
      final animationOffset = animation + i * 0.2;
      final startX = center.dx - size.width * 0.2 + math.sin(animationOffset * 2 * math.pi) * size.width * 0.05;
      final endX = center.dx + size.width * 0.2 + math.sin(animationOffset * 2 * math.pi) * size.width * 0.05;
      
      canvas.drawLine(
        Offset(startX, y),
        Offset(endX, y),
        paint,
      );
    }
  }

  void _drawThunderstorm(Canvas canvas, Size size, Offset center) {
    // Draw clouds first
    _drawClouds(canvas, size, center);
    
    // Lightning bolt
    if (pulse > 0.7) {
      final paint = Paint()
        ..color = Colors.yellow.withValues(alpha: pulse)
        ..style = PaintingStyle.fill;

      final lightningPath = Path();
      lightningPath.moveTo(center.dx - size.width * 0.05, center.dy + size.height * 0.15);
      lightningPath.lineTo(center.dx + size.width * 0.02, center.dy + size.height * 0.15);
      lightningPath.lineTo(center.dx - size.width * 0.08, center.dy + size.height * 0.25);
      lightningPath.lineTo(center.dx - size.width * 0.02, center.dy + size.height * 0.25);
      lightningPath.lineTo(center.dx - size.width * 0.12, center.dy + size.height * 0.35);
      lightningPath.lineTo(center.dx - size.width * 0.15, center.dy + size.height * 0.35);
      lightningPath.lineTo(center.dx - size.width * 0.08, center.dy + size.height * 0.28);
      lightningPath.lineTo(center.dx - size.width * 0.15, center.dy + size.height * 0.28);
      lightningPath.close();

      canvas.drawPath(lightningPath, paint);
    }
  }

  @override
  bool shouldRepaint(covariant WeatherIconPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.pulse != pulse ||
        oldDelegate.condition != condition;
  }
}