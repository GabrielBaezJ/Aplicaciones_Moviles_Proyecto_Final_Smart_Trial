import 'package:flutter/material.dart';

class ContactoTile extends StatelessWidget {
  const ContactoTile({
    super.key,
    required this.nombre,
    required this.telefono,
    this.detalle = '',
    required this.onLlamar,
    this.onEliminar,
  });
  final String nombre;
  final String telefono;
  final String detalle;
  final VoidCallback onLlamar;
  final VoidCallback? onEliminar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final oficial = onEliminar == null;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: oficial ? cs.errorContainer : cs.tertiaryContainer,
            foregroundColor: oficial ? cs.onErrorContainer : cs.onTertiaryContainer,
            child: Icon(oficial ? Icons.local_hospital : Icons.person),
          ),
          title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(detalle.isEmpty ? telefono : '$telefono · $detalle'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton.filled(
              icon: const Icon(Icons.call),
              tooltip: 'Llamar',
              iconSize: 24,
              // ListTile impone su color de icono; se fija para que contraste.
              style: IconButton.styleFrom(foregroundColor: cs.onPrimary),
              constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
              onPressed: onLlamar,
            ),
            if (onEliminar != null) IconButton(icon: const Icon(Icons.delete_outline), onPressed: onEliminar),
          ]),
        ),
      ),
    );
  }
}
