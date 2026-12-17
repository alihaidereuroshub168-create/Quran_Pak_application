import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Full gold mosque motif (Prototype v18):
/// big onion dome with crescent, two minarets, side domes and an arched door.
/// No star or sparkle motif is used anywhere.
class MosqueLogo extends StatelessWidget {
  const MosqueLogo({
    super.key,
    this.size = 160,
    this.color = AppColors.accent,
    this.secondaryColor = AppColors.accentLight,
    this.doorColor = AppColors.primaryDark,
  });

  final double size;
  final Color color;
  final Color secondaryColor;
  final Color doorColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MosquePainter(
          color: color,
          secondaryColor: secondaryColor,
          doorColor: doorColor,
        ),
      ),
    );
  }
}

class _MosquePainter extends CustomPainter {
  _MosquePainter({
    required this.color,
    required this.secondaryColor,
    required this.doorColor,
  });

  final Color color;
  final Color secondaryColor;
  final Color doorColor;

  static const double _designSize = 200;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / _designSize;
    canvas.save();
    canvas.scale(scale);

    final gold = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final lightGold = Paint()
      ..color = secondaryColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final cutout = Paint()
      ..color = doorColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Ground platform
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 176, 176, 7),
        const Radius.circular(3.5),
      ),
      gold,
    );

    // Main building body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(68, 118, 64, 60),
        const Radius.circular(4),
      ),
      gold,
    );

    // Side domes
    _drawSideDome(canvas, gold, centreX: 55, baseY: 134, radius: 13);
    _drawSideDome(canvas, gold, centreX: 145, baseY: 134, radius: 13);

    // Big onion dome
    final dome = Path()
      ..moveTo(68, 122)
      ..cubicTo(66, 96, 82, 86, 100, 58)
      ..cubicTo(118, 86, 134, 96, 132, 122)
      ..close();
    canvas.drawPath(dome, gold);

    // Dome base band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(64, 118, 72, 7),
        const Radius.circular(3.5),
      ),
      lightGold,
    );

    // Finial stem + crescent on the dome
    canvas.drawRect(const Rect.fromLTWH(99, 48, 2, 12), gold);
    _drawCrescent(canvas, gold, centre: const Offset(100, 42), radius: 8);

    // Minarets
    _drawMinaret(canvas, gold, lightGold, centreX: 34);
    _drawMinaret(canvas, gold, lightGold, centreX: 166);

    // Arched main door (cut out with background colour)
    final door = Path()
      ..moveTo(89, 178)
      ..lineTo(89, 156)
      ..arcToPoint(
        const Offset(111, 156),
        radius: const Radius.circular(11),
        clockwise: true,
      )
      ..lineTo(111, 178)
      ..close();
    canvas.drawPath(door, cutout);

    // Small arched windows on both sides of the door
    _drawWindow(canvas, cutout, const Rect.fromLTWH(74, 140, 8, 16));
    _drawWindow(canvas, cutout, const Rect.fromLTWH(118, 140, 8, 16));

    // Inner arch detail over the big dome (thin lighter band)
    final archLine = Paint()
      ..color = lightGold.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final innerArch = Path()
      ..moveTo(80, 119)
      ..quadraticBezierTo(100, 92, 120, 119);
    canvas.drawPath(innerArch, archLine);

    canvas.restore();
  }

  void _drawSideDome(
    Canvas canvas,
    Paint paint, {
    required double centreX,
    required double baseY,
    required double radius,
  }) {
    final dome = Path()
      ..moveTo(centreX - radius, baseY)
      ..cubicTo(
        centreX - radius,
        baseY - radius * 1.3,
        centreX,
        baseY - radius * 1.5,
        centreX,
        baseY - radius * 2.0,
      )
      ..cubicTo(
        centreX,
        baseY - radius * 1.5,
        centreX + radius,
        baseY - radius * 1.3,
        centreX + radius,
        baseY,
      )
      ..close();
    canvas.drawPath(dome, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centreX - radius - 3, baseY - 2, radius * 2 + 6, 5),
        const Radius.circular(2.5),
      ),
      paint,
    );
  }

  void _drawMinaret(
    Canvas canvas,
    Paint gold,
    Paint lightGold, {
    required double centreX,
  }) {
    // Lower shaft
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centreX - 6, 78, 12, 99),
        const Radius.circular(2),
      ),
      gold,
    );

    // Balcony ring
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centreX - 10, 74, 20, 6),
        const Radius.circular(3),
      ),
      lightGold,
    );

    // Upper shaft
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centreX - 4, 50, 8, 25),
        const Radius.circular(2),
      ),
      gold,
    );

    // Minaret cap dome
    final cap = Path()
      ..moveTo(centreX - 7, 51)
      ..quadraticBezierTo(centreX - 6, 40, centreX, 35)
      ..quadraticBezierTo(centreX + 6, 40, centreX + 7, 51)
      ..close();
    canvas.drawPath(cap, gold);

    // Small finial
    canvas.drawCircle(Offset(centreX, 32), 2.4, lightGold);
  }

  void _drawCrescent(
    Canvas canvas,
    Paint paint, {
    required Offset centre,
    required double radius,
  }) {
    final outer = Path()
      ..addOval(Rect.fromCircle(center: centre, radius: radius));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(centre.dx + radius * 0.38, centre.dy - radius * 0.12),
          radius: radius * 0.82,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(crescent, paint);
  }

  void _drawWindow(Canvas canvas, Paint paint, Rect rect) {
    final path = Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top + rect.width / 2)
      ..arcToPoint(
        Offset(rect.right, rect.top + rect.width / 2),
        radius: Radius.circular(rect.width / 2),
        clockwise: true,
      )
      ..lineTo(rect.right, rect.bottom)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MosquePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.doorColor != doorColor;
  }
}
