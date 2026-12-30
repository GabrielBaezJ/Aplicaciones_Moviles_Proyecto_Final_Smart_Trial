import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/entities/punto_geografico.dart';
import '../../../domain/services/geo_calculator.dart';

class ElevationProfile extends StatelessWidget {
  const ElevationProfile({super.key, required this.puntos, this.altura = 140});
  final List<PuntoGeografico> puntos;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    final tieneElevacion =
        puntos.length >= 2 && puntos.every((p) => p.tieneAltitud);
    final rango = GeoCalculator.rangoAltitud(puntos);
    final subida = GeoCalculator.desnivelPositivo(puntos);
    final bajada = GeoCalculator.desnivelNegativo(puntos);

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: cs.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'ELEVACIÓN',
                style: theme.titleSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(child: Divider(color: cs.outlineVariant)),
          ],
        ),
        const SizedBox(height: 12),
        if (!tieneElevacion)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Text('Sin datos de elevación', style: theme.bodyMedium),
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: _ResumenDesnivel(
                  icono: Icons.arrow_upward,
                  etiqueta: 'ELEVACIÓN',
                  valor: '+${_decimal(subida)} m',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ResumenDesnivel(
                  icono: Icons.arrow_downward,
                  etiqueta: 'DESCENSO',
                  valor: '-${_decimal(bajada)} m',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: _EtiquetaTerreno(puntos: puntos, subida: subida, bajada: bajada),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              const anchoCotas = 76.0;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      height: altura,
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CustomPaint(
                          painter: _PerfilPainter(puntos),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: math
                        .min(anchoCotas, constraints.maxWidth * 0.28)
                        .toDouble(),
                    height: altura,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Cota(
                          etiqueta: 'Máx.',
                          texto: '${_decimal(rango.max)}m',
                        ),
                        _Cota(
                          etiqueta: 'Mín.',
                          texto: '${_decimal(rango.min)}m',
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ResumenDesnivel extends StatelessWidget {
  const _ResumenDesnivel({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icono, color: cs.primary, size: 20),
        const SizedBox(width: 5),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                valor,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EtiquetaTerreno extends StatelessWidget {
  const _EtiquetaTerreno({
    required this.puntos,
    required this.subida,
    required this.bajada,
  });
  final List<PuntoGeografico> puntos;
  final double subida;
  final double bajada;

  @override
  Widget build(BuildContext context) {
    final distanciaKm = GeoCalculator.distanciaTotal(puntos) / 1000;
    final variacionPorKm = distanciaKm == 0
        ? 0
        : (subida + bajada) / distanciaKm;
    final etiqueta = variacionPorKm < 30
        ? 'Poco desnivel'
        : variacionPorKm <= 80
        ? 'Desnivel moderado'
        : 'Muchos desniveles';
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          etiqueta,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: cs.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Cota extends StatelessWidget {
  const _Cota({required this.etiqueta, required this.texto});
  final String etiqueta;
  final String texto;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        etiqueta,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      Text(
        texto,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}

String _decimal(double valor) => valor.toStringAsFixed(1).replaceAll('.', ',');

class _PerfilPainter extends CustomPainter {
  _PerfilPainter(this.p);
  final List<PuntoGeografico> p;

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
    const margenX = 12.0;
    const margenArriba = 22.0;
    const margenAbajo = 12.0;
    Offset o(int i) => Offset(
      margenX + acum[i] / total * (size.width - 2 * margenX),
      size.height -
          margenAbajo -
          (p[i].altitud - rango.min) /
              span *
              (size.height - margenArriba - margenAbajo),
    );
    final linea = Path()..moveTo(o(0).dx, o(0).dy);
    for (var i = 1; i < p.length; i++) {
      linea.lineTo(o(i).dx, o(i).dy);
    }
    final area = Path.from(linea)
      ..lineTo(o(p.length - 1).dx, size.height)
      ..lineTo(o(0).dx, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()..color = const Color(0xFF80D8F7).withValues(alpha: 0.55),
    );
    canvas.drawPath(
      linea,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFF66727A),
    );
    _bandera(canvas, o(0), const Color(0xFF1976D2));
    _bandera(canvas, o(p.length - 1), const Color(0xFFD32F2F));
  }

  void _bandera(Canvas canvas, Offset punto, Color color) {
    final poste = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(punto.dx, punto.dy - 14),
      Offset(punto.dx, punto.dy),
      poste,
    );
    final tela = Path()
      ..moveTo(punto.dx, punto.dy - 14)
      ..lineTo(punto.dx + 9, punto.dy - 11)
      ..lineTo(punto.dx, punto.dy - 7)
      ..close();
    canvas.drawPath(tela, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PerfilPainter o) => o.p != p;
}
