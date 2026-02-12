import 'package:flutter/material.dart';
import 'dart:math' as math;

class AnimatedBattery extends StatefulWidget {
  final int level;
  final bool isCharging;
  final double size;

  const AnimatedBattery({
    super.key,
    required this.level,
    required this.isCharging,
    this.size = 80,
  });

  @override
  State<AnimatedBattery> createState() => _AnimatedBatteryState();
}

class _AnimatedBatteryState extends State<AnimatedBattery>
    with TickerProviderStateMixin {
  late AnimationController _levelController;
  late AnimationController _chargingController;
  late Animation<double> _levelAnimation;
  late Animation<double> _chargingAnimation;

  @override
  void initState() {
    super.initState();
    _levelController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _chargingController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _levelAnimation = Tween<double>(
      begin: 0,
      end: widget.level / 100,
    ).animate(CurvedAnimation(
      parent: _levelController,
      curve: Curves.elasticOut,
    ));

    _chargingAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _chargingController,
      curve: Curves.easeInOut,
    ));

    _levelController.forward();
    if (widget.isCharging) {
      _chargingController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedBattery oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.level != widget.level) {
      _levelAnimation = Tween<double>(
        begin: oldWidget.level / 100,
        end: widget.level / 100,
      ).animate(CurvedAnimation(
        parent: _levelController,
        curve: Curves.elasticOut,
      ));
      _levelController.reset();
      _levelController.forward();
    }

    if (oldWidget.isCharging != widget.isCharging) {
      if (widget.isCharging) {
        _chargingController.repeat(reverse: true);
      } else {
        _chargingController.stop();
        _chargingController.reset();
      }
    }
  }

  @override
  void dispose() {
    _levelController.dispose();
    _chargingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return SizedBox(
      width: widget.size,
      height: widget.size * 0.6,
      child: AnimatedBuilder(
        animation: Listenable.merge([_levelController, _chargingController]),
        builder: (context, child) {
          return CustomPaint(
            size: Size(widget.size, widget.size * 0.6),
            painter: BatteryPainter(
              level: _levelAnimation.value,
              isCharging: widget.isCharging,
              chargingAnimation: _chargingAnimation.value,
              primaryColor: theme.colorScheme.primary,
              secondaryColor: theme.colorScheme.secondary,
              surfaceColor: theme.colorScheme.surface,
              onSurfaceColor: theme.colorScheme.onSurface,
            ),
          );
        },
      ),
    );
  }
}

class BatteryPainter extends CustomPainter {
  final double level;
  final bool isCharging;
  final double chargingAnimation;
  final Color primaryColor;
  final Color secondaryColor;
  final Color surfaceColor;
  final Color onSurfaceColor;

  BatteryPainter({
    required this.level,
    required this.isCharging,
    required this.chargingAnimation,
    required this.primaryColor,
    required this.secondaryColor,
    required this.surfaceColor,
    required this.onSurfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    // Battery outline
    final batteryRect = RRect.fromLTRBR(
      0,
      size.height * 0.1,
      size.width * 0.85,
      size.height * 0.9,
      const Radius.circular(8),
    );

    // Battery terminal
    final terminalRect = Rect.fromLTRB(
      size.width * 0.85,
      size.height * 0.35,
      size.width * 0.95,
      size.height * 0.65,
    );

    // Draw battery outline
    paint.color = onSurfaceColor.withValues(alpha: 0.3);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3;
    canvas.drawRRect(batteryRect, paint);

    // Draw terminal
    paint.style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(terminalRect, const Radius.circular(2)),
      paint,
    );

    // Battery fill
    if (level > 0) {
      final fillRect = Rect.fromLTRB(
        4,
        batteryRect.bottom - 4 - (batteryRect.height - 8) * level,
        batteryRect.right - 4,
        batteryRect.bottom - 4,
      );

      // Choose color based on level
      Color fillColor;
      if (level < 0.2) {
        fillColor = Colors.red;
      } else if (level < 0.5) {
        fillColor = Colors.orange;
      } else {
        fillColor = primaryColor;
      }

      // Add charging animation glow
      if (isCharging) {
        final glowPaint = Paint()
          ..color = secondaryColor.withValues(alpha: 0.3 * chargingAnimation)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
        
        canvas.drawRRect(
          RRect.fromRectAndRadius(fillRect, const Radius.circular(4)),
          glowPaint,
        );
        
        fillColor = Color.lerp(fillColor, secondaryColor, chargingAnimation * 0.3)!;
      }

      paint.color = fillColor;
      paint.style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(fillRect, const Radius.circular(4)),
        paint,
      );

      // Add charging bolt
      if (isCharging) {
        _drawLightningBolt(canvas, size, chargingAnimation);
      }
    }
  }

  void _drawLightningBolt(Canvas canvas, Size size, double animation) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8 + 0.2 * animation)
      ..style = PaintingStyle.fill;

    final centerX = size.width * 0.425;
    final centerY = size.height * 0.5;
    
    final path = Path();
    
    // Lightning bolt shape
    path.moveTo(centerX - 8, centerY - 12);
    path.lineTo(centerX + 2, centerY - 12);
    path.lineTo(centerX - 4, centerY - 2);
    path.lineTo(centerX + 4, centerY - 2);
    path.lineTo(centerX - 6, centerY + 12);
    path.lineTo(centerX - 16, centerY + 12);
    path.lineTo(centerX - 10, centerY + 2);
    path.lineTo(centerX - 16, centerY + 2);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BatteryPainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.isCharging != isCharging ||
        oldDelegate.chargingAnimation != chargingAnimation;
  }
}