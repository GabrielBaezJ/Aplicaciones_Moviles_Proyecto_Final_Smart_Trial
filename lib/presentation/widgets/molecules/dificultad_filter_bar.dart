import 'package:flutter/material.dart';

import '../../../domain/entities/sendero.dart';

class DificultadFilterBar extends StatelessWidget {
  const DificultadFilterBar({super.key, required this.seleccion, required this.onChanged});
  final Dificultad? seleccion;
  final ValueChanged<Dificultad?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(label: const Text('Todos'), selected: seleccion == null, onSelected: (_) => onChanged(null)),
          for (final d in Dificultad.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(label: Text(d.etiqueta), selected: seleccion == d, onSelected: (_) => onChanged(d)),
          ],
        ],
      ),
    );
  }
}
