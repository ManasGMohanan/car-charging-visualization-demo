import 'dart:math' as math;
import 'package:flutter/material.dart';

class ChargingRing extends StatefulWidget {
  final bool isCharging;

  const ChargingRing({super.key, required this.isCharging});

  @override
  State<ChargingRing> createState() => _ChargingRingState();
}

class _ChargingRingState extends State<ChargingRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    if (widget.isCharging) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(ChargingRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCharging != oldWidget.isCharging) {
      if (widget.isCharging) {
        _controller.repeat();
      } else {
        _controller.stop();
        _controller.reset();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // border: Border.all(color: Colors.grey[800]!, width: 4),
            ),
          ),
          // Animated Ring
          if (widget.isCharging)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(60, 60),
                  painter: _DashedRingPainter(
                    color: const Color(0xFF4CAF50), // Bright green
                    strokeWidth: 4,
                    progress: _controller.value, // Progressive fill
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double progress;

  _DashedRingPainter({
    required this.color,
    required this.strokeWidth,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    const int dashCount = 10;
    final double step = (2 * math.pi) / dashCount;
    final double drawSize = step * 0.6;
    final int visibleDashes = (progress * dashCount).floor();

    // Rotate to start from the connector point (left side, slightly up)
    // -math.pi rotates to left (180 degrees), subtract a bit more to align with connector
    const double rotationOffset =
        -math.pi -
        (math.pi / 3.5); // Adjust this value to match your connector position

    for (int i = 0; i < visibleDashes; i++) {
      final double startAngle = i * step + rotationOffset;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        drawSize,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
