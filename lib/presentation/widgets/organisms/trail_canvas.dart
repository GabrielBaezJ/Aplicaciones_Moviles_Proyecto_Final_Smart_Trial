import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/punto_geografico.dart';

/// Vista del sendero dibujada con Canvas: NO necesita tiles ni Internet.
/// Muestra el sendero planificado, tu recorrido, tu posición y las fotos.
class TrailCanvas extends StatelessWidget {
  const TrailCanvas({
    super.key,
    this.sendero = const [],
    this.recorrido = const [],
    this.posicion,
    this.fotos = const [],
    this.altura = 260,
  });

  final List<PuntoGeografico> sendero;
  final List<PuntoGeografico> recorrido;
  final PuntoGeografico? posicion;
  final List<PuntoGeografico> fotos;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: altura,
        width: double.infinity,
        color: cs.surfaceContainerHighest,
        child: CustomPaint(
          painter: _TrailPainter(sendero, recorrido, posicion, fotos, cs, MediaQuery.textScalerOf(context)),
          child: Stack(children: [
            Positioned(top: 8, right: 8, child: Icon(Icons.navigation, color: cs.outline)), // norte arriba
            if (sendero.isEmpty && recorrido.isEmpty && fotos.isEmpty && posicion == null)
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.route, size: 40, color: cs.outline),
                  const SizedBox(height: 8),
                  Text('Aquí se dibujará tu recorrido', style: TextStyle(color: cs.onSurfaceVariant)),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.sendero, this.recorrido, this.pos, this.fotos, this.cs, this.textScaler);
  final List<PuntoGeografico> sendero, recorrido, fotos;
  final PuntoGeografico? pos;
  final ColorScheme cs;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    // Líneas suaves tipo curvas de nivel, como en un mapa de montaña.
    final curvas = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = cs.primary.withValues(alpha: 0.10);
    for (var i = 1; i <= 9; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * 0.18, size.height * 0.9), width: i * 90.0, height: i * 60.0),
        curvas,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * 0.92, size.height * 0.1), width: i * 70.0, height: i * 48.0),
        curvas,
      );
    }

    final todos = [...sendero, ...recorrido, ...fotos, if (pos != null) pos!];
    if (todos.isEmpty) return;
    var minLat = todos.first.latitud, maxLat = minLat, minLon = todos.first.longitud, maxLon = minLon;
    for (final p in todos) {
      minLat = math.min(minLat, p.latitud);
      maxLat = math.max(maxLat, p.latitud);
      minLon = math.min(minLon, p.longitud);
      maxLon = math.max(maxLon, p.longitud);
    }
    final cosLat = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    final w = math.max((maxLon - minLon) * cosLat, 1e-6);
    final h = math.max(maxLat - minLat, 1e-6);
    const m = 24.0;
    final escala = math.min((size.width - 2 * m) / w, (size.height - 2 * m) / h);
    final offX = (size.width - w * escala) / 2;
    final offY = (size.height - h * escala) / 2;

    Offset a(PuntoGeografico p) => Offset(
          offX + (p.longitud - minLon) * cosLat * escala,
          size.height - offY - (p.latitud - minLat) * escala,
        );

    Path trazo(List<PuntoGeografico> l) {
      final path = Path()..moveTo(a(l.first).dx, a(l.first).dy);
      for (final p in l.skip(1)) {
        final o = a(p);
        path.lineTo(o.dx, o.dy);
      }
      return path;
    }

    if (sendero.length > 1) {
      canvas.drawPath(
        trazo(sendero),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = cs.primary.withValues(alpha: 0.55),
      );
      canvas.drawCircle(a(sendero.first), 7, Paint()..color = Colors.green);
      canvas.drawCircle(a(sendero.last), 7, Paint()..color = Colors.red);
    }
    if (recorrido.length > 1) {
      canvas.drawPath(
        trazo(recorrido),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = cs.secondary,
      );
    }
    for (final f in fotos) {
      final o = a(f);
      canvas.drawCircle(o, 6, Paint()..color = Colors.purple);
      canvas.drawCircle(o, 2.5, Paint()..color = Colors.white);
    }
    if (pos != null) {
      final o = a(pos!);
      canvas.drawCircle(o, 12, Paint()..color = Colors.blue.withValues(alpha: 0.25));
      canvas.drawCircle(o, 7, Paint()..color = Colors.blue);
      canvas.drawCircle(
          o,
          7,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.white);
    }

    // Al final, para que nada tape los rótulos. El color solo no basta (daltonismo).
    if (sendero.length > 1) _rotularExtremos(canvas, size, sendero.map(a).toList());
  }

  void _rotularExtremos(Canvas canvas, Size size, List<Offset> trazo) {
    final inicio = trazo.first, fin = trazo.last;
    final norte = Rect.fromLTWH(size.width - 36, 4, 32, 32);
    Rect punto(Offset o) => Rect.fromCircle(center: o, radius: 8);

    // Sendero circular: los dos extremos caen en el mismo sitio.
    if ((inicio - fin).distance < 24) {
      _rotulo(canvas, size, 'Inicio y fin', inicio, Colors.green.shade800, [norte], trazo);
      return;
    }
    final rotuloInicio = _rotulo(canvas, size, 'Inicio', inicio, Colors.green.shade800, [norte, punto(fin)], trazo);
    _rotulo(canvas, size, 'Fin', fin, Colors.red.shade800, [norte, punto(inicio), rotuloInicio], trazo);
  }

  /// Dibuja [texto] junto a [punto]: en un lado que no tape [ocupado] y que
  /// cubra lo menos posible del [trazo].
  Rect _rotulo(
    Canvas canvas,
    Size size,
    String texto,
    Offset punto,
    Color fondo,
    List<Rect> ocupado,
    List<Offset> trazo,
  ) {
    final pintor = TextPainter(
      text: TextSpan(
        text: texto,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final ancho = pintor.width + 14, alto = pintor.height + 6;
    const separacion = 11.0;

    Rect en(double x, double y) => Rect.fromLTWH(
          x.clamp(4.0, math.max(4.0, size.width - ancho - 4)),
          y.clamp(4.0, math.max(4.0, size.height - alto - 4)),
          ancho,
          alto,
        );
    final lados = [
      en(punto.dx + separacion, punto.dy - alto / 2), // derecha
      en(punto.dx - separacion - ancho, punto.dy - alto / 2), // izquierda
      en(punto.dx - ancho / 2, punto.dy + separacion), // abajo
      en(punto.dx - ancho / 2, punto.dy - separacion - alto), // arriba
    ];
    final libres = lados.where((r) => !r.overlaps(Rect.fromCircle(center: punto, radius: 8)) && !ocupado.any(r.overlaps));
    int tapados(Rect r) => trazo.where(r.contains).length;
    final caja = libres.isEmpty
        ? lados.first
        : libres.reduce((mejor, r) => tapados(r) < tapados(mejor) ? r : mejor);
    canvas.drawRRect(RRect.fromRectAndRadius(caja, const Radius.circular(8)), Paint()..color = fondo);
    pintor.paint(canvas, caja.topLeft + const Offset(7, 3));
    return caja;
  }

  @override
  bool shouldRepaint(covariant _TrailPainter o) => true;
}
