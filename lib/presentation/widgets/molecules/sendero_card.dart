import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/entities/sendero.dart';
import '../atoms/difficulty_badge.dart';
import '../atoms/offline_badge.dart';
import '../organisms/mountain_background.dart';

class SenderoCard extends StatelessWidget {
  const SenderoCard({super.key, required this.sendero, required this.onTap});
  final Sendero sendero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final color = colorDificultad(sendero.dificultad);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MountainBackground(
              colores: [Color.lerp(color, Colors.black, 0.5)!, color],
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DifficultyBadge(sendero.dificultad, sobreColor: true),
                    const SizedBox(height: 14),
                    Text(sendero.nombre, style: t.titleLarge?.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.place, size: 16, color: Colors.white70),
                      const SizedBox(width: 4),
                      Expanded(child: Text(sendero.provincia, style: t.bodyMedium?.copyWith(color: Colors.white70))),
                    ]),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _dato(cs, Icons.straighten, Fmt.km(sendero.distanciaKm)),
                      _dato(cs, Icons.trending_up, '+${sendero.desnivelPositivoM.round()} m'),
                      _dato(cs, Icons.schedule, Fmt.duracionMin(sendero.duracionEstimadaMin)),
                      _dato(cs, Icons.terrain, '${sendero.altitudMaxM.round()} m'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: OfflineBadge(disponible: sendero.descargado),
                      ),
                    ),
                    Icon(Icons.arrow_forward, color: cs.primary),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dato(ColorScheme cs, IconData i, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 18, color: cs.primary),
        const SizedBox(width: 5),
        Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      ]);
}
