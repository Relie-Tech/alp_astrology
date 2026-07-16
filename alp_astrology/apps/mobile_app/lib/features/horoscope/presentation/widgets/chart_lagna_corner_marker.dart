import 'package:flutter/material.dart';

/// Traditional South Indian chart lagna mark — twin red strokes in the corner.
class ChartLagnaCornerMarker extends StatelessWidget {
  const ChartLagnaCornerMarker({
    this.size = 20,
    this.strokeWidth = 2,
    this.color = const Color(0xFFD32F2F),
    super.key,
  });

  final double size;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LagnaCornerLinesPainter(
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _LagnaCornerLinesPainter extends CustomPainter {
  const _LagnaCornerLinesPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    final lineLength = size.width * 0.72;
    const gap = 3.5;

    for (var index = 0; index < 2; index++) {
      final offset = gap * index;
      final start = Offset(offset, lineLength + offset);
      final end = Offset(lineLength + offset, offset);
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LagnaCornerLinesPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
