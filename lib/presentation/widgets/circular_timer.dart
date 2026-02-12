import 'package:flutter/material.dart';
import 'package:weather__charge/data/models/parking_timer.dart';
import 'dart:math' as math;

class CircularTimer extends StatefulWidget {
  final double progress;
  final Duration remainingTime;
  final ParkingTimerStatus status;
  final double size;

  const CircularTimer({
    super.key,
    required this.progress,
    required this.remainingTime,
    required this.status,
    this.size = 200,
  });

  @override
  State<CircularTimer> createState() => _CircularTimerState();
}

class _CircularTimerState extends State<CircularTimer>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _rotationController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    if (widget.status == ParkingTimerStatus.expired) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(CircularTimer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.status != widget.status) {
      if (widget.status == ParkingTimerStatus.expired) {
        _pulseController.repeat();
      } else if (widget.status == ParkingTimerStatus.stopped) {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _rotationController]),
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Background circle
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.3),
                ),
              ),

              // Progress circle
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: CircularTimerPainter(
                  progress: widget.progress,
                  status: widget.status,
                  pulse: _pulseController.value,
                  rotation: _rotationController.value,
                  primaryColor: theme.colorScheme.primary,
                  secondaryColor: theme.colorScheme.secondary,
                  errorColor: theme.colorScheme.error,
                  surfaceColor: theme.colorScheme.surface,
                ),
              ),

              // Center content
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.status == ParkingTimerStatus.stopped) ...[
                    Icon(
                      Icons.local_parking,
                      size: widget.size * 0.15,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ready to Start',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else if (widget.status == ParkingTimerStatus.expired) ...[
                    Icon(
                      Icons.warning,
                      size: widget.size * 0.15,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'EXPIRED',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Check your vehicle',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error.withValues(alpha: 0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Text(
                      _formatTime(widget.remainingTime),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'remaining',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatTime(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

class CircularTimerPainter extends CustomPainter {
  final double progress;
  final ParkingTimerStatus status;
  final double pulse;
  final double rotation;
  final Color primaryColor;
  final Color secondaryColor;
  final Color errorColor;
  final Color surfaceColor;

  CircularTimerPainter({
    required this.progress,
    required this.status,
    required this.pulse,
    required this.rotation,
    required this.primaryColor,
    required this.secondaryColor,
    required this.errorColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final backgroundPaint = Paint()
      ..color = surfaceColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    // Background circle
    canvas.drawCircle(center, radius, backgroundPaint);

    if (status != ParkingTimerStatus.stopped) {
      final progressPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round;

      // Choose color based on status
      Color progressColor;
      switch (status) {
        case ParkingTimerStatus.running:
          if (progress > 0.75) {
            progressColor = errorColor;
          } else if (progress > 0.5) {
            progressColor =
                Color.lerp(primaryColor, errorColor, (progress - 0.5) * 2)!;
          } else {
            progressColor = primaryColor;
          }
          break;
        case ParkingTimerStatus.expired:
          progressColor = errorColor;
          break;
        default:
          progressColor = primaryColor;
      }

      // Add pulsing effect for expired status
      if (status == ParkingTimerStatus.expired) {
        progressColor = Color.lerp(progressColor, Colors.white, pulse * 0.3)!;

        // Add glow effect
        final glowPaint = Paint()
          ..color = errorColor.withValues(alpha: 0.3 + pulse * 0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          2 * math.pi,
          false,
          glowPaint,
        );
      }

      progressPaint.color = progressColor;

      // Progress arc
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );

      // Progress indicator dot
      if (status == ParkingTimerStatus.running) {
        final dotAngle = -math.pi / 2 + sweepAngle;
        final dotRadius = 6.0;
        final dotCenter = Offset(
          center.dx + radius * math.cos(dotAngle),
          center.dy + radius * math.sin(dotAngle),
        );

        final dotPaint = Paint()
          ..color = progressColor
          ..style = PaintingStyle.fill;

        canvas.drawCircle(dotCenter, dotRadius, dotPaint);

        // Dot glow
        final dotGlowPaint = Paint()
          ..color = progressColor.withValues(alpha: 0.3)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(dotCenter, dotRadius * 1.5, dotGlowPaint);
      }
    }

    // Decorative elements around the circle
    if (status == ParkingTimerStatus.running) {
      _drawDecorations(canvas, center, radius, rotation);
    }
  }

  void _drawDecorations(
      Canvas canvas, Offset center, double radius, double rotation) {
    final decorationPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    // Small dots around the circle
    final dotCount = 12;
    final dotRadius = 2.0;
    final decorationRadius = radius + 15;

    for (int i = 0; i < dotCount; i++) {
      final angle =
          (i * 2 * math.pi / dotCount) + (rotation * 2 * math.pi * 0.1);
      final dotCenter = Offset(
        center.dx + decorationRadius * math.cos(angle),
        center.dy + decorationRadius * math.sin(angle),
      );

      canvas.drawCircle(dotCenter, dotRadius, decorationPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CircularTimerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.status != status ||
        oldDelegate.pulse != pulse ||
        oldDelegate.rotation != rotation;
  }
}
