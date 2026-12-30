import 'package:flutter/material.dart';

import '../../../domain/entities/sendero.dart';

/// Colores de dificultad con contraste suficiente para texto blanco.
Color colorDificultad(Dificultad d) => switch (d) {
      Dificultad.facil => const Color(0xFF1F7A4D),
      Dificultad.moderado => const Color(0xFF9A5B00),
      Dificultad.dificil => const Color(0xFFB3261E),
    };

IconData _iconoDificultad(Dificultad d) => switch (d) {
      Dificultad.facil => Icons.directions_walk,
      Dificultad.moderado => Icons.hiking,
      Dificultad.dificil => Icons.terrain,
    };

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge(this.dificultad, {super.key, this.sobreColor = false});
  final Dificultad dificultad;

  /// Fondo blanco, para colocarla encima de un encabezado de color.
  final bool sobreColor;

  @override
  Widget build(BuildContext context) {
    final c = colorDificultad(dificultad);
    final texto = sobreColor ? c : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: sobreColor ? Colors.white : c, borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(_iconoDificultad(dificultad), size: 16, color: texto),
        const SizedBox(width: 5),
        Text(dificultad.etiqueta, style: TextStyle(color: texto, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );
  }
}
