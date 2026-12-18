import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/entities/sendero.dart';
import '../atoms/difficulty_badge.dart';
import '../atoms/offline_badge.dart';

class SenderoCard extends StatelessWidget {
  const SenderoCard({super.key, required this.sendero, required this.onTap});
  final Sendero sendero;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(sendero.nombre, style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
                  DifficultyBadge(sendero.dificultad),
                ],
              ),
              const SizedBox(height: 4),
              Text(sendero.provincia, style: t.bodySmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _dato(Icons.straighten, Fmt.km(sendero.distanciaKm)),
                  _dato(Icons.trending_up, '+${sendero.desnivelPositivoM.round()} m'),
                  _dato(Icons.schedule, Fmt.duracionMin(sendero.duracionEstimadaMin)),
                  _dato(Icons.terrain, '${sendero.altitudMaxM.round()} m'),
                ],
              ),
              const SizedBox(height: 8),
              OfflineBadge(disponible: sendero.descargado),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dato(IconData i, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(i, size: 16),
        const SizedBox(width: 4),
        Text(t),
      ]);
}
