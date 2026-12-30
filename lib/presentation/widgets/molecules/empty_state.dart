import 'package:flutter/material.dart';

/// Mensaje amable para listas sin contenido.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icono, required this.titulo, required this.mensaje});
  final IconData icono;
  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(color: cs.primaryContainer, shape: BoxShape.circle),
            child: Icon(icono, size: 48, color: cs.onPrimaryContainer),
          ),
          const SizedBox(height: 18),
          Text(titulo, textAlign: TextAlign.center, style: t.titleLarge),
          const SizedBox(height: 6),
          Text(mensaje, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
