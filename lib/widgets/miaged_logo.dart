import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Emblème de l'application : un cintre stylisé, tracé d'un trait épais.
class MiagedEmblem extends StatelessWidget {
  const MiagedEmblem({super.key, this.size = 72, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _HangerPainter(color)),
    );
  }
}

class _HangerPainter extends CustomPainter {
  _HangerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Crochet : arc de cercle qui part du bas et s'enroule vers la gauche.
    final hook = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(50 * s, 21 * s), radius: 10 * s),
        math.pi / 2,
        -1.45 * math.pi,
      )
      ..moveTo(50 * s, 31 * s)
      ..lineTo(50 * s, 40 * s);
    canvas.drawPath(hook, paint);

    // Corps du cintre : épaules et barre du bas aux angles arrondis.
    final body = Path()
      ..moveTo(50 * s, 40 * s)
      ..lineTo(13 * s, 70 * s)
      ..quadraticBezierTo(6 * s, 78 * s, 17 * s, 79 * s)
      ..lineTo(83 * s, 79 * s)
      ..quadraticBezierTo(94 * s, 78 * s, 87 * s, 70 * s)
      ..close();
    canvas.drawPath(body, paint);
  }

  @override
  bool shouldRepaint(_HangerPainter old) => old.color != color;
}

/// Logo complet : monogramme + nom de la marque.
class MiagedWordmark extends StatelessWidget {
  const MiagedWordmark({super.key, this.size = 30, this.color = AppColors.ink});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'MIAGED',
      style: AppTheme.display(
        size: size,
        color: color,
        weight: FontWeight.w500,
        letterSpacing: size * 0.28,
      ),
    );
  }
}
