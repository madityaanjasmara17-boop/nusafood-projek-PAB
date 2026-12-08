import 'package:flutter/material.dart';

/// Subtle geometric Batik Kawung heritage watermark painter.
/// Adds unmistakable Indonesian artisanal craft without visual clutter.
class BatikKawungPainter extends CustomPainter {
  final Color color;
  final double spacing;
  final double strokeWidth;

  const BatikKawungPainter({
    required this.color,
    this.spacing = 46.0,
    this.strokeWidth = 0.85,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final radius = spacing * 0.42;

    for (double y = -spacing; y < size.height + spacing; y += spacing) {
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        final center = Offset(x, y);
        // Four-petal Kawung motif
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy - radius * 0.55),
            width: radius * 0.65,
            height: radius * 1.1,
          ),
          paint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + radius * 0.55),
            width: radius * 0.65,
            height: radius * 1.1,
          ),
          paint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center.dx - radius * 0.55, center.dy),
            width: radius * 1.1,
            height: radius * 0.65,
          ),
          paint,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(center.dx + radius * 0.55, center.dy),
            width: radius * 1.1,
            height: radius * 0.65,
          ),
          paint,
        );
        canvas.drawCircle(center, 1.8, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant BatikKawungPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.spacing != spacing ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
