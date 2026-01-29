import 'dart:math' as Math;
import 'package:flutter/material.dart';
import '../models/liquid_color.dart';

class LiquidWidget extends StatefulWidget {
  final LiquidColor liquidColor;
  final double fillLevel; // 0.0 to 1.0
  final bool isTop;
  final Duration animationDuration;

  const LiquidWidget({
    super.key,
    required this.liquidColor,
    required this.fillLevel,
    this.isTop = false,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<LiquidWidget> createState() => _LiquidWidgetState();
}

class _LiquidWidgetState extends State<LiquidWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: widget.animationDuration,
      curve: Curves.easeInOut,
      height: widget.fillLevel * 35, // Adjusted for smaller tube height
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return CustomPaint(
            painter: LiquidPainter(
              liquidColor: widget.liquidColor,
              shimmerValue: _shimmerController.value,
              isTop: widget.isTop,
            ),
          );
        },
      ),
    );
  }
}

class LiquidPainter extends CustomPainter {
  final LiquidColor liquidColor;
  final double shimmerValue;
  final bool isTop;

  LiquidPainter({
    required this.liquidColor,
    required this.shimmerValue,
    required this.isTop,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // 1. Draw main liquid body with gradient
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: liquidColor.gradient,
      ).createShader(rect);

    final path = Path();
    if (isTop) {
      // Waving top for the uppermost liquid layer
      path.moveTo(0, 10);

      // Create a wave effect using shimmerValue
      final waveHeight = 4.0;
      final waveFrequency = 2.0;
      final phaseShift = shimmerValue * 2 * 3.14159;

      for (double x = 0; x <= size.width; x += 1) {
        final y =
            10 +
            waveHeight *
                Math.sin(
                  (x / size.width * waveFrequency * 2 * 3.14159) + phaseShift,
                );
        path.lineTo(x, y);
      }

      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
    } else {
      path.addRect(rect);
    }

    canvas.drawPath(path, paint);

    // 2. Add Shimmer Effect
    final shimmerPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-2.0 + (shimmerValue * 4), 0.0),
        end: Alignment(-1.0 + (shimmerValue * 4), 0.0),
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.15),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect)
      ..blendMode = BlendMode.srcATop;

    canvas.drawPath(path, shimmerPaint);

    // 3. Add Glass Highlight (Top edge)
    if (isTop) {
      final highlightPaint = Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      final highlightPath = Path();
      highlightPath.moveTo(0, 10);
      final phaseShift = shimmerValue * 2 * 3.14159;
      for (double x = 0; x <= size.width; x += 1) {
        final y =
            10 +
            4.0 * Math.sin((x / size.width * 2 * 2 * 3.14159) + phaseShift);
        highlightPath.lineTo(x, y);
      }
      canvas.drawPath(highlightPath, highlightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant LiquidPainter oldDelegate) {
    return oldDelegate.shimmerValue != shimmerValue ||
        oldDelegate.liquidColor != liquidColor ||
        oldDelegate.isTop != isTop;
  }
}
