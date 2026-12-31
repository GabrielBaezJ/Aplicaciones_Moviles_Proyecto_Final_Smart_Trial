import 'package:flutter/material.dart';

import '../../../domain/entities/ficha_medica.dart';

/// Resumen de la ficha médica: una sola línea si está vacía, los datos si no.
class FichaMedicaCard extends StatelessWidget {
  const FichaMedicaCard({super.key, required this.ficha, required this.onTap});
  final FichaMedica ficha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.medical_information),
          title: const Text('Ficha médica', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
            ficha.vacia
                ? 'Opcional. Para quien tenga que ayudarte.'
                : [for (final d in ficha.datos) '${d.$1}: ${d.$2}'].join('\n'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
