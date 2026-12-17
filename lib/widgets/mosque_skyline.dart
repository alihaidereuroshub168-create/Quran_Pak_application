import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Subtle gold mosque skyline used at the bottom of the Home hero.
/// Motif: domes and minarets only — no star or sparkle.
class MosqueSkyline extends StatelessWidget {
  const MosqueSkyline({
    super.key,
    this.height = 54,
    this.color = AppColors.accent,
    this.opacity = 0.28,
  });

  final double height;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _SkylinePainter(color: color.withValues(alpha: opacity)),
      ),
    );
  }
}

class _SkylinePainter extends CustomPainter {
  _SkylinePainter({required this.color});

  final Color color;
  static const double _moduleWidth = 84;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final baseY = size.height;

    // Ground line
    canvas.drawRect(Rect.fromLTWH(0, baseY - 5, size.width, 5), paint);

    var x = -20.0;
    while (x < size.width + _moduleWidth) {
      _drawModule(canvas, paint, x, baseY - 5);
      x += _moduleWidth;
    }
  }

  void _drawModule(Canvas canvas, Paint paint, double x, double baseY) {
    // Main dome
    final centreX = x + 30;
    final dome = Path()
      ..moveTo(centreX - 16, baseY)
      ..cubicTo(centreX - 16, baseY - 18, centreX - 6, baseY - 22, centreX, baseY - 34)
      ..cubicTo(centreX + 6, baseY - 22, centreX + 16, baseY - 18, centreX + 16, baseY)
      ..close();
    canvas.drawPath(dome, paint);

    // Building base under the dome
    canvas.drawRect(Rect.fromLTWH(centreX - 18, baseY - 14, 36, 14), paint);

    // Small finial on dome
    canvas.drawCircle(Offset(centreX, baseY - 37), 2.2, paint);

    // Minaret
    final minaretX = x + 60;
    canvas.drawRect(Rect.fromLTWH(minaretX - 2.5, baseY - 34, 5, 34), paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(minaretX - 5, baseY - 36, 10, 3),
        const Radius.circular(1.5),
      ),
      paint,
    );
    canvas.drawCircle(Offset(minaretX, baseY - 39), 3.2, paint);

    // Low connecting wall
    canvas.drawRect(Rect.fromLTWH(x + 48, baseY - 8, 24, 8), paint);
  }

  @override
  bool shouldRepaint(covariant _SkylinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
