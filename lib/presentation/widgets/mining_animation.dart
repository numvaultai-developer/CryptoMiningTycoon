import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MiningAnimation extends StatefulWidget {
  final bool active;
  final bool premium;

  const MiningAnimation({super.key, required this.active, this.premium = false});

  @override
  State<MiningAnimation> createState() => _MiningAnimationState();
}

class _MiningAnimationState extends State<MiningAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.premium ? 700 : 1400),
    )..repeat(reverse: true);
    _rotateController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.premium ? 3 : 6),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant MiningAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) {
      if (!_pulseController.isAnimating) _pulseController.repeat(reverse: true);
      if (!_rotateController.isAnimating) _rotateController.repeat();
    } else {
      _pulseController.stop();
      _rotateController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.premium ? AppColors.gold : AppColors.green;

    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _rotateController,
            builder: (context, child) {
              return Transform.rotate(
                angle: widget.active ? _rotateController.value * 6.283 : 0,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _DashedCirclePainter(color: accent),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = widget.active
                  ? 1.0 + (_pulseController.value * 0.08)
                  : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: widget.active ? 0.9 : 0.4),
                    accent.withValues(alpha: 0.1),
                  ],
                ),
                boxShadow: widget.active
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.5),
                          blurRadius: 40,
                          spreadRadius: 6,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                widget.premium ? Icons.diamond_rounded : Icons.terrain_rounded,
                size: 56,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;
  _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final radius = size.width / 2;
    const dashCount = 24;
    for (int i = 0; i < dashCount; i++) {
      final angle = (i / dashCount) * 6.283;
      if (i.isEven) continue; // creates the dashed gap effect
      final start = Offset(
        radius + (radius - 6) * math.cos(angle),
        radius + (radius - 6) * math.sin(angle),
      );
      final end = Offset(
        radius + radius * math.cos(angle),
        radius + radius * math.sin(angle),
      );
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) => false;
}
