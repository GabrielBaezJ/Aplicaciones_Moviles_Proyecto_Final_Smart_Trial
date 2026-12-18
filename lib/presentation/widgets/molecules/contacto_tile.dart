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
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Icon(onEliminar == null ? Icons.local_hospital : Icons.person)),
        title: Text(nombre),
        subtitle: Text(detalle.isEmpty ? telefono : '$telefono · $detalle'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.call), tooltip: 'Llamar', onPressed: onLlamar),
          if (onEliminar != null) IconButton(icon: const Icon(Icons.delete_outline), onPressed: onEliminar),
        ]),
      ),
    );
  }
}
