import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/punto_geografico.dart';
import '../../../domain/services/geo_calculator.dart';

/// Perfil de elevación (altitud vs. distancia acumulada).
class ElevationProfile extends StatelessWidget {
  const ElevationProfile({super.key, required this.puntos, this.altura = 140});
  final List<PuntoGeografico> puntos;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: altura,
      width: double.infinity,
      decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(painter: _PerfilPainter(puntos, cs)),
      ),
    );
  }
}

class _PerfilPainter extends CustomPainter {
  _PerfilPainter(this.p, this.cs);
  final List<PuntoGeografico> p;
  final ColorScheme cs;

  @override
  void paint(Canvas canvas, Size size) {
    if (p.length < 2) return;
    final acum = <double>[0];
    for (var i = 1; i < p.length; i++) {
      acum.add(acum.last + GeoCalculator.distancia(p[i - 1], p[i]));
    }
    final rango = GeoCalculator.rangoAltitud(p);
    final span = math.max(rango.max - rango.min, 1.0);
    final total = math.max(acum.last, 1.0);
    const m = 12.0;
    Offset o(int i) => Offset(
          m + acum[i] / total * (size.width - 2 * m),
          size.height - m - (p[i].altitud - rango.min) / span * (size.height - 2 * m),
        );
    final linea = Path()..moveTo(o(0).dx, o(0).dy);
    for (var i = 1; i < p.length; i++) {
      linea.lineTo(o(i).dx, o(i).dy);
    }
    final area = Path.from(linea)
      ..lineTo(o(p.length - 1).dx, size.height)
      ..lineTo(o(0).dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = cs.primary.withValues(alpha: 0.2));
    canvas.drawPath(
        linea,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = cs.primary);
    void texto(String t, Offset pos) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos);
    }

    texto('${rango.max.round()} m', const Offset(6, 2));
    texto('${rango.min.round()} m', Offset(6, size.height - 16));
  }

  @override
  bool shouldRepaint(covariant _PerfilPainter o) => o.p != p;
}
