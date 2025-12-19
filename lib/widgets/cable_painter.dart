import 'package:flutter/material.dart';

class CablePainter extends StatefulWidget {
  final bool isCharging;

  const CablePainter({super.key, required this.isCharging});

  @override
  State<CablePainter> createState() => _CablePainterState();
}

class _CablePainterState extends State<CablePainter>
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
  void didUpdateWidget(CablePainter oldWidget) {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _CableCustomPainter(
            progress: _controller.value,
            isCharging: widget.isCharging,
          ),
        );
      },
    );
  }
}

class _CableCustomPainter extends CustomPainter {
  final double progress;
  final bool isCharging;

  _CableCustomPainter({required this.progress, required this.isCharging});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          6.0 // Reduced cable width
      ..strokeCap = StrokeCap.round;

    // Define the path from Charger (left) to Car (right)
    // "Floor path" style: Down -> Right -> Up
    final path = Path();

    // Start at bottom of charger (Shifted +100 for control panel space)
    final startX = 155.0;
    final startY = size.height * 0.62; // Lower down on the charger

    // End at car bonnet (left side of car)
    final endX = size.width - 160.0; // Moved further left to reach bonnet
    final endY = size.height * 0.45; // Higher up to match bonnet level

    path.moveTo(startX, startY);

    // Go down to "floor"
    final floorY = size.height * 0.72;
    path.lineTo(startX, floorY - 20);
    path.quadraticBezierTo(startX, floorY, startX + 20, floorY);

    // Go right along floor
    path.lineTo(endX - 60, floorY);

    // Smooth curve up towards car bonnet using cubic bezier for gradual curve
    path.cubicTo(
      endX - 40,
      floorY, // Control point 1: start of curve
      endX - 30,
      floorY - 60, // Control point 2: middle of curve
      endX,
      endY, // End point: car bonnet
    );

    // Draw the base cable (Black)
    paint.color = Colors.black.withValues(alpha: 0.4);
    canvas.drawPath(path, paint);

    if (isCharging) {
      // Draw the flowing green segment
      final pathMetrics = path.computeMetrics();
      for (final metric in pathMetrics) {
        final length = metric.length;
        final start = length * progress;
        final segmentLength = 25.0; // Length of the green dash

        // Handle wrap-around for smooth looping
        double drawStart = start;
        double drawEnd = start + segmentLength;

        final extractPath = metric.extractPath(drawStart, drawEnd);

        paint.color = const Color(0xFF00FF00); // Bright Green
        paint.shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFF00FF00),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(extractPath.getBounds());

        // Simple solid color for now to ensure visibility if gradient is tricky on path
        paint.shader = null;
        paint.color = const Color(0xFF4CAF50);

        canvas.drawPath(extractPath, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CableCustomPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isCharging != isCharging;
  }
}
