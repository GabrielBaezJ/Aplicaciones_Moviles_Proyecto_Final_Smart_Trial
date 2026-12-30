import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Brújula: la rosa gira según el rumbo; la flecha naranja indica el rumbo objetivo (opcional).
class CompassDial extends StatelessWidget {
  const CompassDial({super.key, required this.rumbo, this.objetivo, this.tamano = 240});
  final double rumbo;
  final double? objetivo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: tamano,
          height: tamano,
          child: CustomPaint(painter: _CompassPainter(rumbo, objetivo, cs)),
        ),
        const SizedBox(height: 8),
        Text('${rumbo.round()}° ${Fmt.cardinal(rumbo)}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter(this.rumbo, this.objetivo, this.cs);
  final double rumbo;
  final double? objetivo;
  final ColorScheme cs;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    canvas.drawCircle(c, r, Paint()..color = cs.surfaceContainerHighest);
    canvas.drawCircle(c, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = cs.primaryContainer);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-rumbo * math.pi / 180);
    const nombres = {0: 'N', 90: 'E', 180: 'S', 270: 'O'};
    for (var g = 0; g < 360; g += 15) {
      final largo = g % 45 == 0 ? 14.0 : 7.0;
      final a = g * math.pi / 180;
      canvas.drawLine(
        Offset(math.sin(a) * (r - largo), -math.cos(a) * (r - largo)),
        Offset(math.sin(a) * r, -math.cos(a) * r),
        Paint()
          ..color = cs.onSurfaceVariant
          ..strokeWidth = g % 45 == 0 ? 2 : 1,
      );
      final n = nombres[g];
      if (n != null) {
        final tp = TextPainter(
          text: TextSpan(
              text: n,
              style: TextStyle(
                  color: g == 0 ? cs.error : cs.onSurface, fontWeight: FontWeight.bold, fontSize: 20)),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas.save();
        final p = Offset(math.sin(a) * (r - 34), -math.cos(a) * (r - 34));
        canvas.translate(p.dx, p.dy);
        canvas.rotate(rumbo * math.pi / 180); // mantiene el texto legible
        tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
        canvas.restore();
      }
    }
    if (objetivo != null) {
      final a = objetivo! * math.pi / 180;
      final p = Path()
        ..moveTo(math.sin(a) * (r - 6), -math.cos(a) * (r - 6))
        ..lineTo(math.sin(a + 0.12) * (r - 34), -math.cos(a + 0.12) * (r - 34))
        ..lineTo(math.sin(a - 0.12) * (r - 34), -math.cos(a - 0.12) * (r - 34))
        ..close();
      canvas.drawPath(p, Paint()..color = cs.secondary);
    }
    canvas.restore();

    // Aguja fija (hacia donde apunta el teléfono)
    final aguja = Path()
      ..moveTo(c.dx, c.dy - r * 0.55)
      ..lineTo(c.dx - 10, c.dy)
      ..lineTo(c.dx + 10, c.dy)
      ..close();
    canvas.drawPath(aguja, Paint()..color = cs.primary);
    canvas.drawCircle(c, 6, Paint()..color = cs.primary);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter o) => o.rumbo != rumbo || o.objetivo != objetivo;
}
