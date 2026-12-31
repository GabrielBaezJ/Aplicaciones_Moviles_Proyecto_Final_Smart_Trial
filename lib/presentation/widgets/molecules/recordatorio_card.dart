import 'package:flutter/material.dart';

/// Aviso de descanso durante el recorrido. El botón va debajo para que el texto
/// use todo el ancho, también con letra grande.
class RecordatorioCard extends StatelessWidget {
  const RecordatorioCard({super.key, required this.mensaje, required this.onCerrar});
  final String mensaje;
  final VoidCallback onCerrar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Row(children: [
            Icon(Icons.water_drop, color: cs.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(mensaje, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: cs.onTertiaryContainer)),
            ),
          ]),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: cs.onTertiaryContainer),
            onPressed: onCerrar,
            child: const Text('Listo'),
          ),
        ]),
      ),
    );
  }
}
