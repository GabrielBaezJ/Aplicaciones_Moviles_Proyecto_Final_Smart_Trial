import 'package:flutter/material.dart';

/// Pregunta antes de borrar un contacto, para evitar toques por error.
/// Devuelve `true` solo si la persona pulsa "Borrar".
Future<bool> confirmarBorrarContacto(BuildContext context, String nombre) async {
  final cs = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      scrollable: true,
      title: const Text('¿Borrar contacto?'),
      content: Text('$nombre dejará de estar en tus contactos de emergencia.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: cs.error, foregroundColor: cs.onError),
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Borrar'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
