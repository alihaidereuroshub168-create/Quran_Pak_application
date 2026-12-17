import 'package:material_ui/material_ui.dart';

/// Subtle tiled mosque line-art pattern (Prototype v18 design).
class MosquePattern extends StatelessWidget {
  const MosquePattern({
    super.key,
    this.color = const Color(0xFFF0D47E),
    this.opacity = 0.12,
    this.tileSize = 64,
  });

  final Color color;
  final double opacity;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MosquePatternPainter(
        color: color.withValues(alpha: opacity),
        tileSize: tileSize,
      ),
      size: Size.infinite,
    );
  }
}

class _MosquePatternPainter extends CustomPainter {
  _MosquePatternPainter({required this.color, required this.tileSize});

  final Color color;
  final double tileSize;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    for (var y = -tileSize; y < size.height + tileSize; y += tileSize) {
      for (var x = -tileSize; x < size.width + tileSize; x += tileSize) {
        canvas.save();
        canvas.translate(x, y);
        _drawTile(canvas, stroke, tileSize);
        canvas.restore();
      }
    }
  }

  void _drawTile(Canvas canvas, Paint paint, double t) {
    final s = t / 64;

    // Central dome
    final dome = Path()
      ..moveTo(15 * s, 43 * s)
      ..cubicTo(15 * s, 33 * s, 21 * s, 30 * s, 27 * s, 21 * s)
      ..cubicTo(33 * s, 30 * s, 39 * s, 33 * s, 39 * s, 43 * s);
    canvas.drawPath(dome, paint);
    canvas.drawLine(Offset(27 * s, 16 * s), Offset(27 * s, 21 * s), paint);

    // Building body
    canvas.drawLine(Offset(13 * s, 43 * s), Offset(41 * s, 43 * s), paint);
    canvas.drawLine(Offset(15 * s, 43 * s), Offset(15 * s, 54 * s), paint);
    canvas.drawLine(Offset(39 * s, 43 * s), Offset(39 * s, 54 * s), paint);
    canvas.drawLine(Offset(15 * s, 54 * s), Offset(39 * s, 54 * s), paint);

    // Arched door
    final door = Path()
      ..moveTo(24 * s, 54 * s)
      ..lineTo(24 * s, 47 * s)
      ..arcToPoint(
        Offset(30 * s, 47 * s),
        radius: Radius.circular(3 * s),
        clockwise: true,
      )
      ..lineTo(30 * s, 54 * s);
    canvas.drawPath(door, paint);

    // Minaret (right)
    canvas.drawLine(Offset(49 * s, 54 * s), Offset(49 * s, 23 * s), paint);
    canvas.drawLine(Offset(46 * s, 27 * s), Offset(52 * s, 27 * s), paint);
    final cap = Path()
      ..moveTo(46 * s, 23 * s)
      ..quadraticBezierTo(46 * s, 17 * s, 49 * s, 14 * s)
      ..quadraticBezierTo(52 * s, 17 * s, 52 * s, 23 * s);
    canvas.drawPath(cap, paint);

    // Small side dome (left)
    final side = Path()
      ..moveTo(5 * s, 46 * s)
      ..quadraticBezierTo(5 * s, 38 * s, 9 * s, 36 * s)
      ..quadraticBezierTo(13 * s, 38 * s, 13 * s, 46 * s);
    canvas.drawPath(side, paint);
    canvas.drawLine(Offset(4 * s, 46 * s), Offset(14 * s, 46 * s), paint);

    // Ground line
    canvas.drawLine(Offset(2 * s, 54 * s), Offset(59 * s, 54 * s), paint);
  }

  @override
  bool shouldRepaint(covariant _MosquePatternPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.tileSize != tileSize;
  }
}
