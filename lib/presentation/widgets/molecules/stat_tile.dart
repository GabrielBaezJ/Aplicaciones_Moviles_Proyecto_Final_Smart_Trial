import 'package:flutter/material.dart';

import '../atoms/stat_text.dart';

/// Tarjeta de una métrica (icono, valor y nombre).
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.icono, required this.valor, required this.etiqueta});
  final IconData icono;
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: cs.primaryContainer, shape: BoxShape.circle),
              child: Icon(icono, size: 22, color: cs.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            StatText(valor: valor, etiqueta: etiqueta),
          ],
        ),
      ),
    );
  }
}

/// Reparte métricas en filas cuya altura se ajusta al contenido, para que el
/// texto nunca se corte aunque el celular use letra grande.
class StatRows extends StatelessWidget {
  const StatRows({super.key, required this.columnas, required this.children});
  final int columnas;
  final List<Widget> children;

  static const _espacio = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += columnas) ...[
          if (i > 0) const SizedBox(height: _espacio),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < columnas; j++) ...[
                  if (j > 0) const SizedBox(width: _espacio),
                  Expanded(child: i + j < children.length ? children[i + j] : const SizedBox()),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
