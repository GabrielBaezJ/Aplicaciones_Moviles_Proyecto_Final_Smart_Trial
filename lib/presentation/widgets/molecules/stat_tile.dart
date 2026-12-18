import 'package:flutter/material.dart';

import '../atoms/stat_text.dart';

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.icono, required this.valor, required this.etiqueta});
  final IconData icono;
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            StatText(valor: valor, etiqueta: etiqueta),
          ],
        ),
      ),
    );
  }
}
