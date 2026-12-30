import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../viewmodels/grabacion_viewmodel.dart';
import '../atoms/stat_text.dart';

/// Panel de métricas en vivo: distancia, tiempo, altitud, desnivel, velocidad, pasos.
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key, required this.vm});
  final GrabacionViewModel vm;

  @override
  Widget build(BuildContext context) {
    Widget fila(List<Widget> hijos) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final h in hijos) Expanded(child: h)],
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        child: Column(
          children: [
            fila([
              StatText(valor: Fmt.distancia(vm.distanciaM), etiqueta: 'Distancia', grande: true),
              StatText(valor: Fmt.duracion(vm.segundos), etiqueta: 'Tiempo', grande: true),
            ]),
            const Divider(height: 28),
            fila([
              StatText(valor: Fmt.altitud(vm.altitudActual), etiqueta: 'Altitud'),
              StatText(valor: '+${vm.desnivel.round()} m', etiqueta: 'Desnivel'),
            ]),
            const SizedBox(height: 14),
            fila([
              StatText(valor: Fmt.velocidad(vm.velocidadKmh), etiqueta: 'Velocidad'),
              StatText(valor: '${vm.pasos}', etiqueta: 'Pasos'),
            ]),
            if (vm.precisionM != null) ...[
              const SizedBox(height: 14),
              Text('Precisión GPS: ±${vm.precisionM!.round()} m', style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
