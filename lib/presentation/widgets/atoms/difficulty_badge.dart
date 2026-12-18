import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/sendero.dart';

Color colorDificultad(Dificultad d) => switch (d) {
      Dificultad.facil => AppTheme.facil,
      Dificultad.moderado => AppTheme.moderado,
      Dificultad.dificil => AppTheme.dificil,
    };

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge(this.dificultad, {super.key});
  final Dificultad dificultad;

  @override
  Widget build(BuildContext context) {
    final c = colorDificultad(dificultad);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c),
      ),
      child: Text(dificultad.etiqueta, style: TextStyle(color: c, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
